# Claude Code — multi-agent team

A seven-role agent team for **Claude Code**: one Supervisor coordinating a Researcher, Planner,
Executor, QA, Security Architect, and Monitor, with written contracts, explicit gates, and
machine-checkable handoffs.

The same team exists for other platforms — the roles, contracts and gates are identical; only the
native format differs. This port is generated from the DeepSeek Harness pack (`multi-agent`), which is
the reference implementation.

## Install

Clone into the repository you want worked on (the team writes where the repository is):

```bash
git clone <this repo> .multi-agent-tmp && \
  cp -R .multi-agent-tmp/CLAUDE.md .multi-agent-tmp/.claude . \
  && cp -R .multi-agent-tmp/team .multi-agent-tmp/scripts . && rm -rf .multi-agent-tmp
```

Or copy the files directly:

| Take | To |
|---|---|
| `CLAUDE.md` | repository root |
| `.claude/agents/` | .claude/agents (worker subagents) |
| `.claude/skills/team-supervisor/` | .claude/skills/team-supervisor/ |
| `team/` | `team/` (contracts and roster) |
| `scripts/validate.mjs` | `scripts/validate.mjs` |

Then run the validator:

```bash
node scripts/validate.mjs
```

## Use

```
claude
> /team-run add a --json flag to scripts/report.mjs

> Use the team-supervisor skill, then delegate to team-researcher.
```

The Supervisor picks a risk tier first. `T0` questions get answered directly; `T1` runs researcher →
planner → executor → qa; `T2` adds security and monitor; `T3` adds human approval gates. See the charter
for the full model.

## How this maps onto Claude Code

- Subagents load the `CLAUDE.md` hierarchy automatically, so the charter reaches every worker without repeating it in the prompt.
- Claude subagents can spawn their own subagents (three layers by default). The team keeps it flat anyway: only the Supervisor is given the `Agent` tool, so the roster stays one level deep and the board stays single-writer.
- `/agents` lists what loaded; a newly created `agents` directory needs a session restart to be discovered.

## Files

| Path | Purpose |
|---|---|
| `.claude/skills/team-supervisor/SKILL.md` | Supervisor (skill) |
| `.claude/agents/team-researcher.md` | Researcher (agent) |
| `.claude/agents/team-planner.md` | Planner (agent) |
| `.claude/agents/team-executor.md` | Executor (agent) |
| `.claude/agents/team-qa.md` | Test & QA (agent) |
| `.claude/agents/team-security.md` | Security Architect (agent) |
| `.claude/agents/team-monitor.md` | Monitor (agent) |
| `CLAUDE.md` | charter: roster, tiers, run layout, envelope, board, gates, escalation |
| `team/contracts/` | envelope, task and plan schemas |
| `scripts/validate.mjs` | checks frontmatter, contracts, cross-references and platform limits |
| `runs/` | per-run records (charter, board, artifacts, report) |

## Verify

```bash
node scripts/validate.mjs
```

It checks that every role definition exists with the platform's required frontmatter, that names and
descriptions respect that platform's limits, that the three contracts parse and accept a valid envelope
while rejecting an invalid one, and that the charter and roster agree with the files on disk.

## Limits worth knowing

- One process, one workspace: teammates share the checkout. No worktrees, no merge step.
- The board is a file (`runs/<run>/board.json`) with a single writer: the Supervisor.
- Artifact existence and envelope-id uniqueness are gate checks (G2), not schema checks.
- Model routing per role is a platform setting, not part of this pack.

## Sources

- [Custom subagents](https://code.claude.com/docs/en/sub-agents)
- [Skills](https://code.claude.com/docs/en/skills)
- [Memory (CLAUDE.md)](https://code.claude.com/docs/en/memory)

Formats verified against those docs at packaging time; platform frontmatter can change, so the
validator is the thing to keep green.
