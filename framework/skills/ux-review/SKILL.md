---
name: ux-review
description: "Evaluate how well an interface or flow serves its users. Use when reviewing usability, navigation, task flow, cognitive load, feedback, error recovery, onboarding, or friction in an existing or proposed experience."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# UX Review

## When to use

Use this skill when:

- Users struggle, drop off, or need too many steps to finish a task.
- A flow or screen needs a usability check before it ships.

Do not use it when:

- The request is purely about visual styling. Use ui-design.

## Objectives

- Judge the experience against the user's actual tasks.
- Find the friction that costs users the most.
- Recommend changes ranked by impact and effort.

## Prerequisites

- The target users and their primary tasks.
- The interface, prototype, or description of the flow.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Name the users and the top tasks. Review those tasks, not the whole product.
2. Walk each task step by step as a first-time user. Record every step, decision, and wait.
3. Count the steps and look for any that can be removed, merged, or defaulted.
4. Check navigation: can users tell where they are, where they can go, and how to get back.
5. Check clarity: labels, terminology, and whether the next action is obvious.
6. Check feedback: does every meaningful action produce a visible, timely response.
7. Check states: loading, empty, error, success, and partial data are designed and helpful.
8. Check error prevention and recovery: confirmation for destructive actions, undo where feasible, error messages that say what happened and what to do.
9. Check consistency of patterns across the product.
10. Check cognitive load: information density, progressive disclosure for advanced options, sensible defaults.
11. Check efficiency for frequent users: keyboard access, shortcuts, remembered preferences.
12. Rate each issue by severity and estimate the effort to fix.

## Quality standards

- Findings describe the user's problem, not just the interface element.
- Each recommendation is specific enough to act on.
- Severity reflects impact on task completion.
- Recommendations respect the existing design system and working features.

## Verification

Before reporting the work as complete, confirm:

- Each top task was walked end to end.
- Each finding names the step and screen where it occurs.
- Where the review is based on a description rather than the running product, that limit is stated.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Task walkthroughs with step counts.
- Findings ranked by severity with recommendations and effort.
- Quick wins and larger improvements, listed separately.
