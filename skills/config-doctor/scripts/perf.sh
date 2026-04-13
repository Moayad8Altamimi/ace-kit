#!/bin/bash
# ace-perf.sh — Performance trends from .ace-history.jsonl
# Shows how your AI coding setup improves over time. Zero LLM tokens.
set -euo pipefail

HISTORY=".ace-history.jsonl"

echo ""
echo "  ╭─────────────────────────────────────╮"
echo "  │     ace-kit performance trends      │"
echo "  ╰─────────────────────────────────────╯"
echo ""

if [ ! -f "$HISTORY" ]; then
  echo "  No performance history yet."
  echo ""
  echo "  History is recorded automatically when you use ace-kit:"
  echo "    - /ace_doctor  logs your score"
  echo "    - Doc-sync     logs drift events"
  echo "    - Guard hook   logs corrections"
  echo ""
  echo "  Run /ace_doctor a few times to start building history."
  exit 0
fi

LINES=$(wc -l < "$HISTORY" | tr -d ' ')
if [ "$LINES" -lt 1 ]; then
  echo "  History file is empty. Run /ace_doctor to start tracking."
  exit 0
fi

python3 << 'PYEOF'
import json, os
from datetime import datetime, timedelta
from collections import defaultdict

history_file = '.ace-history.jsonl'
events = []
for line in open(history_file):
    line = line.strip()
    if not line:
        continue
    try:
        events.append(json.loads(line))
    except:
        pass

if not events:
    print("  No valid events in history.")
    exit()

# ── Doctor score trend ──
scores = [(e['timestamp'], e['score']) for e in events if e.get('type') == 'doctor']
if scores:
    print("  ─── Doctor score trend ───")

    # Show last 10 scores
    recent = scores[-10:]
    max_score = max(s for _, s in recent)
    min_score = min(s for _, s in recent)

    for ts, score in recent:
        date = ts[:10]
        bar_len = int(score / 100 * 30)
        bar = "█" * bar_len + "░" * (30 - bar_len)
        color = "✓" if score >= 80 else "⚠" if score >= 60 else "✗"
        print(f"  {date}  {bar} {score}/100 {color}")

    if len(scores) >= 2:
        first_score = scores[0][1]
        last_score = scores[-1][1]
        delta = last_score - first_score
        arrow = "↑" if delta > 0 else "↓" if delta < 0 else "→"
        print(f"")
        print(f"  First: {first_score}/100  →  Latest: {last_score}/100  ({arrow} {abs(delta)} points)")

        if len(scores) >= 3:
            avg = sum(s for _, s in scores) // len(scores)
            print(f"  Average: {avg}/100 across {len(scores)} checks")
    print("")

# ── Drift events ──
drifts = [e for e in events if e.get('type') == 'drift']
if drifts:
    print("  ─── Drift events ───")

    # Count by trigger type
    trigger_counts = defaultdict(int)
    for d in drifts:
        for t in d.get('triggers', '').split():
            if t:
                trigger_counts[t] += 1

    total_drifts = len(drifts)
    print(f"  Total drift detections: {total_drifts}")

    if trigger_counts:
        print(f"  By type:")
        for trigger, count in sorted(trigger_counts.items(), key=lambda x: -x[1]):
            pct = count / total_drifts * 100
            print(f"    {trigger:<25} {count:>3} ({pct:.0f}%)")

    # Drift frequency over time
    if len(drifts) >= 2:
        first_ts = drifts[0].get('timestamp', '')[:10]
        last_ts = drifts[-1].get('timestamp', '')[:10]
        try:
            first_date = datetime.strptime(first_ts, '%Y-%m-%d')
            last_date = datetime.strptime(last_ts, '%Y-%m-%d')
            days = max((last_date - first_date).days, 1)
            rate = total_drifts / days * 7  # per week
            print(f"  Rate: ~{rate:.1f} drift events/week")
        except:
            pass

    # Recent drifts
    print(f"  Recent:")
    for d in drifts[-5:]:
        date = d.get('timestamp', '?')[:10]
        triggers = d.get('triggers', '?').strip()
        print(f"    {date}  {triggers}")
    print("")

# ── Corrections (doc updates after guard blocks) ──
corrections = [e for e in events if e.get('type') == 'correction']
if corrections:
    print("  ─── Doc corrections ───")
    total_corr = len(corrections)
    print(f"  Total: {total_corr} times you updated docs after a code change")

    # Average time to fix (if timestamps available)
    fix_times = []
    for c in corrections:
        blocked_at = c.get('blocked_at', '')
        fixed_at = c.get('timestamp', '')
        if blocked_at and fixed_at:
            try:
                t1 = datetime.fromisoformat(blocked_at)
                t2 = datetime.fromisoformat(fixed_at)
                fix_times.append((t2 - t1).total_seconds())
            except:
                pass

    if fix_times:
        avg_fix = sum(fix_times) / len(fix_times)
        if avg_fix < 60:
            print(f"  Avg time to update docs: {avg_fix:.0f} seconds")
        else:
            print(f"  Avg time to update docs: {avg_fix/60:.1f} minutes")
    print("")

# ── Skills usage ──
skill_events = [e for e in events if e.get('type') == 'skill']
if skill_events:
    print("  ─── Skills usage ───")
    skill_counts = defaultdict(int)
    for s in skill_events:
        name = s.get('skill', 'unknown')
        skill_counts[name] += 1

    total_skills = sum(skill_counts.values())
    print(f"  Total skill activations: {total_skills}")
    for skill, count in sorted(skill_counts.items(), key=lambda x: -x[1]):
        bar = "█" * min(count, 20)
        print(f"    {skill:<25} {bar} {count}")
    print("")

# ── Summary ──
print("  ─── Summary ───")
days_tracked = 0
if events:
    try:
        first = datetime.fromisoformat(events[0].get('timestamp', '')[:19])
        last = datetime.fromisoformat(events[-1].get('timestamp', '')[:19])
        days_tracked = max((last - first).days, 1)
    except:
        days_tracked = 1

print(f"  Tracking since:    {events[0].get('timestamp', '?')[:10]}")
print(f"  Days tracked:      {days_tracked}")
print(f"  Total events:      {len(events)}")
print(f"  Doctor checks:     {len(scores)}")
print(f"  Drift detections:  {len(drifts)}")
print(f"  Doc corrections:   {len(corrections)}")
print(f"  Skill activations: {len(skill_events)}")

# Health indicator
if scores:
    latest_score = scores[-1][1]
    if latest_score >= 80 and len(drifts) > 0 and len(corrections) > 0:
        ratio = len(corrections) / len(drifts) * 100
        print(f"")
        print(f"  Correction rate:   {ratio:.0f}% of drifts led to doc updates")
        if ratio >= 80:
            print(f"  ✓ Excellent — you're keeping docs in sync consistently")
        elif ratio >= 50:
            print(f"  Good — most drifts get fixed, but some slip through")
        else:
            print(f"  ⚠ Many drifts aren't being fixed — run /ace_doctor for details")

print("")
PYEOF

echo "  ╭─────────────────────────────────────╮"
echo "  │  Run /ace_perf anytime to update    │"
echo "  ╰─────────────────────────────────────╯"
echo ""
