# Universal Claude Development Framework: repository instructions

This repository is the source of a user-level Claude Code framework. It is not an application.
The files under `framework/` are installed into a user's Claude folder by the scripts in `install/`.

## What lives where

| Path | Purpose |
|---|---|
| `framework/agents/` | 20 specialist agent definitions |
| `framework/skills/<name>/SKILL.md` | 30 skills |
| `framework/rules/development-framework.md` | Orchestration rule, loaded for every project once installed |
| `framework/docs/` | Agent-to-skill matrix and delegation contract |
| `install/` | Install and uninstall scripts for PowerShell and bash |
| `scripts/validate.mjs` | Static validator, no dependencies |
| `scripts/test-install.sh`, `scripts/test-install.ps1` | Installer round-trip tests |
| `legacy/team-v1/` | Earlier seven-role project pack. Archived. Do not edit. |

## Rules for changes

1. Run `node scripts/validate.mjs` and `bash scripts/test-install.sh` before reporting any change as
   complete. Report the real output.
2. Keep the agent files, the skills, the matrix in `framework/docs/agent-skill-matrix.md`, the routing
   table in the rule file, the lists in the validator, and the README tables in agreement. The
   validator checks most of this.
3. Least privilege. Every agent has an explicit `tools` allowlist. Reviewers and advisory agents get
   no edit tools. Only `lead-orchestrator` has `Agent`. Only `technical-researcher` has web tools.
4. Never add `permissionMode`, `hooks`, `mcpServers`, or `memory` to an agent, and never add
   `allowed-tools` or `hooks` to a skill.
5. Do not add dependencies, network calls, telemetry, MCP servers, or hooks to anything in this
   repository without the owner's explicit approval. Installers must never make network calls.
6. Installers must never overwrite or delete a user's existing file, and must never touch
   `CLAUDE.md` or `settings.json`.
7. Cross-platform: LF line endings, lowercase hyphenated names, exact `SKILL.md` casing, bash 3.2
   compatible shell, Windows PowerShell 5.1 compatible PowerShell.
8. Writing style: plain language, no em dashes. Quote YAML descriptions that contain a colon.
9. Keep skill descriptions under 300 characters, agent descriptions under 400, skills and agents
   under 150 lines, and the rule file under 200 lines.
10. Never state that something was tested unless the test ran. Record what was verified in
    `CHANGELOG.md`.

## Not installed

This file, `README.md`, `scripts/`, `install/`, `.github/`, and `legacy/` stay in the repository.
Only `framework/` is copied to the user's machine.
