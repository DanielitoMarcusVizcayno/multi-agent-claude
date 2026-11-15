---
name: code-refactoring
description: "Improve code structure without changing behavior. Use when code is duplicated, hard to read, hard to test, overly complex, or blocks a planned change, and tests or checks exist to protect behavior."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Code Refactoring

## When to use

Use this skill when:

- Structure is getting in the way of a change or of understanding.
- The same logic exists in several places.

Do not use it when:

- The code works, is clear enough, and nothing planned needs it changed.

## Objectives

- Make the code easier to understand and change.
- Keep observable behavior identical.
- Proceed in small steps that can each be verified and reverted.

## Prerequisites

- A clear reason for the refactor tied to a goal.
- Tests or another reliable check of current behavior.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. State the goal of the refactor in one sentence and what will be better afterward.
2. Confirm behavior is protected. If tests are missing, add characterization tests first that capture current behavior.
3. Run the checks and record the baseline before touching anything.
4. Plan a sequence of small, behavior-preserving steps: rename, extract, inline, move, replace duplication with one implementation.
5. Make one step at a time and rerun the checks after each. Never stack several unverified steps.
6. Keep public interfaces stable. If one must change, update every caller in the same step.
7. Do not mix refactoring with feature changes or bug fixes. Report bugs you find; do not silently fix them.
8. Stay inside the assigned scope. Do not rewrite working code that the goal does not require.
9. Stop when the goal is met.

## Quality standards

- Behavior is unchanged, demonstrated by the same checks passing before and after.
- Each step is small enough to review.
- The result follows the project's existing conventions.
- No new dependency is introduced to save a few lines.

## Verification

Before reporting the work as complete, confirm:

- Baseline and final check results are both recorded and match.
- Every caller of a changed interface was found and updated.
- The diff contains no functional change.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Refactored code within the assigned scope.
- Before and after check results.
- List of issues noticed but deliberately not changed.
