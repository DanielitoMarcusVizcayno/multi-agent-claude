---
name: api-design
description: "Design or revise an API contract. Use when defining endpoints, RPC or library interfaces, request and response shapes, error models, versioning, pagination, or authentication for a service or module."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# API Design

## When to use

Use this skill when:

- A new interface between systems, modules, or clients is needed.
- An existing interface is changing in a way consumers will notice.

Do not use it when:

- The work is internal refactoring that does not change any contract.

## Objectives

- Produce a contract that is consistent, predictable, and hard to misuse.
- Define errors, limits, and versioning before implementation.
- Protect existing consumers from breaking changes.

## Prerequisites

- The use cases the API must serve and who consumes it.
- Existing API conventions in the project.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. List the consumers and their use cases. Design for those, not for hypothetical ones.
2. Follow the style already in the project (REST, GraphQL, RPC, library interface). Introduce a new style only with a recorded reason.
3. Model resources or operations with consistent naming, casing, and structure.
4. Define each operation: inputs with types and validation rules, outputs, status or result codes, and side effects.
5. Define one error model used everywhere: a machine-readable code, a human-readable message, and field-level details where useful. Never leak internals or secrets in errors.
6. Define authentication, authorization per operation, and rate or size limits.
7. Define pagination, filtering, sorting, and idempotency where they apply.
8. Decide the versioning and deprecation policy. Classify each change as compatible or breaking.
9. Write examples for the common case and at least one failure case per operation.
10. Record the contract in the project's format (OpenAPI, schema files, typed interfaces, or documentation).

## Quality standards

- Similar things look similar across the whole API.
- Every input is validated and every failure has a defined response.
- Breaking changes are identified and have a migration path.
- The contract can be implemented and tested without guessing.

## Verification

Before reporting the work as complete, confirm:

- Each use case is served by a defined operation.
- Every operation lists its auth requirement and error responses.
- Examples are consistent with the stated schemas.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- API contract in the project's format.
- Error model, auth rules, and limits.
- Compatibility notes and migration guidance for any breaking change.
