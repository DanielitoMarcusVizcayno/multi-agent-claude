---
name: technical-documentation
description: "Write or update technical documentation. Use for READMEs, setup and usage guides, API references, architecture notes, decision records, changelogs, runbooks, code comments, or documenting a completed change."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Technical Documentation

## When to use

Use this skill when:

- Something was built or changed and readers need to understand or use it.
- Existing documentation is missing, wrong, or out of date.

Do not use it when:

- The content is marketing copy or interface microcopy.

## Objectives

- Give the reader what they need to succeed, and no more.
- Keep documentation accurate against the code.
- Make it easy to maintain.

## Prerequisites

- The audience and what they are trying to do.
- Access to the code, commands, and behavior being documented.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Identify the reader and their goal: install, use, integrate, operate, or contribute.
2. Find the existing documentation and its conventions. Update in place rather than creating a competing document.
3. Verify before writing. Read the code, run the commands, and confirm the behavior. Never document an option, command, or API you have not confirmed exists.
4. Choose the form: a task guide for doing, a reference for looking up, an explanation for understanding. Do not mix them.
5. Lead with what the reader needs first. Put prerequisites before steps and the common case before exceptions.
6. Write steps as numbered actions with the exact command and the expected result.
7. Provide instructions per platform where they differ (Windows, macOS, Linux) and say which were tested.
8. Use plain, direct language and consistent terms. Define a term once and keep using it.
9. Include examples that work as written.
10. Document limits, known issues, and assumptions honestly.
11. For changes, update the changelog and any decision record with what changed and why.
12. Check links, paths, and code blocks, and remove anything now untrue.

## Quality standards

- Every command and example was verified or is marked unverified.
- A newcomer can complete the main task from the document alone.
- No duplication of content that will drift apart.
- No secrets, internal hosts, or personal data in examples.

## Verification

Before reporting the work as complete, confirm:

- Commands shown were run, or are labelled as not run with the reason.
- Paths and names match the repository.
- The document was read once from the target reader's position.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- New or updated documentation within the assigned scope.
- List of what was verified and what was not.
- Notes on documentation gaps left for later.
