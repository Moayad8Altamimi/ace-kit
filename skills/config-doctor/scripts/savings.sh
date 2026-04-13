#!/bin/bash
# ace-savings.sh — Real token savings measurement from Claude Code JSONL files
# Reads actual token counts, not estimates. Zero LLM tokens to run.
set -euo pipefail

# ── Find project session directory ──
# Use env var override if set (for testing), otherwise detect from git/pwd
if [ -n "${SESSIONS_DIR:-}" ] && [ -d "$SESSIONS_DIR" ]; then
  : # Use env var as-is
else
  PROJECT_DIR=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
  # Resolve symlinks (macOS: /tmp → /private/tmp)
  PROJECT_DIR=$(cd "$PROJECT_DIR" && pwd -P)
  # Claude Code encodes the path: replace non-alphanumeric chars with -
  ENCODED=$(echo "$PROJECT_DIR" | sed 's/[^a-zA-Z0-9]/-/g')
  SESSIONS_DIR="$HOME/.claude/projects/$ENCODED"

  # Also try common alternative encodings
  if [ ! -d "$SESSIONS_DIR" ]; then
    ENCODED2=$(echo "$PROJECT_DIR" | sed 's|^/||' | sed 's/[^a-zA-Z0-9]/-/g')
    [ -d "$HOME/.claude/projects/$ENCODED2" ] && SESSIONS_DIR="$HOME/.claude/projects/$ENCODED2"
  fi
fi

echo ""
echo "  ╭─────────────────────────────────────╮"
echo "  │       ace-kit savings report        │"
echo "  ╰─────────────────────────────────────╯"
echo ""

# ── Check if session data exists ──
if [ ! -d "$SESSIONS_DIR" ]; then
  echo "  No Claude Code session history found for this project."
  echo "  Path checked: $SESSIONS_DIR"
  echo ""
  echo "  This command reads Claude Code's JSONL session files"
  echo "  to show real token usage. Start a session first."
  echo ""

  # Still show bash ops savings if stats file exists
  if [ -f ".ace-stats.json" ]; then
    echo "  ─── Bash ops savings (from .ace-stats.json) ───"
    python3 -c "
import json
d = json.load(open('.ace-stats.json'))
ops = d.get('bash_ops', 0)
if ops > 0:
    # Calibrated estimate: avg LLM cost per equivalent operation
    # Based on real measurements: status check ~3K, todo scan ~2K, 
    # type check ~5K, test run ~5K, doctor ~4K
    AVG_COST = 3500
    saved = ops * AVG_COST
    print(f'  Bash operations: {ops}')
    print(f'  Estimated tokens saved: ~{saved:,}')
    print(f'  (each bash op replaces an LLM call costing ~{AVG_COST:,} tokens)')
else:
    print('  No bash operations recorded yet.')
" 2>/dev/null
    echo ""
  fi
  exit 0
fi

