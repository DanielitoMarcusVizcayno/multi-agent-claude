---
name: regression-testing
description: "Verify that a change has not broken existing behavior. Use after a feature, fix, refactor, dependency upgrade, or migration, and before release, to rerun and extend checks around the affected areas."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Regression Testing

## When to use

Use this skill when:

- A change is complete and existing functionality must be confirmed intact.
- A release, upgrade, or migration is about to happen.

Do not use it when:

- Nothing has changed since the last verified run.

## Objectives

- Confirm existing behavior still works after the change.
- Focus effort on what the change could affect.
- Report results exactly as observed.

## Prerequisites

- The change set and what it was intended to do.
- The project's test and check commands, and a baseline if one exists.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Identify what changed: files, interfaces, configuration, dependencies, and data.
2. Identify what could be affected: callers, dependents, shared state, and user journeys that pass through the changed code.
3. Establish the baseline. Know which checks passed before the change so that existing failures are not blamed on it or hidden by it.
4. Run the full automated suite if it is practical. Otherwise run the affected areas plus the core journeys, and say what was not run.
5. Run the other checks the project has: lint, type checks, build, and any accessibility or performance checks in place.
6. Exercise the critical user journeys directly where automated coverage is thin.
7. For data or migration changes, verify existing data is intact and readable.
8. For cross-platform or cross-browser projects, state which targets were exercised.
9. Investigate every failure. Classify it as caused by the change, existing before it, or flaky, with evidence.
10. Add a regression test for each defect found so it stays fixed.
11. Never mark a check as passing unless it ran and passed in this session, and never disable a failing check to get a clean result.

## Quality standards

- Results are reported as observed, including failures and skipped checks.
- Scope follows the impact of the change.
- Existing failures are distinguished from new ones.
- The baseline and the final run are comparable.

## Verification

Before reporting the work as complete, confirm:

- Commands and their outputs are recorded.
- Each failure has a classification and evidence.
- Areas and platforms not tested are listed.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Regression report: what ran, results, and comparison with the baseline.
- Defects found with reproduction steps.
- Verdict: pass, pass with conditions, or fail.
