# Claude Code — multi-agent team

A seven-role agent team for **Claude Code**: one Supervisor coordinating a Researcher, Planner,
Executor, QA, Security Architect, and Monitor, with written contracts, explicit gates, and
machine-checkable handoffs.

The same team exists for other platforms — the roles, contracts and gates are identical; only the
native format differs. This port derives from the DeepSeek Harness pack (`multi-agent`), the reference
implementation, and is built on [Agent Skills](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview)
for progressive disclosure and deterministic scripts.

## Install

Requires Node 18+ and git. From the root of the repository you want worked on:

```bash
git clone https://github.com/dcvizcayno/multi-agent-claude.git .multi-agent-tmp && \
  cp -R .multi-agent-tmp/.claude .multi-agent-tmp/team .multi-agent-tmp/scripts . && \
  cp -n .multi-agent-tmp/.gitattributes . ; \
  { echo; cat .multi-agent-tmp/CLAUDE.md; } >> CLAUDE.md && rm -rf .multi-agent-tmp
```

`CLAUDE.md` is **appended**, so an existing project memory is kept. If you already have a
`.gitattributes`, make sure it keeps `.md`, `.mjs` and `.json` files as LF (`* text=auto eol=lf`) —
CRLF checkouts break frontmatter parsing, which the validator reports.

Then verify:

```bash
node scripts/validate.mjs
node --test scripts/tests/
```

Restart Claude Code (or run `/agents`) so the new agents are discovered.

## Use

```
claude
> /team-run add a --json flag to scripts/report.mjs
```

The Supervisor picks a risk tier first. `T0` questions get answered directly; `T1` runs researcher →
planner → executor → qa; `T2` adds security and monitor; `T3` adds human approval gates. `/team-run` is
user-only (`disable-model-invocation`), so Claude never starts a team run on its own.

## How it is built on Agent Skills

- **The charter is a skill, not `CLAUDE.md`.** `team-protocol` holds the roster, tiers, envelope, board,
  gates and escalation rules. Ordinary sessions see only its one-line description; worker agents preload
  the full text through their `skills:` field; the Supervisor loads it on demand. `CLAUDE.md` is a short
  pointer.
- **Mechanical steps are scripts.** The Supervisor runs `init-run`, `board`, `check-envelope` and
  `gate-g2` (Node, no dependencies, pre-approved by `allowed-tools`) instead of hand-building run
  directories or eyeballing gate checks. Only script output enters context.
- **Situational guidance loads on demand.** Failure handling and conflict resolution live in
  `team-supervisor/reference/` and are read only when a run goes wrong.
- Only the Supervisor has the `Agent` tool, so the roster stays one level deep and the board stays
  single-writer.

## Files

| Path | Purpose |
|---|---|
| `CLAUDE.md` | short pointer to the team and its conventions (append to yours) |
| `.claude/skills/team-protocol/SKILL.md` | the charter: roster, tiers, run layout, envelope, board, gates, escalation |
| `.claude/skills/team-supervisor/SKILL.md` | Supervisor method |
| `.claude/skills/team-supervisor/scripts/` | `init-run.mjs`, `board.mjs`, `check-envelope.mjs`, `gate-g2.mjs`, shared `lib/team.mjs` |
| `.claude/skills/team-supervisor/reference/` | on-demand guidance |
| `.claude/skills/team-run/SKILL.md` | `/team-run` entry point |
| `.claude/agents/team-*.md` | Researcher, Planner, Executor, QA, Security, Monitor |
| `team/contracts/` | envelope, task and plan schemas |
| `team/manifest.json` | roster, charter and contract paths |
| `scripts/validate.mjs` | integrity checks for roles, every skill, agent preloads, contracts and charter |
| `scripts/tests/` | tests for the scripts and the validator |
| `runs/` | per-run records, created by `init-run.mjs` |

## Supervisor scripts

| Script | Does |
|---|---|
| `init-run.mjs <slug> [--tier T1]` | creates `runs/<run-id>/` with role directories, empty board, event log and charter skeleton |
| `board.mjs <run> show \| import \| set <T-###> <status>` | the only board writer: validates the plan, rejects unknown or cyclic dependencies, refuses to start a task with open dependencies, bumps the revision, logs an event |
| `check-envelope.mjs <file\|-> [--run <run>]` | schema-checks one envelope or a whole agent reply |
| `gate-g2.mjs <run> <file> [--accept]` | mechanical G2: schema, task owner, envelope-id uniqueness, artifact existence and placement, write scope against `git status`; `--accept` records the envelope in `envelopes.jsonl` |

## Verify

`scripts/validate.mjs` checks each skill against the Agent Skills rules (name format and reserved words,
description length, under 500 lines, linked files and scripts exist, scripts parse), rejects CRLF
frontmatter, confirms every worker preloads the charter, and confirms the envelope schema accepts a valid
handoff and rejects bad ones. `scripts/tests/` proves the validator fails on each kind of breakage and
exercises every script end to end against a throwaway repository.

## Limits worth knowing

- One process, one workspace: teammates share the checkout. No worktrees, no merge step.
- `gate-g2.mjs` checks write scope against `git status`, so files changed by concurrent tasks are judged
  against the union of active scopes, not attributed per task.
- Skills use Claude Code-only frontmatter (`disable-model-invocation`, `user-invocable`, `allowed-tools`
  with `${CLAUDE_SKILL_DIR}`); uploading them to claude.ai or the Skills API would need those removed.
- Model routing per role is a platform setting, not part of this pack.

## Sources

- [Agent Skills overview](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview)
- [Skills in Claude Code](https://code.claude.com/docs/en/skills)
- [Custom subagents](https://code.claude.com/docs/en/sub-agents)
- [Memory (CLAUDE.md)](https://code.claude.com/docs/en/memory)

Formats verified against those docs at packaging time; platform frontmatter can change, so the
validator is the thing to keep green.
