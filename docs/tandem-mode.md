# Tandem Mode

Tandem mode is for large or unfamiliar repositories where the human should not have to guess which files matter.

The loop is:

```text
scout bundle -> ChatGPT asks for exact commands -> targeted bundle -> patch -> local tests -> feedback bundle
```

## 1. Scout

Run inside the target repository:

```bash
chatgpt-agent scout --compress main
chatgpt-agent prompt --scout "Describe the task here."
```

Upload `.agent/compressed-scout.zip` and paste `.agent/prompt.txt`.

The scout bundle contains repository shape and Git metadata, not full source context. ChatGPT should respond with exact commands for the next bundle.

## 2. Capture searches

When ChatGPT asks for grep/find output, prefer `capture` so the command and exit code are preserved:

```bash
chatgpt-agent capture auth-search -- 'rg -n "auth|session|middleware" src tests || true'
```

This writes:

```text
.agent/requested/auth-search.txt
```

## 3. Pack targeted context

Use the exact command ChatGPT requested, usually like:

```bash
chatgpt-agent pack --compress main .agent/requested/auth-search.txt src/auth tests/auth package.json
```

Upload `.agent/compressed-context.zip`, then paste an implementation prompt:

```bash
chatgpt-agent prompt "Implement the requested fix. Provide a chatgpt.patch file and do not paste long diffs into chat."
```

## 4. Apply and report

```bash
chatgpt-agent apply chatgpt.patch "npm test"
chatgpt-agent report "npm test"
```

Upload `.agent/compressed-feedback.zip` if ChatGPT needs to repair the patch.

## Context colors

Ask ChatGPT to classify context before patching:

```text
GREEN: enough current files/tests/diffs to patch safely
YELLOW: enough to plan, but needs targeted files/searches before patching
RED: stale or insufficient; reset or scout again
```

## Combining tandem mode with pipeline mode

Use scout mode to discover the right files, then pipeline mode to make ChatGPT reason through explicit roles before returning a patch.

```bash
chatgpt-agent scout --compress main
chatgpt-agent prompt --scout "Implement the requested feature safely."
```

After ChatGPT gives you a targeted `capture`/`pack` command and you upload `.agent/compressed-context.zip`, switch to:

```bash
chatgpt-agent prompt --pipeline "Implement the requested feature safely."
```

This keeps file discovery narrow while adding an OpenCode-inspired role sequence for planning, critique, implementation, review, security review, test selection, lint selection, and commit-message drafting.
