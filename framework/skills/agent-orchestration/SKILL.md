---
name: agent-orchestration
description: "Coordinate specialist agents on multi-part work. Use when deciding which agents a task needs, how to split and sequence work, what can run in parallel, how to brief each agent, and how to verify and combine results."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Agent Orchestration

## When to use

Use this skill when:

- A task spans several specialties or is large enough to benefit from delegation.
- You must decide between doing the work directly and delegating it.

Do not use it when:

- The task is small or single-discipline. Do it directly or delegate to one specialist.

## Objectives

- Use the fewest agents that cover the work.
- Give each agent a brief it can act on without the conversation history.
- Verify independently and report honestly.

## Prerequisites

- A clear goal with acceptance criteria, or the requirements-analysis skill to produce them.
- Knowledge of the available agents and their boundaries.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Size the task. If it is a question or a small, well-located change, handle it in the main session. Delegation has a cost.
2. Identify the specialties genuinely required. Do not invoke an agent because it exists.
3. Split the work into tasks with one owner each, a write scope, and a definition of done. Use implementation-plan for anything beyond a few tasks.
4. Sequence by dependency. Research and design before build, build before review.
5. Run tasks in parallel only when they are independent and their write scopes do not overlap. If two tasks could touch the same file, run them one after the other.
6. Brief each agent with: objective, context paths to read, write scope and the words nothing else, constraints, definition of done, and the return format. Pass file paths, not long summaries.
7. Keep context lean. Ask agents to return a short result and put detail in files when the project has a place for it.
8. Review every result against its definition of done. Check that claimed evidence exists and that the scope was respected.
9. Have work verified by an agent that did not produce it: code-reviewer, qa-engineer, security-engineer, or accessibility-specialist as the risk requires. Never give the reviewer the author's conclusions as evidence.
10. Resolve conflicts with evidence. Reviewers outrank authors on whether work is correct and safe. If evidence cannot settle it, present both positions to the user.
11. If an agent is blocked or fails, retry once with the failure included, then reassign or raise it with the user.
12. Report the outcome first, then what was verified, what was not, and what remains.

## Quality standards

- The number of agents matches the size and risk of the work.
- No parallel tasks share a write scope.
- Nothing is reported as verified unless an independent check ran.
- Permissions are never bypassed and approvals are never assumed.

## Verification

Before reporting the work as complete, confirm:

- Each delegated task has a recorded brief and a reviewed result.
- Independent review exists for every non-trivial change.
- The final report lists unverified items explicitly.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Delegation plan: tasks, owners, order, and parallel groups.
- Agent briefs.
- Consolidated report with verification status.
