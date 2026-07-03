#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
agent="${1:-$repo_root/bin/chatgpt-agent}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

cd "$tmp"
git init -q
git config user.email test@example.com
git config user.name Test
printf '# smoke\n' > README.md
git add README.md
git commit -qm init

CHATGPT_AGENT_NO_CLIPBOARD=1 "$agent" prompt --scout 'Fix prompt output' >/dev/null
grep -F 'After `chatgpt-agent pack --compress`, tell me to upload exactly `.agent/compressed-context.zip`.' .agent/prompt.txt >/dev/null
grep -F 'File to upload next: `.agent/compressed-context.zip`' .agent/prompt.txt >/dev/null

CHATGPT_AGENT_NO_CLIPBOARD=1 "$agent" prompt --pipeline 'Fix prompt output' >/dev/null
grep -F 'downloadable file named `chatgpt.patch`' .agent/prompt.txt >/dev/null
grep -F 'Do not paste the patch or long diffs into the chat body.' .agent/prompt.txt >/dev/null
grep -F 'do not invent another archive name' .agent/prompt.txt >/dev/null

CHATGPT_AGENT_NO_CLIPBOARD=1 "$agent" prompt 'Fix prompt output' >/dev/null
grep -F 'downloadable file named `chatgpt.patch`' .agent/prompt.txt >/dev/null
grep -F 'Do not paste the patch or long diffs into the chat body.' .agent/prompt.txt >/dev/null
