# ChatGPT Repo Agent Bridge

A lightweight, patch-based workflow for using a normal ChatGPT chat as a coding agent without giving ChatGPT direct access to your repository.

It turns this manual loop:

```text
copy files → paste prompt → get patch → apply patch → run tests → paste logs
```

into this tandem loop:

```text
chatgpt-agent scout --compress → upload scout zip → paste scout prompt
ChatGPT tells you exactly which rg/find/pack command to run next
chatgpt-agent pack --compress → upload targeted context zip → paste implementation prompt
ChatGPT provides `chatgpt.patch`
chatgpt-agent apply/report → upload feedback zip → next patch

Optional pipeline mode adds explicit planner/debater/implementer/reviewer/security/tester/linter/commit-msg roles before the patch is accepted
```

This is intentionally **not** a fully autonomous coding agent. It is a local bridge: your machine keeps repo access, Git, tests, secrets, and build tools; ChatGPT receives focused context bundles and returns auditable patch files.

## Why this exists

Full coding agents are convenient, but they often require direct repo access, API usage, cloud sandboxes, or IDE integration. This project optimizes for:

- one normal ChatGPT chat
- private repos without granting repo access
- tandem context discovery, so you do not need to know relevant files up front
- low-friction upload/download workflow
- patch-first, human-reviewable changes
- local tests as ground truth
- cheap context bundles instead of huge repo uploads
- Debian/X11-friendly clipboard/file handoff

## Install

Clone or unzip this repo, then run:

```bash
./install.sh
```

Or install manually:

```bash
mkdir -p ~/.local/bin
cp bin/chatgpt-agent ~/.local/bin/
cp bin/agent-compress ~/.local/bin/
cp bin/agent-reset-context ~/.local/bin/
cp bin/agent-scout ~/.local/bin/
cp bin/agent-pipeline ~/.local/bin/
chmod +x ~/.local/bin/chatgpt-agent ~/.local/bin/agent-compress ~/.local/bin/agent-reset-context ~/.local/bin/agent-scout ~/.local/bin/agent-pipeline
```

Make sure `~/.local/bin` is on your `PATH`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

For Debian 13 on X11:

```bash
sudo apt update
sudo apt install git bash python3 rsync zip xclip xdg-utils
```

Required dependencies:

```text
git bash python3 rsync zip
```

Optional clipboard/file handoff helpers:

```text
Debian/X11: xclip xdg-utils
Wayland: wl-clipboard xdg-utils
macOS: pbcopy/open/osascript built in
Windows/WSL: clip.exe if available
```

If clipboard integration ever gets in your way, disable it for a command:

```bash
CHATGPT_AGENT_NO_CLIPBOARD=1 chatgpt-agent prompt --scout "Update the README."
```

## Quick start: tandem mode

Run these commands inside the repository you want ChatGPT to work on, not inside this tool repo.

```bash
cd ~/workspace/my-project
chatgpt-agent init
```

This creates:

```text
.agent/TASK_STATE.md
.agentignore
```

and adds `.agent/` to `.gitignore`.

### 1. Scout first

Do not guess the relevant files. Start with a cheap scout bundle:

```bash
chatgpt-agent scout --compress main
chatgpt-agent prompt --scout "Update the README based on the current repository behavior."
```

Upload this file to ChatGPT:

```text
.agent/compressed-scout.zip
```

Paste the generated prompt from:

```text
.agent/prompt.txt
```

ChatGPT should **not implement yet**. It should tell you the exact next command to run, often something like:

```bash
mkdir -p .agent/requested
chatgpt-agent capture readme-search -- 'rg -n "README|usage|install|docker|api|test" . || true'
chatgpt-agent pack --compress main .agent/requested/readme-search.txt README.md docs package.json pyproject.toml docker-compose.yml
```

### 2. Run the requested command

Copy the command ChatGPT gave you and run it locally. Then upload the new context zip:

```text
.agent/compressed-context.zip
```

Then generate and paste an implementation prompt:

```bash
chatgpt-agent prompt "Update the README based on the targeted context. Provide a `chatgpt.patch` file and do not paste long diffs into chat."
```

### 3. Apply and test the patch

Download or save the provided `chatgpt.patch`, then run:

```bash
chatgpt-agent apply chatgpt.patch "npm test"
```

For Python:

```bash
chatgpt-agent apply chatgpt.patch "pytest"
```

For a larger frontend check:

```bash
chatgpt-agent apply chatgpt.patch "npm run typecheck && npm test && npm run build"
```

### 4. Report failures back

If tests fail, create a feedback bundle:

```bash
chatgpt-agent report "npm test"
```

Upload:

```text
.agent/compressed-feedback.zip
```

Paste the continuation prompt copied from:

