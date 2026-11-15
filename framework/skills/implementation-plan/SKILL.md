---
name: implementation-plan
description: "Break approved requirements or a design into an ordered, verifiable task plan. Use when work spans several files or steps, needs sequencing, has dependencies or risk, or will be delegated to specialists."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Implementation Plan

## When to use

Use this skill when:

- The work has more than two or three steps or touches more than one area.
- Tasks will be delegated and need clear scopes and done criteria.

Do not use it when:

- The change is a single small edit with an obvious verification.

## Objectives

- Produce the smallest plan that satisfies every acceptance criterion.
- Make each task executable without further design decisions.
- Order work so that the riskiest unknown is resolved first.

## Prerequisites

- Acceptance criteria or a clear definition of done.
- A project audit or equivalent knowledge of the code involved.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Build a coverage table: each acceptance criterion, the task or tasks that satisfy it, and how it will be verified.
2. List unknowns. Resolve each with a research task or record it as an assumption with what would invalidate it.
3. Slice the work into tasks. One task is one reviewable increment with one owner. Split any task that spans two subsystems.
4. For each task state: objective, files or directories in its write scope, definition of done as an observable outcome, verification command or check, and dependencies.
5. Order by dependency and risk. Put the step most likely to invalidate the approach first.
6. Mark which tasks may run in parallel. Tasks may run together only when their write scopes do not overlap and neither depends on the other.
7. Plan verification that is independent of the implementer for anything non-trivial.
8. Add a rollback note to every risky or hard-to-reverse task.
9. Check the plan: every criterion covered, no orphan tasks, no cycles, no task relying on something nobody creates.

## Quality standards

- Definitions of done describe outcomes, not activities.
- Write scopes name real paths.
- The plan preserves existing functionality unless the requirements say otherwise.
- The plan is proportional. No ceremony for small work.

## Verification

Before reporting the work as complete, confirm:

- Every acceptance criterion appears in the coverage table with a verification method.
- No two parallel tasks share a write scope.
- Each task has an owner, a scope, and a done check.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Coverage table.
- Ordered task list with scopes, done criteria, dependencies, and parallel groups.
- Risks, assumptions, and rollback notes.
