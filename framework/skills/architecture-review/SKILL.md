---
name: architecture-review
description: "Review an existing or proposed architecture for soundness. Use when evaluating a design document, a large structural change, growing complexity, coupling, scalability, or maintainability concerns."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Architecture Review

## When to use

Use this skill when:

- A design or structural change needs an independent check before or after it is built.
- The codebase shows signs of strain: tangled dependencies, duplicated logic, unclear ownership.

Do not use it when:

- The question is about line-level code quality. Use code-review instead.

## Objectives

- Judge whether the architecture meets its requirements and constraints.
- Find structural risks early, when they are cheap to fix.
- Recommend the smallest changes that remove the largest risks.

## Prerequisites

- The design document or the code under review.
- The requirements and constraints the architecture must satisfy.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Establish what the architecture is supposed to achieve. Review against that, not against an ideal.
2. Map the actual structure from the code or document: modules, dependencies, data flow.
3. Check separation of concerns and coupling. Look for cyclic dependencies, layers bypassed, and shared mutable state.
4. Check each boundary: is the contract explicit, are errors handled, is input validated at the edge.
5. Check data ownership, consistency, and migration paths.
6. Check cross-cutting concerns: security, configuration, logging, performance, testability.
7. Check for unnecessary complexity: abstractions with one user, speculative generality, duplicated mechanisms.
8. Check that constraints are honored, including offline or air-gapped operation where the project requires it.
9. Rate each finding by severity and give a concrete, minimal remedy.
10. State what is working well so it is preserved.

## Quality standards

- Findings are specific: location, problem, consequence, remedy.
- Severity reflects real impact, not stylistic preference.
- Recommendations favor targeted changes over rewrites.
- The review does not modify anything.

## Verification

Before reporting the work as complete, confirm:

- Each finding references a file, module, or section.
- Each high-severity finding states the failure it would cause.
- The verdict follows from the findings.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Findings ordered by severity with remedies.
- Strengths to preserve.
- Verdict: sound, sound with conditions, or needs rework.
