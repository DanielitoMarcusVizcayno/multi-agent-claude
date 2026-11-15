---
name: code-review
description: "Review a code change for correctness, clarity, and maintainability. Use after implementation and before merging, when checking a diff, pull request, or recently written code for bugs, regressions, and quality."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Code Review

## When to use

Use this skill when:

- Code has been written or changed and needs an independent check.
- A pull request or diff needs feedback before merging.

Do not use it when:

- The concern is system structure. Use architecture-review. For deep security work use security-audit.

## Objectives

- Catch defects and regressions before they ship.
- Confirm the change does what it was meant to do and nothing else.
- Give feedback that is specific and actionable.

## Prerequisites

- The diff or the files changed.
- The requirement or task the change was meant to satisfy.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Read the requirement first. Know what the change should do before reading the code.
2. Read the whole diff, then the surrounding code needed to understand it.
3. Check correctness: logic, boundary conditions, null and empty cases, error paths, concurrency, and resource handling.
4. Check scope: the change does what was asked, with no unrelated edits and no missing pieces.
5. Check regressions: callers of changed code, changed defaults, removed behavior.
6. Check tests: they exist for the new behavior, they would fail if the code were wrong, and none were weakened or skipped.
7. Check clarity: names, structure, comments that explain why, no dead code or debug leftovers.
8. Check consistency with the project's conventions and reuse of existing utilities.
9. Check obvious security and data handling issues: input validation, secrets, logging. Flag anything deeper for the security-engineer.
10. Check performance only where the change is on a hot path or scales with data.
11. Run the project's checks if they have not been run on this change, and record the results.
12. Classify each comment: must fix, should fix, or suggestion. Explain the reason and propose a fix.

## Quality standards

- Comments are about the code, specific, and justified.
- Blocking issues are separated from preferences.
- The review reads the code itself and does not rely on the author's summary.
- The reviewer does not modify the code under review.

## Verification

Before reporting the work as complete, confirm:

- Every must-fix item cites a file and line and states the failure it causes.
- Checks run during review are listed with results.
- The verdict matches the findings.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Review comments grouped by severity.
- Verdict: approve, approve with changes, or request changes.
- Follow-up items outside the scope of this change.
