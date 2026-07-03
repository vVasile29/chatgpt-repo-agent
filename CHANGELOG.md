# Changelog

## 0.3.1

Tightens generated prompt output discipline.

- Pins follow-up context uploads to `.agent/compressed-context.zip` after `chatgpt-agent pack --compress` so agents do not invent random archive names
- Instructs implementation, pipeline, feedback, and reset prompts to provide `chatgpt.patch` as a patch file instead of pasting long diffs into chat
- Documents the patch-file-first workflow and fallback behavior when the chat interface cannot attach files

## 0.3.0

Adds OpenCode-inspired role pipeline prompts for ChatGPT chat-window workflows.

- Added `chatgpt-agent prompt --pipeline` for planner/debater/implementer/reviewer/security/tester/linter/commit-msg role sequencing
- Added `chatgpt-agent pipeline` and `agent-pipeline` as shortcuts for pipeline prompt generation
- Added `docs/pipeline-mode.md` and `prompts/pipeline.md`
- Updated install, smoke tests, README, workflow docs, and tandem-mode docs
- Kept the local-first boundary: ChatGPT still returns patches and exact local commands instead of editing/running directly

## 0.2.1

Fixes scout prompt generation on POSIX shells and improves Debian/X11 clipboard behavior.

- Fixed `prompt --scout` so Markdown code fences are written literally instead of being executed by shell heredoc expansion
- Added safer backgrounded `xclip`/`xsel` clipboard handling so commands return immediately on X11
- Added `CHATGPT_AGENT_NO_CLIPBOARD=1` escape hatch for fully manual clipboard behavior
- Reduced scout bundle noise by excluding lockfiles from scout common files

## 0.2.0

Adds tandem scout-first workflows for large repositories.

- Added `chatgpt-agent scout` to create lightweight repo discovery bundles
- Added `chatgpt-agent prompt --scout` for Scout/Planner-only ChatGPT turns
- Added `chatgpt-agent capture name -- "command"` to save grep/find/test discovery outputs under `.agent/requested/`
- Added compact repo tree and repository shape summaries to scout bundles
- Added `agent-scout` wrapper and installer support
- Added tandem-mode documentation and scout prompt template
- Updated README with scout -> targeted pack -> patch workflow

## 0.1.0

Initial release.

- Context packing with Git metadata and focused files
- Prompt generation for ChatGPT chat-window workflows
- Patch application and local test execution
- Feedback bundle generation
- Deterministic context compression
- Context size estimation
- Clipboard/file handoff helpers for X11, Wayland, macOS, and WSL
- Reset-context workflow with task memory support
