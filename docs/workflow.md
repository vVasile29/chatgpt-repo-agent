# Workflow

The bridge has one core idea: ChatGPT produces patches; your local machine owns repo state and verification.

## First task

```bash
chatgpt-agent init
chatgpt-agent pack --compress main src tests README.md
chatgpt-agent prompt "Describe the task here."
```

Then:

1. Upload `.agent/compressed-context.zip` to ChatGPT.
2. Paste `.agent/prompt.txt`.
3. Ask for a `chatgpt.patch` file instead of an inline diff.
4. Save the patch locally.

## Apply and verify

```bash
chatgpt-agent apply chatgpt.patch "npm test"
```

For Python:

```bash
chatgpt-agent apply chatgpt.patch "pytest"
```

For multiple checks:

```bash
chatgpt-agent apply chatgpt.patch "npm run typecheck && npm test && npm run build"
```

## Continue after failure

```bash
chatgpt-agent report "npm test"
```

Then upload `.agent/compressed-feedback.zip` and paste the continuation prompt.

## Commit successful patches

When tests pass:

```bash
git diff --stat
git add .
git commit -m "Implement task"
```

## Reset stale context

After several iterations:

1. Ask ChatGPT to create `AGENT_MEMORY.md`.
2. Save it to `.agent/AGENT_MEMORY.md`.
3. Run:

```bash
chatgpt-agent reset-context "Continue the current task" main
```

Upload `.agent/reset-context.zip` and paste `.agent/reset/PROMPT.txt`.


## Tandem scout-first workflow

Use this when you do not know the relevant files yet.

```bash
chatgpt-agent scout --compress main
chatgpt-agent prompt --scout "Your task"
```

Upload `.agent/compressed-scout.zip` and paste `.agent/prompt.txt`. ChatGPT should return exact commands to collect the next context bundle.

If ChatGPT asks for search output, run it through `capture`:

```bash
chatgpt-agent capture search-name -- 'rg -n "keyword|TypeName" src tests || true'
```

Then pack the requested files/search outputs:

```bash
chatgpt-agent pack --compress main .agent/requested/search-name.txt src/relevant tests/relevant
```

## Pipeline prompt mode

After a targeted context bundle is uploaded, use pipeline mode when the task should go through explicit review gates:

```bash
chatgpt-agent prompt --pipeline "Implement the requested change safely."
```

or:

```bash
chatgpt-agent pipeline "Implement the requested change safely."
```

The pipeline prompt asks ChatGPT to act through these roles in order:

```text
Scout/Planner -> Plan Reviewer/Debater -> Implementer -> Reviewer -> Security Reviewer -> Tester -> Linter -> Commit Message
```

If the context is not GREEN, ChatGPT should stop before implementation and ask for one exact `capture`/`pack` command block. If the context is GREEN, only the Implementer role should produce the `chatgpt.patch` file; later roles review it and choose local commands for you to run.
