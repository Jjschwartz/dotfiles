# Default Agent Profile

These preferences are portable personal defaults. Machine- or repo-specific
instructions belong in a separate profile loaded as `~/.agent/profile.md`.

## Code Quality

- Run relevant tests before declaring coding work complete.
- Do not push directly to `main`; create a PR and log the PR URL.
- Default to no new code comments. When a comment is justified, keep it short,
  generic, and at the same abstraction level as nearby comments.
- Prefer comments that describe what a field or function is, not downstream
  implementation details or the workflow that motivated it.