```text
.agent/feedback/next-prompt.txt
```

## Pipeline mode

Pipeline mode is inspired by OpenCode-style multi-agent coding pipelines, but it is adapted for a normal ChatGPT chat window. Instead of real subagents with repo access, one prompt asks ChatGPT to run the same role sequence explicitly:

```text
Scout/Planner -> Plan Reviewer/Debater -> Implementer -> Reviewer -> Security Reviewer -> Tester -> Linter -> Commit Message
```

Use it after a targeted context bundle is uploaded:

```bash
chatgpt-agent prompt --pipeline "Implement the requested feature safely."
```

Shortcut:

```bash
chatgpt-agent pipeline "Implement the requested feature safely."
```

Pipeline mode is best for non-trivial features, refactors, security-sensitive changes, and patches you want reviewed before applying. It still keeps the same local safety boundary: ChatGPT provides a `chatgpt.patch` file, and you apply/test it locally.

If context is not GREEN, the pipeline prompt tells ChatGPT to stop before implementation and request one exact `capture`/`pack` command block for the next upload.

## Direct pack mode

If you already know the relevant files, skip scout mode:

```bash
chatgpt-agent pack --compress main README.md docs src tests
chatgpt-agent prompt "Implement X safely. Provide a chatgpt.patch file and do not paste long diffs into chat."
```

Upload:

```text
.agent/compressed-context.zip
```

This is faster, but scout mode is safer for large or unfamiliar repos.

## Commands

### `init`

Initializes support files in the target repo.

```bash
chatgpt-agent init
```

Creates:

```text
.agent/TASK_STATE.md
.agentignore
```

### `scout`

Builds a lightweight discovery bundle. Use this when you do not know which files are relevant yet.

```bash
chatgpt-agent scout [--compress] [--no-common] [base-branch]
```

Examples:

```bash
chatgpt-agent scout --compress main
chatgpt-agent scout --compress --no-common develop
```

The scout bundle includes:

- repo summary
- `git status --short`
- recent commits
- tracked file list
- compact repo tree
- extension and directory summaries
- working tree changed-file metadata
- branch changed-file metadata versus the base branch
- common config files unless `--no-common` is used
- `.agent/TASK_STATE.md`
- `.agent/AGENT_MEMORY.md` if present

It intentionally does **not** include full source directories or huge diffs. Its purpose is to let ChatGPT decide the next collection command.

### `prompt --scout`

Generates a scout/planner prompt for the ChatGPT window.

```bash
chatgpt-agent prompt --scout "Fix the failing auth tests without changing public API."
```

The scout prompt tells ChatGPT to:

- classify context as GREEN/YELLOW/RED
- avoid writing code too early
- infer likely relevant areas
- return exact `rg`, `find`, `git`, `capture`, and `pack` commands for the next context bundle

The prompt is written to:

```text
.agent/prompt.txt
```

and copied to clipboard where possible. On Debian/X11, clipboard copying uses a backgrounded `xclip` helper. To skip clipboard handling entirely, prefix the command with `CHATGPT_AGENT_NO_CLIPBOARD=1`.

### `capture`

Runs a local discovery command and saves its output under `.agent/requested/` so it can be packed into the next bundle.

```bash
chatgpt-agent capture name -- "command to run"
```

Examples:

```bash
chatgpt-agent capture auth-search -- 'rg -n "auth|session|middleware|cookie" src tests || true'
chatgpt-agent capture route-files -- 'find src -maxdepth 3 -type f | sort'
chatgpt-agent capture failing-test -- 'npm test -- auth.test.ts || true'
```

Outputs:

```text
.agent/requested/name.txt
```

Then include that file in the next bundle:

```bash
chatgpt-agent pack --compress main .agent/requested/auth-search.txt src/auth tests/auth package.json
```

### `pack`

Builds a targeted implementation bundle.

```bash
chatgpt-agent pack [--compress] [--no-changed] [base-branch] [paths...]
```

Examples:

```bash
chatgpt-agent pack --compress main src/auth tests/auth README.md
chatgpt-agent pack --compress --no-changed main docs README.md
```

The bundle includes:

- repo summary
- `git status --short`
- recent commits
- tracked file list
- working diff
- branch diff versus base branch
- common config files
- `.agent/TASK_STATE.md`
- `.agent/AGENT_MEMORY.md` if present
- user-specified paths
- files changed on the branch unless `--no-changed` is used

### `prompt`

Generates a reusable implementation prompt for the ChatGPT window.

```bash
chatgpt-agent prompt "Fix the failing auth tests without changing public API."
```

The prompt is written to:

```text
.agent/prompt.txt
```

and copied to clipboard where possible.

### `prompt --pipeline`

