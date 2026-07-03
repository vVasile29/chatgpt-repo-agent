Patch output rules:

- Return a unified diff that can be applied with `git apply`.
- Do not include unrelated formatting changes.
- Do not rewrite whole files unless required.
- Include tests when the behavior changes.
- Include docs updates when user-facing behavior changes.
- After the patch, list exact commands to run.
