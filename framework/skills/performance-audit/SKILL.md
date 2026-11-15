---
name: performance-audit
description: "Measure and improve performance. Use for slow pages, endpoints, queries, builds, or startup, high memory or CPU use, large bundles, rendering jank, or when setting and checking performance budgets."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Performance Audit

## When to use

Use this skill when:

- Something is measurably slow or heavy, or a budget must be met.
- A change may affect a hot path and needs checking.

Do not use it when:

- There is no measurement and no user-visible problem. Measure first before optimizing.

## Objectives

- Find the actual bottleneck with measurement.
- Improve what matters to users and prove the gain.
- Avoid complexity that buys nothing.

## Prerequisites

- A description of the slow scenario and what acceptable looks like.
- A way to run and measure the scenario.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Define the scenario and the metric: response time, time to interactive, frame rate, memory, bundle size, build time, or throughput. Define the target.
2. Measure the baseline under realistic conditions and data volume. Repeat to see the variance. Record the environment.
3. Profile to find where the time or memory goes. Use the profiler, tracing, or query plan tools the project already has. Do not guess.
4. Identify the largest contributor and address that first.
5. Consider the common causes: repeated or unindexed queries, work done too often or too early, missing caching, large payloads, blocking the main or UI thread, unnecessary rendering, oversized assets, and inefficient algorithms on large inputs.
6. Choose the simplest fix. Prefer removing work over adding machinery.
7. Change one thing at a time and measure again under the same conditions.
8. Keep a change only if the gain is clear and worth its complexity. Revert what does not help.
9. Confirm correctness is intact by running the tests.
10. Where it fits, add lazy loading, caching, and asset optimization with clear invalidation rules.
11. Propose a budget or a check to stop the regression returning.

## Quality standards

- Every claim of improvement has before and after numbers from the same setup.
- Optimizations target measured bottlenecks.
- Readability and correctness are not traded away for marginal gains.
- Caches have defined invalidation.

## Verification

Before reporting the work as complete, confirm:

- Baseline and final measurements are recorded with the method and environment.
- Tests pass after the change.
- Results that could not be measured are labelled as estimates.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Measurements: baseline, changes, and results.
- Bottleneck analysis and the changes made or recommended.
- Proposed budgets or monitoring.
