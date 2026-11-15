---
name: project-audit
description: "Audit an existing codebase before changing it. Use when starting on an unfamiliar project, before a redesign or migration, or when asked to assess architecture, quality, risks, or technical debt."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Project Audit

## When to use

Use this skill when:

- You are about to change a project you have not inspected in this session.
- The user asks what state a project is in, what is risky, or where to start.

Do not use it when:

- The task is a single, well-located edit in a file you have already read.

## Objectives

- Build an accurate map of the project: stack, structure, entry points, data flow, and constraints.
- Separate verified facts from assumptions so later work rests on evidence.
- Surface the risks and inconsistencies that should shape the plan.

## Prerequisites

- Read access to the repository.
- The user's goal, so the audit stays proportional to it.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Read the project instructions first (CLAUDE.md, README, contributing notes) and record every stated constraint, including cloud, local-first, or air-gapped requirements.
2. Identify the stack from manifests and lockfiles, not from guesses. Record language versions, frameworks, build tools, and package managers.
3. Map the structure: entry points, modules, layers, shared utilities, configuration, and generated or vendored code that must not be edited.
4. Trace one representative request or user action end to end to confirm how the pieces connect.
5. Find how the project is built, run, tested, and linted. Run the read-only checks that exist and record their real results.
6. Note conventions in use: naming, error handling, state management, styling, test layout.
7. List risks by severity: missing tests, outdated or duplicated dependencies, hardcoded values, secrets in the tree, dead code, inconsistent patterns.
8. State what you could not verify and why.

## Quality standards

- Every claim cites a file path, command output, or is marked as an assumption.
- Depth matches the goal. A small change does not need a full-system audit.
- Existing conventions are described, not judged against personal preference.
- No files are modified during an audit.

## Verification

Before reporting the work as complete, confirm:

- Each stack claim is backed by a manifest or lockfile entry.
- Commands reported as passing or failing were actually run in this session.
- The traced flow names real files and functions that exist.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Audit summary: stack, structure map, conventions, build and test commands with results.
- Risk list ordered by severity with evidence.
- Open questions and unverified assumptions.
