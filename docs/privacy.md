# Privacy and Safety

This tool is designed to avoid direct repository access by any cloud agent. It still creates uploadable bundles, so you must treat those bundles as data exports.

## Inspect before upload

```bash
unzip -l .agent/compressed-context.zip
less .agent/compressed/COMPRESSION_MANIFEST.md
```

## Exclude repo-specific private files

Add paths to `.agentignore`:

```text
.env
private/
dumps/
customer-data/
*.pem
*.key
```

## Secret redaction

The compressor performs simple regex redaction for obvious `api_key`, `token`, `secret`, and `password` assignments. This is only a convenience feature. It is not a security guarantee.

## Best practice

Prefer task-specific context over huge bundles. Smaller bundles are safer and usually produce better patches.
