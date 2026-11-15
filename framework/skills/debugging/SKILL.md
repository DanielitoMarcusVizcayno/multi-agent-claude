---
name: debugging
description: "Find and fix the root cause of a defect. Use when something fails, crashes, returns wrong results, behaves intermittently, regresses, or when an error message or failing test needs diagnosis."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Debugging

## When to use

Use this skill when:

- Behavior differs from what is expected and the cause is not yet known.
- A test fails or an error appears and the first obvious fix did not work.

Do not use it when:

- The cause is already known and the fix is a trivial edit.

## Objectives

- Identify the root cause with evidence.
- Fix the cause, not the symptom.
- Prevent the same defect from returning.

## Prerequisites

- A description of expected and actual behavior.
- A way to run the failing case, or the logs and inputs from when it failed.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Reproduce the problem. Capture the exact input, command, environment, and output. If you cannot reproduce it, say so and gather more evidence before changing anything.
2. Reduce it to the smallest case that still fails.
3. Read the actual error, stack trace, and logs completely before forming a theory.
4. Check what changed recently: commits, dependencies, configuration, data, environment.
5. Form one hypothesis at a time and test it with an observation that could prove it wrong. Do not change code to test a guess when a log or a probe would answer it.
6. Narrow the location by halving: bisect commits, disable parts, or trace values through the flow.
7. When the cause is found, explain why it produces the observed behavior. If the explanation has gaps, keep looking.
8. Apply the smallest fix that addresses the cause. Never weaken or delete a check to make a failure disappear.
9. Add a test that fails without the fix and passes with it.
10. Rerun the original reproduction and the wider checks. Look for the same mistake elsewhere.
11. If the same symptom survives two attempted fixes, stop, revert to a known state, and report the diagnosis so far.
12. Remove every temporary log, probe, and debug change.

## Quality standards

- The root cause is stated and supported by evidence.
- The fix is minimal and does not hide the problem.
- A regression test exists.
- No debugging residue is left behind.

## Verification

Before reporting the work as complete, confirm:

- The original reproduction now passes, with the output recorded.
- The new test fails when the fix is removed.
- The wider test suite was run and its result recorded.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Root cause explanation with evidence.
- The fix and a regression test.
- Verification results and any related risks found.
