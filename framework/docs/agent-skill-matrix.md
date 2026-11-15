# Agent to skill matrix

Generated from the agent definitions. `P` means the skill is preloaded through the agent's `skills` field.
`O` means the agent loads it on demand with the Skill tool. The validator checks this file against the agents.

## By agent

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

## By skill

| Skill | Agents (P preloaded, O on demand) |
|---|---|
| `project-audit` | `lead-orchestrator` O, `product-manager` O, `software-architect` O, `technical-writer` O |
| `requirements-analysis` | `lead-orchestrator` O, `product-manager` P, `ux-designer` O |
| `implementation-plan` | `lead-orchestrator` O, `product-manager` O, `software-architect` O |
| `technical-research` | `technical-researcher` P |
| `system-design` | `software-architect` P |
| `architecture-review` | `software-architect` P, `security-engineer` O, `code-reviewer` O |
| `api-design` | `software-architect` O, `backend-engineer` O, `technical-writer` O |
| `database-design` | `software-architect` O, `database-engineer` P |
| `frontend-development` | `frontend-engineer` P |
| `backend-development` | `backend-engineer` P, `database-engineer` O, `automation-engineer` O |
| `app-development` | `application-engineer` P |
| `code-refactoring` | `frontend-engineer` O, `backend-engineer` O, `application-engineer` O, `performance-engineer` O |
| `debugging` | `frontend-engineer` O, `backend-engineer` O, `application-engineer` O, `database-engineer` O, `automation-engineer` O, `qa-engineer` O, `performance-engineer` O |
| `dependency-review` | `technical-researcher` O, `automation-engineer` O, `devops-engineer` O, `security-engineer` O, `code-reviewer` O |
| `ui-design` | `ui-designer` P, `design-system-architect` O |
| `ux-review` | `product-manager` O, `ux-designer` P, `accessibility-specialist` O |
| `design-system` | `ui-designer` O, `design-system-architect` P |
| `responsive-design` | `frontend-engineer` O, `ui-designer` O, `design-system-architect` O, `accessibility-specialist` O |
| `dashboard-design` | `ui-designer` O, `ux-designer` O |
| `accessibility-audit` | `ux-designer` O, `design-system-architect` O, `accessibility-specialist` P |
| `ai-integration` | `ai-engineer` P |
| `agent-orchestration` | `lead-orchestrator` P, `ai-engineer` O |
| `prompt-engineering` | `ai-engineer` P |
| `security-audit` | `devops-engineer` O, `security-engineer` P |
| `offline-compliance` | `technical-researcher` O, `application-engineer` O, `ai-engineer` O, `automation-engineer` O, `devops-engineer` O, `security-engineer` O |
| `code-review` | `code-reviewer` P |
| `test-generation` | `frontend-engineer` O, `backend-engineer` O, `application-engineer` O, `ai-engineer` O, `automation-engineer` O, `qa-engineer` P |
| `regression-testing` | `devops-engineer` O, `qa-engineer` P, `performance-engineer` O |
| `performance-audit` | `database-engineer` O, `devops-engineer` O, `qa-engineer` O, `performance-engineer` P |
| `technical-documentation` | `devops-engineer` O, `technical-writer` P |
