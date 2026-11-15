---
name: responsive-design
description: "Make an interface work across screen sizes and input types. Use for breakpoints, fluid layout, mobile, tablet, and desktop adaptation, touch targets, overflow, or cross-browser and cross-device layout problems."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Responsive Design

## When to use

Use this skill when:

- A layout breaks, overflows, or becomes unusable at some width or on some device.
- A new screen must work from phone to desktop.

Do not use it when:

- The interface has a single fixed target size by design.

## Objectives

- Keep content usable and readable at every supported width.
- Adapt the layout to the space and the input method.
- Avoid device-specific special cases.

## Prerequisites

- The supported devices, browsers, and minimum widths.
- The project's breakpoint tokens and layout approach.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Confirm the supported range: smallest width, largest width, browsers, and input types.
2. Start from the content. Decide what matters most at the narrowest width and build up.
3. Use fluid layouts and relative units. Let content determine breakpoints rather than specific devices.
4. Use the project's breakpoint tokens. Add a breakpoint only where the layout actually fails.
5. Decide how each region adapts: stack, collapse, scroll, hide behind disclosure, or reflow. Never hide essential content or actions.
6. Handle long text, large numbers, and translated strings without overflow or truncation that loses meaning.
7. Size touch targets to at least 24 by 24 CSS pixels with adequate spacing, larger for primary actions.
8. Do not depend on hover. Every hover behavior needs a touch and keyboard equivalent.
9. Make media responsive: appropriate image sizes, preserved aspect ratios, no layout shift.
10. Support zoom to 200 percent and text resizing without loss of content, and respect safe areas on mobile.
11. Test at the narrowest width, each breakpoint boundary, and a wide screen, in the supported browsers that are available.

## Quality standards

- No horizontal scrolling for primary content at any supported width.
- Same content and capabilities across sizes, arranged differently.
- Layout rules use tokens, not scattered pixel values.
- Works with touch, mouse, and keyboard.

## Verification

Before reporting the work as complete, confirm:

- The widths and browsers tested are listed with results.
- Zoom at 200 percent was checked.
- Untested devices or browsers are stated.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Responsive layout rules or implemented changes within the assigned scope.
- Test matrix of widths and browsers with results.
- Known limitations.
