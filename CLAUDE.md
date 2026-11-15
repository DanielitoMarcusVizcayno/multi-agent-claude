# Agent team

This repository carries a seven-role agent team (Supervisor, Researcher, Planner, Executor, QA, Security,
Monitor). Its charter lives in the `team-protocol` skill, not here, so ordinary sessions do not pay for it.

- Start a team run only when asked: `/team-run <task> [tier]`.
- Workers (`.claude/agents/team-*`) preload `team-protocol`; the Supervisor loads it through `team-supervisor`.
- Anything under `runs/` follows `team-protocol` — load that skill before reading or writing there.

## Conventions

- Text files are LF (`.gitattributes`); skill and agent frontmatter fails validation with CRLF.
- After changing anything in `.claude/`, `team/` or `scripts/`, run both and keep them green:
  - `node scripts/validate.mjs`
  - `node --test scripts/tests/`
- Skill scripts are Node `.mjs` with no dependencies, so they run the same on Windows and Unix.
