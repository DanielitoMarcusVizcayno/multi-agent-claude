---
name: technical-research
description: "Research a technical question and return verified, sourced findings. Use when choosing a library, API, pattern, or platform, when checking compatibility or current behavior, or when a decision depends on facts not in the codebase."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Technical Research

## When to use

Use this skill when:

- A decision depends on how a tool, library, or platform actually behaves.
- Version compatibility, licensing, or support status is uncertain.

Do not use it when:

- The answer is already established in the project's own code or documentation.

## Objectives

- Answer the specific question with evidence, not general background.
- Distinguish verified facts, inferences, and unknowns.
- Give a recommendation with its trade-offs.

## Prerequisites

- A precise question and the decision it feeds.
- The project constraints, especially whether network access is permitted.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Write the question and the decision it supports in one or two lines. Define what a sufficient answer looks like.
2. Check the project first: existing dependencies, versions in lockfiles, prior decisions, and local documentation.
3. If the project is air-gapped or network use is not approved, stop at local sources and say what remains unverified. Never fetch from the network on such a project.
4. Otherwise consult primary sources first: official documentation, release notes, source repositories, standards. Treat blogs and forums as leads, not evidence.
5. Record for each finding: the claim, the source, the version or date it applies to, and your confidence.
6. Compare options against the project's real constraints: platform, license, maintenance status, size, security history, offline capability.
7. Never invent an API, method, package, flag, or configuration key. If you cannot confirm it exists, say so.
8. Conclude with a recommendation, the main trade-off, and what would change the recommendation.

## Quality standards

- Every factual claim has a source or is labelled as an assumption.
- Version numbers are stated wherever behavior depends on them.
- Conflicting sources are reported, not averaged.
- The answer is short enough to act on.

## Verification

Before reporting the work as complete, confirm:

- Each cited source was actually read in this session.
- Any named API or option was confirmed in a primary source or the installed package.
- Unknowns are listed explicitly.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Research brief: question, findings with sources and confidence, options compared.
- Recommendation with trade-offs.
- Unverified items and suggested follow-up.