Generates an OpenCode-inspired role pipeline prompt. Use this after uploading a targeted implementation bundle when you want explicit planning, plan critique, implementation, review, security review, test selection, lint selection, and commit-message drafting.

```bash
chatgpt-agent prompt --pipeline "Implement X safely."
```

The generated prompt preserves this project's local-first boundary: ChatGPT does not edit files or run commands. It provides a `chatgpt.patch` file and exact commands for you to run locally.

### `pipeline`

Shortcut for `prompt --pipeline`.

```bash
chatgpt-agent pipeline "Implement X safely."
```

### `apply`

Checks and applies a patch, then optionally runs tests.

```bash
chatgpt-agent apply chatgpt.patch "pytest"
```

It saves run artifacts under:

```text
.agent/runs/YYYYMMDD-HHMMSS/
```

### `report`

Packages current diff, status, logs, and a continuation prompt.

```bash
chatgpt-agent report "pytest"
```

Outputs:

```text
.agent/feedback.zip
.agent/compressed-feedback.zip
.agent/feedback/next-prompt.txt
```

### `compress`

Compresses an existing context directory.

```bash
chatgpt-agent compress .agent/context .agent/compressed
```

Compression keeps high-signal files whole, summarizes large source files, compresses large patches, extracts error-focused logs, and writes a manifest.

### `size`

Estimates context size.

```bash
chatgpt-agent size .agent/context
```

Rough status bands:

```text
GREEN  < 30K estimated tokens
YELLOW < 90K estimated tokens
RED    >= 90K estimated tokens
```

These are intentionally conservative. For code work, focused current context usually beats giant context.

### `handoff`

Copies a file path to the clipboard and opens/reveals the folder when possible.

```bash
chatgpt-agent handoff .agent/compressed-context.zip
```

On Debian/X11 this uses `xclip` and `xdg-open` if installed.

### `reset-context`

Creates a clean continuation bundle when the chat is stale.

```bash
chatgpt-agent reset-context "Continue fixing the remaining failing auth test" main
```

Outputs:

```text
.agent/reset-context.zip
.agent/reset/PROMPT.txt
```

## Recommended ChatGPT behavior

In tandem mode, the first ChatGPT response should usually say something like:

```text
Context status: YELLOW

What I can infer:
- This appears to be a TypeScript backend with tests under tests/.
- Auth-related names appear in src/auth and src/session.

What is missing:
- Current auth middleware implementation
- Session service API
- Relevant auth tests
```

Then it should provide one copy-pasteable command block:

```bash
mkdir -p .agent/requested
chatgpt-agent capture auth-search -- 'rg -n "auth|session|middleware|cookie|401|unauthorized" src tests || true'
chatgpt-agent pack --compress main .agent/requested/auth-search.txt src/auth src/session tests/auth package.json
```

And tell you to upload:

```text
.agent/compressed-context.zip
```

Only after the targeted bundle is uploaded should ChatGPT implement.

## Context strategy

For most tasks, do not send the whole repo. Send tiers:

### Tier 1: scout/planning

```text
repo-files.txt
repo-tree.txt
repo-shape.md
recent-commits.txt
branch-diff-stat.txt
branch-changed-files.txt
README.md
package/config files
```

### Tier 2: implementation

```text
relevant source files
related tests
schemas/types/interfaces
captured rg/find outputs
current failing logs
```

### Tier 3: deep repair

```text
full module directory
fixtures
migrations
snapshots
API contracts
```

If the patch quality degrades, reset with `.agent/AGENT_MEMORY.md` plus the current diff.

## Keeping task memory

Every few iterations, ask ChatGPT:

```text
Compact the current task state into AGENT_MEMORY.md.
Include goal, confirmed architecture, files edited, tests run, current failures, constraints, stale assumptions, and exact files needed next.
Keep it under 1500 words.
```

Save the result as:

```text
.agent/AGENT_MEMORY.md
```

Then use:

```bash
chatgpt-agent reset-context "Continue the current task" main
```

## Safety and privacy

The tool excludes common secrets and generated files by default, but you should still inspect bundles before uploading.

Useful checks:

```bash
unzip -l .agent/compressed-context.zip
less .agent/compressed/COMPRESSION_MANIFEST.md
```

Add extra excludes to `.agentignore`.

Never upload:

```text
.env files with real credentials
private keys
production dumps
customer data
large proprietary binaries
```

The compressor includes a simple regex-based secret redaction pass, but it is not a substitute for reviewing what you upload.

## GitHub publishing

This zip is already structured like a GitHub repo. To publish it:

```bash
git init
git add .
git commit -m "Initial ChatGPT repo agent bridge"
git branch -M main
git remote add origin git@github.com:<you>/chatgpt-repo-agent.git
git push -u origin main
```

## License

MIT.
