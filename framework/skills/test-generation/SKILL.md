---
name: test-generation
description: "Write automated tests for new or existing code. Use for unit, integration, end-to-end, or regression tests, when coverage is missing, before refactoring, or to prove acceptance criteria are met."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Test Generation

## When to use

Use this skill when:

- New behavior needs tests, or existing behavior is unprotected.
- A refactor or bug fix needs a safety net.

Do not use it when:

- The project has no test infrastructure and the user has not agreed to add one. Raise it first.

## Objectives

- Prove the behavior that matters.
- Write tests that fail when the code is wrong.
- Keep tests fast, readable, and independent.

## Prerequisites

- The behavior or acceptance criteria to verify.
- The project's test framework, layout, and conventions.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Find the existing test setup and follow it: framework, file locations, naming, fixtures, and helpers. Do not add a test framework or library without approval.
2. List the behaviors to verify from the requirements or the code's contract. Test behavior through public interfaces, not implementation details.
3. Choose the level: unit for logic, integration for boundaries between components, end-to-end only for a few critical journeys.
4. For each behavior cover the normal case, boundaries, invalid input, and failure paths.
5. Write each test with one clear reason to fail and a name that states the expected behavior.
6. Make tests deterministic: control time, randomness, and external systems. Replace external services with fakes at the boundary.
7. Keep tests independent. No reliance on order or shared mutable state.
8. Prefer real collaborators inside the unit's own module, and substitute only what is slow, external, or nondeterministic.
9. Run the new tests and confirm they pass. Then confirm they can fail by breaking the behavior temporarily or reasoning from the assertion, and restore the code.
10. Run the full suite to confirm nothing else broke.
11. Never make a test pass by weakening an assertion, and never hide a real defect the tests reveal. Report it.

## Quality standards

- Tests assert outcomes, not internal calls, unless the call is the contract.
- A failure message tells the reader what went wrong.
- No flaky tests are added.
- Coverage targets the risky behavior rather than a percentage.

## Verification

Before reporting the work as complete, confirm:

- The test run output is recorded, including counts.
- At least one new test was shown to fail against broken behavior.
- Behaviors left untested are listed with the reason.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Test files within the assigned scope.
- Run results.
- Coverage notes: what is tested, what is not, and defects discovered.
