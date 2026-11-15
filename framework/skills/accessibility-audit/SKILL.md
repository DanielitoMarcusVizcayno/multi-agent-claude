---
name: accessibility-audit
description: "Audit an interface against WCAG 2.2 Level AA. Use when checking keyboard access, screen reader support, color contrast, focus management, forms, semantics, motion, or before releasing user-facing work."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Accessibility Audit

## When to use

Use this skill when:

- User-facing work is about to ship or has changed significantly.
- An accessibility complaint or requirement needs investigating.

Do not use it when:

- The work has no user interface.

## Objectives

- Find barriers that stop people from using the interface.
- Map each issue to a WCAG success criterion and a fix.
- Be clear about what was tested and what was not.

## Prerequisites

- The interface code or a running build.
- The supported platforms and assistive technologies, if specified.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Define the scope: which screens, flows, and components.
2. Run the automated checks the project already has. Do not install new tools without approval. Treat automated results as a starting point; they catch only part of the issues.
3. Check semantics: headings in order, landmarks, lists, tables with headers, buttons and links used correctly.
4. Check keyboard access: every interactive element reachable and operable, logical order, no traps, visible focus that is not hidden by other content.
5. Check names and labels: every control has an accessible name, every image has suitable alternative text, every form field has a label and clear error messages tied to the field.
6. Check contrast: 4.5 to 1 for body text, 3 to 1 for large text and for interface components and focus indicators.
7. Check that color is never the only way information is conveyed.
8. Check dynamic behavior: dialogs manage focus, updates are announced, and timeouts can be extended.
9. Check target size (at least 24 by 24 CSS pixels), dragging alternatives, and consistent help where applicable.
10. Check motion and media: reduced-motion respected, no flashing, captions and transcripts where media exists.
11. Check zoom to 200 percent and reflow at narrow widths.
12. Record each issue with location, the success criterion, severity, and a concrete fix.

## Quality standards

- Each finding cites a WCAG 2.2 success criterion.
- Severity reflects the barrier to the user.
- Fixes prefer native semantics over added ARIA.
- The audit states its method: automated, code inspection, or manual testing with named tools.

## Verification

Before reporting the work as complete, confirm:

- The tools and methods actually used are listed.
- Contrast values were measured, not estimated.
- Anything not tested, such as specific screen readers, is stated as not tested.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Findings by severity with criterion, location, and fix.
- Summary of conformance gaps.
- Test coverage statement: what was and was not checked.
