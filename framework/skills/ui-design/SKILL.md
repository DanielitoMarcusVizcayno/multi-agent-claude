---
name: ui-design
description: "Design the visual interface for a screen, component, or flow. Use when defining layout, visual hierarchy, typography, color, spacing, component styling, states, or light and dark themes."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# UI Design

## When to use

Use this skill when:

- A screen or component needs a visual design before or during implementation.
- An interface looks inconsistent, crowded, or generic and needs direction.

Do not use it when:

- The problem is the workflow or task structure. Use ux-review first.

## Objectives

- Produce an interface that is clear, consistent, and purposeful.
- Express hierarchy through layout, type, and spacing before decoration.
- Specify the design precisely enough to build.

## Prerequisites

- The user goal and the content the screen must carry.
- The existing design system or visual language, if any.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. State the screen's purpose and the single most important action or piece of information.
2. Inventory the content and actions. Remove what does not serve the purpose.
3. Establish hierarchy: what is seen first, second, third. Use size, weight, position, and whitespace.
4. Lay out on a consistent grid with an 8-point spacing system unless the project uses another.
5. Use the existing tokens for color, type, radius, and elevation. Propose new tokens only when a real gap exists.
6. Limit the type scale and color palette. Use color with meaning, and never as the only signal.
7. Design every state: default, hover, focus, active, disabled, loading, empty, error, success.
8. Check contrast and target sizes against WCAG 2.2 AA.
9. Specify behavior at narrow, medium, and wide widths.
10. Use motion sparingly and only to explain change. Respect reduced-motion preferences.
11. Provide light and dark variants when the product supports themes.
12. Avoid decoration without purpose: heavy gradients, oversized headings, cards around everything, ornamental animation.
13. Write the specification: layout, tokens used, states, and responsive rules.

## Quality standards

- Every element serves a purpose.
- Consistent spacing, alignment, type, radius, and iconography throughout.
- The design is recognizably part of the product, not a generic template.
- Accessible by construction.

## Verification

Before reporting the work as complete, confirm:

- Text and interactive contrast ratios were checked against AA.
- All listed states are specified.
- Every value maps to a token or is flagged as a proposed new token.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Design specification or implemented styles within the assigned scope.
- State and responsive behavior notes.
- List of tokens used and any proposed additions.
