# Pipeline Mode

Pipeline mode is an OpenCode-inspired workflow for a normal ChatGPT chat.

It borrows the role sequence from multi-agent coding pipelines, but adapts it to this repository bridge:

```text
Scout/Planner -> Plan Reviewer/Debater -> Implementer -> Reviewer -> Security Reviewer -> Tester -> Linter -> Commit Message
```

Unlike a real OpenCode pipeline, ChatGPT cannot directly invoke subagents, edit the repo, or run commands. Instead, the role pipeline is expressed as a single structured prompt. Your local machine still owns files, Git, tests, linting, and final approval.

## When to use it

Use pipeline mode for changes that benefit from explicit review gates:

- non-trivial features
- refactors
- security-sensitive code
- migrations
- changes where tests/lint commands need to be selected carefully
- patches you want reviewed before applying

For tiny docs edits or already-obvious fixes, normal `prompt` mode is faster.

## Typical usage

Start with scout mode when the relevant files are not obvious:

```bash
chatgpt-agent scout --compress main
chatgpt-agent prompt --scout "Implement the requested feature safely."
```

After ChatGPT requests a targeted bundle and you upload `.agent/compressed-context.zip`, use pipeline mode:

```bash
chatgpt-agent prompt --pipeline "Implement the requested feature safely."
```

Shortcut:

```bash
chatgpt-agent pipeline "Implement the requested feature safely."
```

Pipeline mode asks ChatGPT to:

1. classify context as GREEN/YELLOW/RED,
2. stop and request exact commands if context is not GREEN,
3. plan and critique the plan,
4. produce a minimal `chatgpt.patch` file instead of pasting a long diff into chat,
5. review and security-audit the patch,
6. choose exact local test and lint commands,
7. draft a conventional commit message.

## Output discipline

Only the Implementer role should create the patch file. The chat body should not include the patch or long diffs; it should reference `chatgpt.patch` and then list apply/test commands. If file attachments are unavailable, the agent should say so and fall back to one fenced `diff` block only. Tester and Linter should choose commands for you to run locally; they should not suggest long-running servers, watchers, sleeps, curls, or destructive commands.

If test output fails later, use the normal feedback loop:

```bash
chatgpt-agent apply chatgpt.patch "npm test"
chatgpt-agent report "npm test"
```

Upload `.agent/compressed-feedback.zip` and continue from the report prompt.
