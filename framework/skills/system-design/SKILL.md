---
name: system-design
description: "Design the architecture for a new system or major feature. Use when defining components, boundaries, data flow, technology choices, deployment shape, or trade-offs before implementation starts."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# System Design

## When to use

Use this skill when:

- A new application, service, or substantial feature needs a structure before code is written.
- Several viable architectures exist and the choice has lasting cost.

Do not use it when:

- The change fits inside the existing architecture without new components or boundaries.

## Objectives

- Produce a design that meets the requirements with the least complexity.
- Make boundaries, responsibilities, and data flow explicit.
- Record the decisions and the alternatives rejected.

## Prerequisites

- Requirements with acceptance criteria and non-functional needs.
- Known constraints: platforms, hosting, offline or air-gapped operation, team size, existing systems.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Summarize the drivers: the few requirements and constraints that most shape the design.
2. Decide the deployment shape from the constraints, not from habit. Do not assume cloud services, and do not assume air-gapped operation. Follow what the project states.
3. Define components, each with a single clear responsibility, its inputs and outputs, and what it owns.
4. Define the boundaries and contracts between components: interfaces, data formats, error behavior.
5. Describe data: where it lives, who owns it, how it flows, how it is validated, protected, backed up, and migrated.
6. Address cross-cutting concerns: authentication and authorization, configuration, logging, error handling, observability, performance, accessibility where relevant.
7. Choose technology by fit. Prefer what the project already uses. Justify each new dependency.
8. Consider at least two alternatives for the main decision and state why they were not chosen.
9. Identify the riskiest assumption and how to test it cheaply.
10. Write the decisions as short architecture decision records: context, decision, consequences.

## Quality standards

- Each component can be explained in one sentence.
- No component exists without a requirement that needs it.
- The design is modular: parts can be changed or replaced without rewriting the rest.
- Security and privacy are designed in, not appended.

## Verification

Before reporting the work as complete, confirm:

- Every acceptance criterion is traceable to a component.
- Every external dependency or service is listed with its justification.
- Failure modes for each boundary are stated.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Architecture overview with components, boundaries, and data flow.
- Decision records with alternatives.
- Risks, open questions, and a recommended first increment.
