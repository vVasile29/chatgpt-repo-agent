# Context Strategy

Do not upload the full repo unless it is tiny. Send the smallest working set that lets the model produce a patch that applies cleanly.

## Green / Yellow / Red

Use `chatgpt-agent size` to estimate bundle size.

```text
GREEN  < 30K estimated tokens
YELLOW < 90K estimated tokens
RED    >= 90K estimated tokens
```

These are conservative bands. A large context window is not a reason to upload noisy context. Patch accuracy usually improves with smaller, fresher context.

## What to keep full

```text
files to edit
related tests
current git diff
error stack traces
small configs
TASK_STATE.md
AGENT_MEMORY.md
```

## What to compress

```text
large unchanged source files
old logs
large branch patches
repo-wide file lists
snapshots
fixtures when not directly relevant
```

## What to drop

```text
node_modules
build output
coverage
binary assets
fonts
media
database dumps
real secrets
```

## Behavioral signs context is stale

```text
The model asks for files already provided.
The model patches against old code.
The patch does not apply.
It confuses similarly named modules.
It becomes generic instead of file-specific.
It forgets task constraints.
```

When that happens, use `AGENT_MEMORY.md` and `reset-context`.


## Scout bundles

Scout bundles are intentionally lightweight. They include repository shape, tracked files, extension summaries, Git status, recent commits, and changed-file metadata. They are designed for planning the next collection step, not for implementation.

Use scout bundles when:

- the repo is large;
- you do not know which files are relevant;
- the task mentions a feature area but not concrete paths;
- you want ChatGPT to provide exact `rg`, `find`, and `pack` commands.

After a scout bundle, ChatGPT should classify context as YELLOW unless it has enough exact files to patch safely.
