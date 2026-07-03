# Task State

## Goal
Refactor auth middleware to use SessionService without changing the public API.

## Confirmed architecture
- `src/auth/middleware.ts` handles request auth.
- `src/session/SessionService.ts` validates session tokens.
- Tests live under `tests/auth`.

## Decisions and constraints
- Preserve cookie names.
- Expired sessions should return 401, not 500.
- Do not change public API routes.

## Current status
- Patch v1 applied.
- Typecheck passes.
- One test fails for expired sessions.

## Files currently relevant
- src/auth/middleware.ts
- src/session/SessionService.ts
- tests/auth/middleware.test.ts

## Stale assumptions to ignore
- Earlier idea to rename the session cookie was rejected.
