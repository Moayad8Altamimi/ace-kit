#!/bin/bash
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
AUTO_MODE=false

[[ "${1:-}" == "--auto" || "${1:-}" == "--non-interactive" ]] && AUTO_MODE=true

echo ""
echo "  ace-kit installer"
echo "  Agent Context Engineering"
echo ""

# ── Step 1: Create directory structure ──
mkdir -p "$CLAUDE_DIR"/{skills,hooks,commands}

# ── Step 2: Copy skills ──
echo "  Installing skills..."
for skill_dir in "$KIT_DIR"/skills/*/; do
  skill_name=$(basename "$skill_dir")
  target="$CLAUDE_DIR/skills/$skill_name"
  if [ -d "$target" ]; then
    echo "    ⚠ $skill_name already exists — skipping (your version preserved)"
  else
    cp -r "$skill_dir" "$target"
    echo "    ✓ $skill_name"
  fi
done

# ── Step 3: Copy hooks ──
echo ""
echo "  Installing hooks..."
for hook_file in "$KIT_DIR"/hooks/*.sh; do
  hook_name=$(basename "$hook_file")
  target="$CLAUDE_DIR/hooks/$hook_name"
  if [ -f "$target" ]; then
    echo "    ⚠ $hook_name already exists — skipping"
  else
    cp "$hook_file" "$target"
    chmod +x "$target"
    echo "    ✓ $hook_name"
  fi
done

# ── Step 4: Copy commands ──
echo ""
echo "  Installing commands..."
for cmd_file in "$KIT_DIR"/commands/*.md; do
  cmd_name=$(basename "$cmd_file")
  target="$CLAUDE_DIR/commands/$cmd_name"
  if [ -f "$target" ]; then
    echo "    ⚠ $cmd_name already exists — skipping"
  else
    cp "$cmd_file" "$target"
    echo "    ✓ $cmd_name"
  fi
done

# ── Step 5: Global CLAUDE.md ──
echo ""
GLOBAL_CLAUDE="$CLAUDE_DIR/CLAUDE.md"
if [ -f "$GLOBAL_CLAUDE" ]; then
  echo "  ⚠ Global CLAUDE.md already exists — not overwriting."
  echo "    A suggested template is at: $CLAUDE_DIR/CLAUDE.md.kit-template"
  cp "$KIT_DIR/templates/claude-md/global-template.md" "$CLAUDE_DIR/CLAUDE.md.kit-template"
else
  cp "$KIT_DIR/templates/claude-md/global-template.md" "$GLOBAL_CLAUDE"
  echo "  ✓ Created global CLAUDE.md"
  echo "    → Edit ~/.claude/CLAUDE.md to add your coding preferences"
fi

# ── Step 6: Settings suggestion ──
SETTINGS="$CLAUDE_DIR/settings.json"
if [ ! -f "$SETTINGS" ]; then
  cp "$KIT_DIR/templates/settings-template.json" "$SETTINGS"
  echo "  ✓ Created settings.json with model routing defaults"
else
  echo "  ⚠ settings.json exists — model routing template at $CLAUDE_DIR/settings.kit-template.json"
  cp "$KIT_DIR/templates/settings-template.json" "$CLAUDE_DIR/settings.kit-template.json"
fi

echo ""
echo "  ────────────────────"
echo "  ✓ ace-kit installed."
echo ""

# ── Step 7: Companion usage tracking tool ──
echo "  ─── Usage tracking (optional) ───"
echo ""
echo "  ace-kit manages context quality. For live token tracking,"
echo "  pair with a companion tool:"
echo ""
echo "    1) ccusage    — Claude Code, Codex, OpenCode, Amp (12.7K ⭐)"
echo "    2) tokscale   — 18 platforms including Gemini, Cursor (1.3K ⭐)"
echo "    3) skip       — set up later"
echo ""

if [ "$AUTO_MODE" = true ]; then
  COMPANION="skip"
else
  read -r -p "  Choose (1/2/3): " COMPANION_CHOICE 2>/dev/null || COMPANION_CHOICE="3"
  case "$COMPANION_CHOICE" in
    1) COMPANION="ccusage" ;;
    2) COMPANION="tokscale" ;;
    *) COMPANION="skip" ;;
  esac
fi

case "$COMPANION" in
  ccusage)
    if command -v npx &>/dev/null; then
      echo "  Installing ccusage..."
      npm install -g ccusage 2>/dev/null && echo "  ✓ ccusage installed (run: npx ccusage daily)" || \
        echo "  ⚠ Install failed — run manually: npm install -g ccusage"

      # Set up statusline for Claude Code if settings.json exists
      if [ -f "$CLAUDE_DIR/settings.json" ]; then
        if ! grep -q "statusLine" "$CLAUDE_DIR/settings.json" 2>/dev/null; then
          echo "  Setting up Claude Code statusline..."
          # Create a combined statusline: ccusage + ace-kit segment
          python3 -c "
import json
f='$CLAUDE_DIR/settings.json'
d=json.load(open(f))
d['statusLine']={'type':'command','command':'npx ccusage statusline 2>/dev/null; bash $CLAUDE_DIR/hooks/statusline-segment.sh 2>/dev/null','padding':0}
json.dump(d,open(f,'w'),indent=2)
print('  ✓ Statusline configured (ccusage + ace-kit segment)')
" 2>/dev/null || echo "  ⚠ Could not auto-configure statusline"
        else
          echo "  ⚠ statusLine already configured — add ace-kit segment manually"
          echo "    Append to your statusline command:"
          echo "    bash $CLAUDE_DIR/hooks/statusline-segment.sh"
        fi
      fi
    else
      echo "  ⚠ npx not found — install Node.js first, then: npm install -g ccusage"
    fi
    ;;
  tokscale)
    if command -v npx &>/dev/null; then
      echo "  Installing tokscale..."
      npm install -g tokscale 2>/dev/null && echo "  ✓ tokscale installed (run: npx tokscale)" || \
        echo "  ⚠ Install failed — run manually: npm install -g tokscale"
    else
      echo "  ⚠ npx not found — install Node.js first, then: npm install -g tokscale"
    fi
    ;;
  skip)
    echo "  Skipped. Install later with: npm install -g ccusage"
    ;;
esac

echo ""
echo "  ────────────────────"
echo ""
echo "  ✓ ace-kit installed! Here's what to do next:"
echo ""
echo "    1. cd into your project"
echo "    2. Run /ace_bootstrap     ← scans your code, generates CLAUDE.md"
echo "    3. Run /ace_doctor        ← check your score (aim for 80+)"
echo "    4. Start coding!          ← the AI now knows your project"
echo ""
echo "  Not sure what to do?  Run /ace_help for a full guide."
echo "  New to AI coding?    CLAUDE.md = a cheat sheet the AI reads"
echo "                       every session so it knows your project."
echo ""
