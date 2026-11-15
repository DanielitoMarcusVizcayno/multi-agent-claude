---
name: dashboard-design
description: "Design dashboards, admin panels, and data-dense workspaces. Use for metrics layout, charts, tables, filters, navigation, panels, information hierarchy, and workflow efficiency in professional or creative tools."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Dashboard Design

## When to use

Use this skill when:

- A screen must present many metrics, records, or tools at once.
- An existing dashboard is cluttered or slow to read.

Do not use it when:

- The screen is a simple content page or a single form.

## Objectives

- Let users see what matters and act on it quickly.
- Organize density without overwhelming.
- Use visualization only where it reveals something.

## Prerequisites

- The users, their decisions, and how often they use the workspace.
- The data available, its freshness, and its volume.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Identify the decisions the dashboard supports and the questions users arrive with.
2. Rank the information. Put the few measures that drive decisions at the top, supporting detail below, and rarely needed data behind disclosure.
3. Choose the form for each item: a number with context, a table, or a chart. Use a chart only when shape, trend, or comparison matters.
4. Pick chart types by task: line for trends, bar for comparison, table for exact values. Avoid decorative charts and effects.
5. Give every number context: unit, period, comparison, and what good or bad looks like.
6. Design the workspace structure: navigation, a collapsible sidebar where it helps, adjustable panels, and contextual toolbars near the content they affect.
7. Provide search, filtering, and sorting for collections. Keep filters visible and their effect obvious.
8. Design tables for work: sensible default sort, sticky headers, column alignment by data type, pagination or virtualization for volume.
9. Support frequent users with keyboard shortcuts and remembered layout, filters, and preferences.
10. Design loading, empty, error, and stale-data states for each region independently.
11. Make it accessible: do not rely on color alone, provide text alternatives for charts, and keep everything keyboard reachable.
12. Plan performance for realistic data volume.

## Quality standards

- The most important information is found within seconds.
- Every chart answers a stated question.
- Density is high where users need it and calm elsewhere.
- Advanced features are reachable without cluttering the primary view.

## Verification

Before reporting the work as complete, confirm:

- Each region maps to a user decision or task.
- Each chart lists the question it answers and has a non-color cue.
- States are specified for every data region.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Layout and information hierarchy specification.
- Component and chart choices with reasons.
- Interaction notes: filters, shortcuts, persistence, and states.