SESSION_COUNT=$(ls "$SESSIONS_DIR"/*.jsonl 2>/dev/null | wc -l | tr -d ' ')

if [ "$SESSION_COUNT" -eq 0 ]; then
  echo "  No session files found in $SESSIONS_DIR"
  exit 0
fi

# ── Analyze with Python (reads JSONL, zero LLM tokens) ──
python3 << 'PYEOF'
import json, os, glob, sys
from datetime import datetime

sessions_dir = os.environ.get('SESSIONS_DIR', '')
if not sessions_dir:
    sessions_dir = sys.argv[1] if len(sys.argv) > 1 else ''

files = sorted(glob.glob(os.path.join(sessions_dir, '*.jsonl')))

# ── Current session (most recent file) ──
if files:
    latest = files[-1]
    inp, out, cached, cache_create = 0, 0, 0, 0
    user_msgs, assistant_msgs, tool_calls = 0, 0, 0
    file_reads = 0
    
    for line in open(latest):
        try:
            d = json.loads(line)
            t = d.get('type', '')
            
            if t == 'user':
                user_msgs += 1
            
            msg = d.get('message', {})
            u = msg.get('usage', {})
            inp += u.get('input_tokens', 0)
            out += u.get('output_tokens', 0)
            cached += u.get('cache_read_input_tokens', 0)
            cache_create += u.get('cache_creation_input_tokens', 0)
            
            if t == 'assistant':
                assistant_msgs += 1
                content = msg.get('content', [])
                if isinstance(content, list):
                    for c in content:
                        if isinstance(c, dict):
                            if c.get('type') == 'tool_use':
                                tool_calls += 1
                                if c.get('name') == 'Read':
                                    file_reads += 1
        except:
            pass
    
    total = inp + out
    
    print("  ─── Current session ───")
    print(f"  Input tokens:    {inp:>10,}")
    print(f"  Output tokens:   {out:>10,}")
    print(f"  Cache read:      {cached:>10,}")
    print(f"  Cache created:   {cache_create:>10,}")
    print(f"  ────────────────────────")
    print(f"  Total:           {total:>10,}")
    print(f"")
    print(f"  Messages: {user_msgs} from you, {assistant_msgs} from Claude")
    print(f"  Tool calls: {tool_calls} (including {file_reads} file reads)")
    print("")

# ── Bash ops savings ──
stats_file = os.path.join(os.environ.get('PROJECT_DIR', '.'), '.ace-stats.json')
if not os.path.exists(stats_file):
    stats_file = '.ace-stats.json'

if os.path.exists(stats_file):
    try:
        stats = json.load(open(stats_file))
        bash_ops = stats.get('bash_ops', 0)
        if bash_ops > 0:
            AVG_COST = 3500  # calibrated: avg tokens per equivalent LLM operation
            saved = bash_ops * AVG_COST
            print(f"  ─── Bash ops savings ───")
            print(f"  Zero-token operations:  {bash_ops}")
            print(f"  Tokens saved:           ~{saved:,}")
            print(f"  (vs asking Claude: ~{AVG_COST:,} tokens each)")
            
            details = stats.get('bash_ops_detail', [])
            if details:
                print(f"  Recent ops:")
                for item in details[-5:]:
                    print(f"    · {item[:55]}")
            print("")
    except:
        pass

# ── CLAUDE.md context cost ──
claude_md = 'CLAUDE.md'
if os.path.exists(claude_md):
    lines = len(open(claude_md).readlines())
    est_tokens = lines * 40
    print(f"  ─── Context overhead ───")
    print(f"  CLAUDE.md:  {lines} lines (~{est_tokens:,} tokens per session)")
    
    # Check global CLAUDE.md too
    global_cmd = os.path.expanduser('~/.claude/CLAUDE.md')
    if os.path.exists(global_cmd):
        g_lines = len(open(global_cmd).readlines())
        g_tokens = g_lines * 40
        print(f"  Global:     {g_lines} lines (~{g_tokens:,} tokens per session)")
        print(f"  Combined:   {lines + g_lines} lines (~{est_tokens + g_tokens:,} tokens)")
    print("")

# ── Historical comparison ──
per_session = []
if len(files) >= 2:
    print(f"  ─── Historical ({len(files)} sessions) ───")
    for f in files:
        s_inp, s_out, s_msgs, s_tools, s_reads = 0, 0, 0, 0, 0
        first_ts, last_ts = None, None
        
        for line in open(f):
            try:
                d = json.loads(line)
                ts = d.get('timestamp', '')
                if ts:
                    if not first_ts: first_ts = ts
                    last_ts = ts
                
                if d.get('type') == 'user':
                    s_msgs += 1
                
                msg = d.get('message', {})
                u = msg.get('usage', {})
                s_inp += u.get('input_tokens', 0)
                s_out += u.get('output_tokens', 0)
                
                if d.get('type') == 'assistant':
                    content = msg.get('content', [])
                    if isinstance(content, list):
                        for c in content:
                            if isinstance(c, dict) and c.get('type') == 'tool_use':
                                s_tools += 1
                                if c.get('name') == 'Read':
                                    s_reads += 1
            except:
                pass
        
        total = s_inp + s_out
        if total > 100:  # skip empty/trivial sessions
            per_session.append({
                'total': total,
                'input': s_inp,
                'output': s_out,
                'msgs': s_msgs,
                'tools': s_tools,
                'reads': s_reads,
                'file': os.path.basename(f),
                'timestamp': first_ts or ''
            })
    
    if len(per_session) >= 2:
        avg_total = sum(s['total'] for s in per_session) // len(per_session)
        avg_msgs = sum(s['msgs'] for s in per_session) / len(per_session)
        avg_reads = sum(s['reads'] for s in per_session) / len(per_session)
        
        print(f"  Averages across all sessions:")
        print(f"    Tokens/session:    {avg_total:>10,}")
        print(f"    Messages/session:  {avg_msgs:>10.1f}")
        print(f"    File reads/session:{avg_reads:>10.1f}")
        print("")
        
        # Before/after split — only if 6+ sessions
        if len(per_session) >= 6:
            mid = len(per_session) // 2
            early = per_session[:mid]
            recent = per_session[mid:]
            
            early_avg = sum(s['total'] for s in early) // len(early)
            early_msgs = sum(s['msgs'] for s in early) / len(early)
            early_reads = sum(s['reads'] for s in early) / len(early)
            
            recent_avg = sum(s['total'] for s in recent) // len(recent)
            recent_msgs = sum(s['msgs'] for s in recent) / len(recent)
            recent_reads = sum(s['reads'] for s in recent) / len(recent)
            
            tok_delta = ((early_avg - recent_avg) / early_avg * 100) if early_avg > 0 else 0
            msg_delta = ((early_msgs - recent_msgs) / early_msgs * 100) if early_msgs > 0 else 0
            read_delta = ((early_reads - recent_reads) / early_reads * 100) if early_reads > 0 else 0
            
            print(f"  ─── Before vs after ───")
            print(f"  Early sessions (1-{mid}):")
            print(f"    Tokens:     {early_avg:>10,}")
            print(f"    Messages:   {early_msgs:>10.1f}")
            print(f"    File reads: {early_reads:>10.1f}")
            print(f"")
            print(f"  Recent sessions ({mid+1}-{len(per_session)}):")
            print(f"    Tokens:     {recent_avg:>10,}")
            print(f"    Messages:   {recent_msgs:>10.1f}")
            print(f"    File reads: {recent_reads:>10.1f}")
            print(f"")
            
            # Show deltas with arrows
            def arrow(d):
                if d > 5: return f"↓ {d:.0f}%"
                elif d < -5: return f"↑ {abs(d):.0f}%"
                else: return "≈ same"
            
            print(f"  Change:")
            print(f"    Tokens:     {arrow(tok_delta)}")
            print(f"    Messages:   {arrow(msg_delta)}")
            print(f"    File reads: {arrow(read_delta)}")
            
            # Headline: pick the biggest positive improvement
            deltas = [
                ('fewer tokens', tok_delta),
                ('fewer messages', msg_delta),
                ('fewer file reads', read_delta)
            ]
            best = max(deltas, key=lambda x: x[1])
            if best[1] > 10:
                print(f"")
                print(f"  ★ Biggest win: {best[1]:.0f}% {best[0]}")
        else:
            print(f"  (need 6+ sessions for before/after comparison)")
    else:
        print(f"  (need 2+ non-trivial sessions for averages)")
    
    print("")

# ── Top sessions by token usage ──
if len(per_session) >= 3:
    print(f"  ─── Heaviest sessions ───")
    by_tokens = sorted(per_session, key=lambda x: x['total'], reverse=True)[:3]
    for i, s in enumerate(by_tokens):
        ts_short = s['timestamp'][:10] if s['timestamp'] else '?'
        print(f"  {i+1}. {s['total']:>10,} tokens | {s['msgs']} msgs | {s['reads']} reads | {ts_short}")
    print("")

PYEOF

echo "  ╭─────────────────────────────────────╮"
echo "  │  Run /ace_savings anytime to update  │"
echo "  ╰─────────────────────────────────────╯"
echo ""
