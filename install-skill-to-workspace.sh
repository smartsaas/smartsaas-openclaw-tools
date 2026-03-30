#!/usr/bin/env bash
# Copy the smartsaas skill into a folder that is inside OpenClaw's workspace
# so OpenClaw loads it (it only loads skills whose path is inside the configured root).
#
# Usage:
#   ./install-skill-to-workspace.sh
#     -> copies to ~/.openclaw/workspace/skills/smartsaas
#   ./install-skill-to-workspace.sh /path/to/workspace/skills
#     -> copies to /path/to/workspace/skills/smartsaas
#
set -e
REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${1:-$HOME/.openclaw/workspace/skills}"
mkdir -p "$TARGET_DIR"
cp -R "$REPO_ROOT/skills/smartsaas" "$TARGET_DIR/"
chmod +x "$TARGET_DIR/smartsaas/scripts/"*.sh
ABSOLUTE="$(cd "$TARGET_DIR" && pwd)"
echo ""
echo "Done. Skill copied to: $ABSOLUTE/smartsaas"
echo ""
echo "In ~/.openclaw/openclaw.json set:"
echo "  \"skills\": { \"load\": { \"extraDirs\": [\"$ABSOLUTE\"] }, ... }"
echo ""
echo "Then restart OpenClaw so it loads the skill from inside the workspace."
