---
name: design-system
description: "Create, extend, or audit a design system. Use for design tokens, color and type scales, spacing, component libraries, theming, variants, naming conventions, or removing duplicated and inconsistent styling."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Design System

## When to use

Use this skill when:

- A product needs shared tokens and components, or the existing ones have drifted.
- Hardcoded visual values or duplicate components are spreading.

Do not use it when:

- A single screen needs styling and the system already covers it. Use ui-design.

## Objectives

- Provide one source of truth for visual decisions.
- Make components reusable, consistent, and accessible.
- Make the system easy to extend without breaking what exists.

## Prerequisites

- The product's platforms and styling technology.
- The existing styles and components, if any.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Audit what exists: collect the colors, type sizes, spacing values, radii, shadows, and components actually in use. Count duplicates and near-duplicates.
2. Define tokens in layers: raw values, then semantic tokens that name a purpose (surface, text, border, accent, danger), then component tokens only where needed.
3. Define the scales: type, spacing (8-point unless the project differs), radius, elevation, breakpoints, motion durations.
4. Define semantic color for both light and dark themes with AA contrast pairs.
5. Define each component's contract: purpose, variants, sizes, states, accessibility behavior, and what it must not be used for.
6. Cover the core set as the product needs it: buttons, inputs, forms and validation, navigation, cards and panels, tables and data grids, dialogs, notifications, loading and progress, charts.
7. Set naming conventions and keep them consistent across design and code.
8. Store tokens centrally in the project's format so components consume them. Remove hardcoded values as components adopt tokens.
9. Migrate incrementally. Map old values to tokens and replace usage in small, verified steps. Do not restyle the whole product at once.
10. Document usage with examples and rules for adding new tokens or components.

## Quality standards

- No duplicate components for the same purpose.
- Components reference tokens, never raw values.
- Every component is keyboard operable with correct semantics.
- Additions follow the documented process.

## Verification

Before reporting the work as complete, confirm:

- A search for raw color and spacing values in migrated components returns none.
- Contrast pairs were checked for both themes.
- Each documented component lists variants, states, and accessibility notes.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Token definitions and scales.
- Component contracts or implementations within the assigned scope.
- Migration notes and contribution rules.
