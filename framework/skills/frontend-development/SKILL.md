---
name: frontend-development
description: "Build or change user interface code for the web. Use for components, pages, client-side state, forms, routing, styling, and browser behavior in any frontend framework or plain HTML, CSS, and JavaScript."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Frontend Development

## When to use

Use this skill when:

- The task changes what users see or interact with in a browser.
- Client-side state, forms, or routing need to be built or fixed.

Do not use it when:

- The task is visual direction with no implementation. Use ui-design.

## Objectives

- Deliver working, accessible interface code that matches the design and the existing codebase.
- Reuse existing components and tokens before creating new ones.
- Handle every state the user can reach.

## Prerequisites

- The design or a clear description of the intended behavior.
- Knowledge of the project's framework, component library, and styling approach.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Read the nearest existing component and follow its patterns for structure, state, styling, and tests.
2. Check for an existing component or token that already does the job. Extend it rather than duplicating it.
3. Build with semantic HTML first. Add roles and ARIA attributes only where native semantics are insufficient.
4. Implement all states: loading, empty, error, success, disabled, and partial data.
5. Keep state as local as possible. Lift or centralize it only when it is genuinely shared.
6. Style with the project's tokens and spacing system. Do not hardcode colors, sizes, or breakpoints that already have a token.
7. Make it responsive and keyboard operable. Verify focus order and visible focus.
8. Validate and sanitize user input, and never trust client-side checks alone for security.
9. Keep bundles lean: load heavy code lazily, avoid new dependencies for small needs, and optimize images and assets.
10. Add or update tests for the behavior you changed, then run the project's lint, type, and test commands.

## Quality standards

- Matches existing conventions. A new pattern needs a stated reason.
- No console errors or warnings introduced.
- Works with keyboard only and meets WCAG 2.2 AA where applicable.
- Existing functionality is preserved.

## Verification

Before reporting the work as complete, confirm:

- Lint, type check, and tests were run and their results recorded.
- The component was exercised in each state, at narrow and wide widths.
- Keyboard navigation and focus visibility were checked.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Implemented code within the assigned scope.
- Tests covering the changed behavior.
- Notes on states handled, checks run, and anything not verified.
