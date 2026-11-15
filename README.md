# Universal Claude Development Framework

A user-level engineering environment for Claude Code: 20 specialist agents, 30 reusable skills, and an
orchestration rule that tells the main session when to use them. It is project-independent and
technology-agnostic, and it installs on Windows, macOS, and Ubuntu.

It supports websites, web applications, desktop and mobile applications, AI applications, automation
systems, SaaS platforms, enterprise systems, creative tools, cloud systems, and local-first or
air-gapped projects. It does not assume any of them.

Version 2.0.0. The earlier seven-role project pack is preserved in [`legacy/team-v1/`](legacy/team-v1/).

## Contents

1. [Framework architecture](#1-framework-architecture)
2. [Installation](#2-installation)
3. [Agent directory](#3-agent-directory)
4. [Skills directory](#4-skills-directory)
5. [Agent-to-skill matrix](#5-agent-to-skill-matrix)
6. [Example workflows](#6-example-workflows)
7. [Usage](#7-usage)
8. [Validation](#8-validation)
9. [Troubleshooting](#9-troubleshooting)
10. [Maintenance and extension](#10-maintenance-and-extension)

## 1. Framework architecture

```
You
 |
Main Claude Code session  <-- coordinator; reads rules/development-framework.md
 |        |         |
 |     skills    specialist agents (one level deep, no agent spawns another)
 |   (procedures)   |-- advisory:  product-manager, technical-researcher, software-architect, ux-designer
 |                  |-- builders:  frontend, backend, application, database, ai, automation, devops,
 |                  |              ui-designer, design-system-architect, qa, performance, technical-writer
 |                  |-- reviewers: code-reviewer, security-engineer, accessibility-specialist
 |                  `-- lead-orchestrator (planning for large work)
 `-- independent verification and quality gates before reporting
```

Three layers, each with one job:

| Layer | Location after install | Job |
|---|---|---|
| Orchestration rule | `rules/development-framework.md` | Tells the main session how to size a task, which specialist to pick, how to brief it, when to run in parallel, and what must be verified |
| Agents | `agents/<name>.md` | Specialists with their own context window, a least-privilege tool allowlist, and a fixed return format |
| Skills | `skills/<name>/SKILL.md` | Step-by-step procedures that the main session or an agent loads when the work calls for them |

Design decisions:

- **Your CLAUDE.md is not modified.** Claude Code loads every file in the user-level `rules/` folder
  for all projects, so the orchestration layer ships there and extends your global instructions
  without editing them.
- **The main session coordinates.** Specialists have no `Agent` tool, so delegation stays one level
  deep and every result returns to one place for review.
- **Least privilege.** Every agent has an explicit `tools` allowlist. Advisory agents and reviewers
  cannot edit files. Only `technical-researcher` has web tools. No agent sets a permission mode, hooks,
  MCP servers, or memory.
- **Authors do not certify their own work.** Reviewers are separate agents without edit tools.
- **Process scales with risk.** Four tiers, from "just do it" to "plan, review, security review, and
  ask the user before irreversible steps". Most work is T0 or T1 and uses no agents or one.
- **Context efficiency.** Skill descriptions are short, each agent preloads at most two skills and
  loads the rest on demand, and the rule file stays under 200 lines.
- **No hidden behavior.** Nothing here adds dependencies, network integrations, telemetry, MCP
  servers, or hooks. The installers make no network calls.

Repository layout:

```
framework/
  agents/                     20 agent definitions
  skills/<name>/SKILL.md      30 skills
  rules/development-framework.md
  docs/agent-skill-matrix.md
  docs/delegation-contract.md
install/                      install and uninstall scripts (PowerShell and bash)
scripts/validate.mjs          static validator, no dependencies
scripts/test-install.*        installer round-trip tests
.github/workflows/validate.yml  runs the validator and installer tests on Windows, macOS, Ubuntu
legacy/team-v1/               the earlier seven-role project pack, unchanged
```

## 2. Installation

Requirements: Claude Code, and `git` to fetch this repository. Node.js 18 or later is needed only to
run the validator. The framework itself has no dependencies.

The installer is a dry run by default. It reports what it found and what it would do, and writes
nothing until you add the apply flag. It never overwrites or deletes an existing file and never
touches `CLAUDE.md`, `settings.json`, hooks, or MCP configuration. If one of your own agents or
skills has the same name as a framework file, yours is kept and the framework file is skipped and
reported.

Install location: `%USERPROFILE%\.claude\` on Windows, `~/.claude/` on macOS and Ubuntu. If you set
`CLAUDE_CONFIG_DIR`, that location is used instead.

### Windows (PowerShell 5.1 or later)

```powershell
git clone https://github.com/dcvizcayno/multi-agent-claude.git
cd multi-agent-claude
powershell -ExecutionPolicy RemoteSigned -File .\install\install.ps1          # dry run
powershell -ExecutionPolicy RemoteSigned -File .\install\install.ps1 -Apply   # install
```

`-ExecutionPolicy RemoteSigned` applies to that one command only and changes no system setting. It lets PowerShell run local scripts on machines where the default policy blocks all scripts.

### macOS

```bash
git clone https://github.com/dcvizcayno/multi-agent-claude.git
cd multi-agent-claude
bash install/install.sh            # dry run
bash install/install.sh --apply    # install
```

### Ubuntu

```bash
git clone https://github.com/dcvizcayno/multi-agent-claude.git
cd multi-agent-claude
bash install/install.sh            # dry run
bash install/install.sh --apply    # install
```

### After installing

1. Restart Claude Code. A restart is required the first time an `agents` folder is created.
2. Run `/agents`. The 20 framework agents should be listed.
3. Type `/` and check that the framework skills appear, for example `/project-audit`.
4. Run `/doctor` to see the context cost of the skill listing and any configuration warnings.

### What gets installed

| Destination | Files |
|---|---|
| `agents/` | 20 agent files |
| `skills/` | 30 skill folders, each with one `SKILL.md` |
| `rules/development-framework.md` | The orchestration rule |
| `ucdf/docs/` | The matrix and delegation contract, for reference |
| `ucdf/installed-files.txt` | Install log used by the uninstaller |

### Updating

Uninstall, pull the new version, then install again. The uninstaller keeps any framework file you
have edited, and the installer then reports that file as a conflict and leaves your version in place.

### Uninstalling

```powershell
powershell -ExecutionPolicy RemoteSigned -File .\install\uninstall.ps1          # dry run
powershell -ExecutionPolicy RemoteSigned -File .\install\uninstall.ps1 -Apply
```

```bash
bash install/uninstall.sh            # dry run
bash install/uninstall.sh --apply
```

Only files recorded in the install log are removed, and only if they are unchanged since
installation.

## 3. Agent directory

Access classes: **Advisory** agents are read-only. **Reviewer** agents are read-only and may run the
project's existing checks. **Builder** agents may edit and run commands inside the scope they are
given. **Author** agents may edit but have no shell. **Coordinator** is read-only and can delegate
only when it is run as the main session agent.

| Agent | Access class | Use it for |
|---|---|---|
| `lead-orchestrator` | Coordinator | Plans and coordinates multi-specialist work. |
| `product-manager` | Advisory | Defines what to build and why. |
| `technical-researcher` | Advisory | Investigates technical questions and returns sourced findings. |
| `software-architect` | Advisory | Designs and reviews system architecture. |
| `frontend-engineer` | Builder | Implements web user interfaces. |
| `backend-engineer` | Builder | Implements server-side logic. |
| `application-engineer` | Builder | Implements desktop, mobile, and cross-platform applications. |
| `database-engineer` | Builder | Designs and changes data models and storage. |
| `ai-engineer` | Builder | Builds AI-powered features. |
| `automation-engineer` | Builder | Builds scripts, workflows, and automated pipelines. |
| `devops-engineer` | Builder | Handles build, release, and runtime infrastructure. |
| `ui-designer` | Author | Designs the visual interface. |
| `ux-designer` | Advisory | Designs and evaluates user experience. |
| `design-system-architect` | Builder | Builds and maintains design systems. |
| `accessibility-specialist` | Reviewer | Audits and advises on accessibility. |
| `security-engineer` | Reviewer | Reviews security of designs and code. |
| `qa-engineer` | Builder | Verifies that software works. |
| `code-reviewer` | Reviewer | Reviews code changes independently. |
| `performance-engineer` | Builder | Measures and improves performance. |
| `technical-writer` | Author | Writes and maintains technical documentation. |

Every agent definition contains: purpose, when to delegate and when not to, responsibilities,
operating procedure, skills, permission boundaries, verification requirements, deliverables, and
the shared return format.

## 4. Skills directory

| Skill | What it does |
|---|---|
| `project-audit` | Audit an existing codebase before changing it. |
| `requirements-analysis` | Turn a vague request into clear, testable requirements. |
| `implementation-plan` | Break approved requirements or a design into an ordered, verifiable task plan. |
| `technical-research` | Research a technical question and return verified, sourced findings. |
| `system-design` | Design the architecture for a new system or major feature. |
| `architecture-review` | Review an existing or proposed architecture for soundness. |
| `api-design` | Design or revise an API contract. |
| `database-design` | Design or change a data model and its storage. |
| `frontend-development` | Build or change user interface code for the web. |
| `backend-development` | Build or change server-side logic. |
| `app-development` | Build or change desktop, mobile, or cross-platform application code. |
| `code-refactoring` | Improve code structure without changing behavior. |
| `debugging` | Find and fix the root cause of a defect. |
| `dependency-review` | Evaluate adding, upgrading, or removing a dependency. |
| `ui-design` | Design the visual interface for a screen, component, or flow. |
| `ux-review` | Evaluate how well an interface or flow serves its users. |
| `design-system` | Create, extend, or audit a design system. |
| `responsive-design` | Make an interface work across screen sizes and input types. |
| `dashboard-design` | Design dashboards, admin panels, and data-dense workspaces. |
| `accessibility-audit` | Audit an interface against WCAG 2.2 Level AA. |
| `ai-integration` | Design and build features that use AI models. |
| `agent-orchestration` | Coordinate specialist agents on multi-part work. |
| `prompt-engineering` | Write or improve prompts and instructions for AI models. |
| `security-audit` | Audit code, configuration, or a design for security weaknesses. |
| `offline-compliance` | Verify that a project honors local-first, offline, or air-gapped requirements. |
| `code-review` | Review a code change for correctness, clarity, and maintainability. |
| `test-generation` | Write automated tests for new or existing code. |
| `regression-testing` | Verify that a change has not broken existing behavior. |
| `performance-audit` | Measure and improve performance. |
| `technical-documentation` | Write or update technical documentation. |

Every skill contains: metadata, when to use and when not to, objectives, prerequisites, a numbered
procedure, quality standards, verification, and deliverables.

## 5. Agent-to-skill matrix

`P` is preloaded into the agent's context at startup. `O` is loaded on demand with the Skill tool.
The same data, plus the view by skill, is in
[`framework/docs/agent-skill-matrix.md`](framework/docs/agent-skill-matrix.md). The validator checks
that this mapping, the agent files, and the matrix file all agree.

| Agent | Access class | Preloaded | On demand |
|---|---|---|---|
| `lead-orchestrator` | Coordinator | `agent-orchestration` | `implementation-plan`, `requirements-analysis`, `project-audit` |
| `product-manager` | Advisory | `requirements-analysis` | `implementation-plan`, `ux-review`, `project-audit` |
| `technical-researcher` | Advisory | `technical-research` | `dependency-review`, `offline-compliance` |
| `software-architect` | Advisory | `system-design`, `architecture-review` | `api-design`, `database-design`, `implementation-plan`, `project-audit` |
| `frontend-engineer` | Builder | `frontend-development` | `responsive-design`, `debugging`, `code-refactoring`, `test-generation` |
| `backend-engineer` | Builder | `backend-development` | `api-design`, `debugging`, `code-refactoring`, `test-generation` |
| `application-engineer` | Builder | `app-development` | `debugging`, `code-refactoring`, `offline-compliance`, `test-generation` |
| `database-engineer` | Builder | `database-design` | `debugging`, `performance-audit`, `backend-development` |
| `ai-engineer` | Builder | `ai-integration`, `prompt-engineering` | `agent-orchestration`, `offline-compliance`, `test-generation` |
| `automation-engineer` | Builder | none | `backend-development`, `debugging`, `test-generation`, `dependency-review`, `offline-compliance` |
| `devops-engineer` | Builder | none | `dependency-review`, `security-audit`, `regression-testing`, `performance-audit`, `offline-compliance`, `technical-documentation` |
| `ui-designer` | Author | `ui-design` | `responsive-design`, `dashboard-design`, `design-system` |
| `ux-designer` | Advisory | `ux-review` | `requirements-analysis`, `dashboard-design`, `accessibility-audit` |
| `design-system-architect` | Builder | `design-system` | `ui-design`, `responsive-design`, `accessibility-audit` |
| `accessibility-specialist` | Reviewer | `accessibility-audit` | `responsive-design`, `ux-review` |
| `security-engineer` | Reviewer | `security-audit` | `dependency-review`, `offline-compliance`, `architecture-review` |
| `qa-engineer` | Builder | `test-generation`, `regression-testing` | `debugging`, `performance-audit` |
| `code-reviewer` | Reviewer | `code-review` | `architecture-review`, `dependency-review` |
| `performance-engineer` | Builder | `performance-audit` | `debugging`, `code-refactoring`, `regression-testing` |
| `technical-writer` | Author | `technical-documentation` | `project-audit`, `api-design` |

## 6. Example workflows

These show what the orchestration rule asks the main session to do. You do not have to name agents
yourself. Describe the work and the main session selects them.

### Small fix (T0, no agents)

> Fix the typo in the footer copyright year.

The main session edits the file and reports. No agents, no skills.

### Bug in one area (T1, one specialist)

> The export button does nothing on Safari.

1. Main session, or `frontend-engineer`, applies `debugging`: reproduce, find the cause, fix it, add a
   regression test.
2. The project's checks are run and the results reported.

### New feature on an existing web app (T2)

> Add saved filters to the reports page.

1. `product-manager` turns the request into acceptance criteria (`requirements-analysis`).
2. Main session writes the plan (`implementation-plan`).
3. `backend-engineer` and `frontend-engineer` run in parallel on separate folders against an agreed
   contract.
4. `code-reviewer` and `accessibility-specialist` review in parallel. Both are read-only.
5. `qa-engineer` verifies the acceptance criteria and runs regression checks.
6. `technical-writer` updates the user guide.

### Security-sensitive change (T3)

> Add password reset by email.

1. `product-manager` for criteria, then `software-architect` for the design.
2. `security-engineer` reviews the design before any code is written.
3. `backend-engineer` and `frontend-engineer` implement.
4. `code-reviewer`, then `security-engineer` on the actual diff, then `qa-engineer`.
5. The main session asks for your approval before anything irreversible, such as a migration.

### Local-first desktop tool (air-gapped project)

> Add batch audio export to the desktop studio app. It must work offline.

1. Main session reads the project's constraints and applies `offline-compliance`.
2. `application-engineer` implements. No agent uses the network on this project, and
   `technical-researcher` works from local sources only.
3. `qa-engineer` verifies with the network disabled where possible.
4. `performance-engineer` is used only if export speed is measurably a problem.

### Redesign of an existing interface

> The dashboard feels cluttered. Improve it without breaking anything.

1. Main session applies `project-audit`.
2. `ux-designer` reviews the flows (`ux-review`). `ui-designer` proposes the layout
   (`dashboard-design`).
3. `design-system-architect` consolidates tokens if styles are duplicated.
4. `frontend-engineer` implements incrementally.
5. `accessibility-specialist` and `qa-engineer` verify, including regression checks.

### AI feature

> Add a lyric-suggestion assistant that runs on a local model.

1. `technical-researcher` compares local model options against the hardware.
2. `ai-engineer` builds the integration and an evaluation set (`ai-integration`,
   `prompt-engineering`).
3. `security-engineer` reviews prompt-injection exposure and output handling.
4. `qa-engineer` verifies failure paths: model unavailable, malformed output, timeout.

## 7. Usage

**Let the main session choose.** Describe what you want. The rule file guides Claude to size the task
and pick specialists and skills.

**Name an agent when you want a specific one.**

```
Use the security-engineer agent to review the changes on this branch.
Have the technical-researcher compare SQLite and DuckDB for this project.
```

**Invoke a skill directly** with a slash command:

```
/project-audit
/implementation-plan add offline sync to the notes module
/accessibility-audit src/components/checkout
```

**Run the Lead Orchestrator as the main session** for a large piece of work:

```
claude --agent lead-orchestrator
```

In this mode it can delegate to the other 19 agents and nothing else. It has no edit or shell tools.

**State approvals up front.** Agents assume that new dependencies, network access, and external
services are not approved. If you want them, say so in your request.

**Project instructions win.** A project's own `CLAUDE.md` and your direct instructions take
precedence over the framework rule. Put project constraints, such as "air-gapped" or "no new
dependencies", in the project's `CLAUDE.md`.

## 8. Validation

Three levels of checking exist. Each proves a different thing.

| Check | Command | What it proves | What it does not prove |
|---|---|---|---|
| Static validator | `node scripts/validate.mjs` | Structure, YAML frontmatter, supported field names, tool allowlists and permission boundaries, agent-to-skill mapping, duplicates, size budgets, LF line endings | That Claude Code loads the files |
| Installer round trip | `bash scripts/test-install.sh` or `.\scripts\test-install.ps1` | Dry run writes nothing; existing files are never overwritten; conflicts are skipped; install is idempotent; uninstall removes only unchanged framework files | Behavior on a platform where it was not run |
| Live load | Start Claude Code after installing, then `/agents` and `/doctor` | The agents and skills are discovered by your installed version | That the model always picks the best agent for a task |

The GitHub Actions workflow runs the first two on Windows, macOS, and Ubuntu on every push. See the
Actions tab for current results, and `CHANGELOG.md` for what was verified at each release.

Model behavior, such as which agent Claude chooses for a given request, depends on the model and the
prompt and is not covered by any automated check here.

## 9. Troubleshooting

| Symptom | Cause and fix |
|---|---|
| Agents do not appear in `/agents` | Restart Claude Code. The first agent file in a newly created `agents` folder is only picked up at startup. |
| PowerShell says scripts are disabled | Run it as shown in the installation section, with `-ExecutionPolicy RemoteSigned`. This applies to that one command only. |
| Installer reports conflicts | You already have a file with that name, or an agent using that name. Yours was kept. Rename yours, or leave it; the framework works with the remaining files. |
| A skill is not triggered automatically | Run `/doctor`. With many skills installed, Claude Code shortens the skill listing and drops the least-used descriptions first. Raise `skillListingBudgetFraction` in your settings, or invoke the skill directly with `/skill-name`. |
| A framework skill name matches a built-in or plugin skill | Invoke the one you want explicitly. Plugin skills are namespaced as `plugin:skill`. If the overlap bothers you, delete that framework skill folder. |
| Claude delegates too much or too little | Say so in the request ("do this directly", "use the qa-engineer"), or add a line to your own `CLAUDE.md`. Your instructions take precedence over the rule file. |
| Rule file seems ignored | Check that `rules/development-framework.md` exists in your Claude folder, then run `/doctor`. Long combined instruction files reduce adherence, so keep your own `CLAUDE.md` concise. |
| An agent asks for permission often | Expected. No agent sets a permission mode. Grant permissions through Claude Code's normal prompts or your own settings. |
| An agent says it is blocked | Its brief lacked something. Answer the question it returned and the main session will re-delegate. |
| Shell script fails with `\r` errors | The file was checked out with Windows line endings. Re-clone; `.gitattributes` forces LF. |
| `claude` not found during install | The installer only reports the version and continues. Install Claude Code, then run the checks in "After installing". |
| Something is wrong after an update | Run the uninstaller, then the installer. Files you edited are kept and listed. |

## 10. Maintenance and extension

Run the validator after every change. It is the contract for this repository.

```bash
node scripts/validate.mjs
bash scripts/test-install.sh        # or .\scripts\test-install.ps1 on Windows
```

### Add a skill

1. Create `framework/skills/<name>/SKILL.md` with `name`, `description`, and `metadata` in the
   frontmatter. The folder name and `name` must match, in lowercase with hyphens.
2. Keep the description under 300 characters, lead with what it does, and include a "Use when" clause.
   Quote it if it contains a colon.
3. Include the seven sections: When to use, Objectives, Prerequisites, Procedure, Quality standards,
   Verification, Deliverables.
4. Map it to at least one agent, either in that agent's `skills` list or in its on-demand list.
5. Add the name to `EXPECTED_SKILLS` in `scripts/validate.mjs`, and update
   `framework/docs/agent-skill-matrix.md` and the tables in this README.

### Add an agent

1. Create `framework/agents/<name>.md` with `name`, `description`, and an explicit `tools` allowlist.
2. Choose the narrowest access class that lets it do its job. Do not give a reviewer edit tools. Do
   not add `Agent`, `permissionMode`, `hooks`, `mcpServers`, or `memory`.
3. Include the nine sections used by the existing agents.
4. Preload at most three skills. Preloaded skills are injected in full into the agent's context.
5. Add the agent to the routing table in `framework/rules/development-framework.md`, to
   `EXPECTED_AGENTS` in the validator, to the `Agent(...)` list in `lead-orchestrator.md`, and to the
   matrix and README tables.

### Change the orchestration rule

Keep `framework/rules/development-framework.md` under 200 lines and free of frontmatter. Do not
duplicate content that belongs in a skill; refer to the skill by name instead.

### Tighten or loosen behavior for yourself

- To stop one agent being used, delete its file from your Claude folder, or add a deny rule for
  `Agent(<name>)` in your Claude Code permissions.
- To force a flat hierarchy at the platform level, set the environment variable
  `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=1`.
- To pin a model for all subagents, use `CLAUDE_CODE_SUBAGENT_MODEL`. The agents set no model, so
  they inherit the main session's model by default.

These are your settings. The installer does not change them.

### Compatibility notes

Formats were checked against the official documentation on 2026-11-15:
[subagents](https://code.claude.com/docs/en/sub-agents),
[skills](https://code.claude.com/docs/en/skills),
[memory and rules](https://code.claude.com/docs/en/memory).
Claude Code ignores unknown frontmatter fields without warning, so the validator keeps its own list
of supported fields. Update that list when the platform adds fields you want to use.

### Known limitations

- The framework guides the model; it cannot force it. Rule files and agent instructions are context,
  not enforcement. Enforced controls belong in Claude Code permissions.
- `Bash` access cannot be restricted to read-only commands through the `tools` field. Reviewers are
  instructed to run only existing checks, and Claude Code's permission prompts remain the control.
- When `lead-orchestrator` is invoked as a subagent, the platform ignores its `Agent(...)` allowlist.
  Its instructions tell it to return a plan instead of delegating in that case.
- The legacy pack's validator in `legacy/team-v1/` is checked on Linux only.

## License and attribution

No license file is included yet. Add one before sharing the repository publicly.
