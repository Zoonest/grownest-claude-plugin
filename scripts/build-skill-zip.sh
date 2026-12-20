#!/usr/bin/env bash
# Builds dist/grownest-skill.zip for claude.ai (Settings → Capabilities → Skills → Upload skill).
# The zip contains the skill folder (grownest/SKILL.md, grownest/references/…).
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$root/dist"
rm -f "$root/dist/grownest-skill.zip"
cd "$root/plugins/grownest/skills"
zip -rq "$root/dist/grownest-skill.zip" grownest -x '*.DS_Store'
echo "$root/dist/grownest-skill.zip"
