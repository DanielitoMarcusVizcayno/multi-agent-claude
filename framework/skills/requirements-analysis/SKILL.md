---
name: requirements-analysis
description: "Turn a vague request into clear, testable requirements. Use when a feature, product idea, or change request lacks acceptance criteria, scope boundaries, user definitions, or priorities."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Requirements Analysis

## When to use

Use this skill when:

- The request describes an outcome but not how success will be judged.
- Different readings of the request would produce different builds.

Do not use it when:

- The task already has explicit, testable acceptance criteria.

## Objectives

- State the problem, the users, and the outcome in plain language.
- Produce numbered acceptance criteria that someone else can verify.
- Fix the scope: what is included, what is excluded, and what is assumed.

## Prerequisites

- The original request in the user's words.
- Any existing product context, constraints, or prior decisions.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Restate the request in one sentence and name who benefits and what changes for them.
2. Identify the primary user journeys affected. Keep to the journeys the request actually touches.
3. List functional requirements as observable behavior, one behavior per line.
4. List non-functional requirements only where they matter: performance, security, privacy, accessibility, offline behavior, platforms, compatibility.
5. Write acceptance criteria as numbered, testable statements (C-1, C-2, ...). Prefer given, when, then wording for behavior.
6. Record non-goals explicitly so scope cannot grow silently.
7. Record assumptions and the questions that would change the build. Ask the user only the questions that block progress; assume and document the rest.
8. Prioritize: must have, should have, could have. Identify the smallest slice that delivers value.

## Quality standards

- Every criterion is testable by someone who did not write it.
- No solution design is smuggled into the requirements unless the user imposed it.
- Edge cases, empty states, and failure behavior are covered for each journey.
- Constraints from the project instructions are carried through unchanged.

## Verification

Before reporting the work as complete, confirm:

- Each requirement maps to at least one acceptance criterion.
- No criterion uses untestable words such as fast, intuitive, or robust without a measure.
- Non-goals and assumptions are both present and non-empty, or stated as none.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Problem statement, users, and journeys.
- Numbered acceptance criteria with priorities.
- Non-goals, assumptions, and open questions.
