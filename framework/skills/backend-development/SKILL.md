---
name: backend-development
description: "Build or change server-side logic. Use for services, endpoints, business rules, background jobs, integrations, data access, authentication flows, and server configuration in any backend language or framework."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Backend Development

## When to use

Use this skill when:

- The task changes server-side behavior, data access, or integrations.
- An API contract needs an implementation.

Do not use it when:

- The task is only the contract or the schema. Use api-design or database-design first.

## Objectives

- Deliver correct, secure, observable server-side code that fits the existing architecture.
- Validate at the boundary and fail in defined ways.
- Keep configuration and secrets out of the code.

## Prerequisites

- The contract or requirement to implement.
- Knowledge of the project's layering, data access, and error handling conventions.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Read the nearest existing handler, service, and test, and follow their patterns.
2. Validate and normalize all external input at the boundary. Reject what is invalid with the project's error model.
3. Keep business rules out of transport and storage code so they can be tested alone.
4. Enforce authorization for every operation, on the server, close to the data.
5. Use parameterized queries or the project's data layer. Never build queries by concatenating input.
6. Handle errors deliberately: no swallowed exceptions, no leaking internals to callers, meaningful logs without secrets or personal data.
7. Read configuration from the project's configuration mechanism. No hardcoded credentials, hosts, or environment-specific values.
8. Make operations safe to retry where clients may retry, and use transactions where several writes must succeed together.
9. Do not add network calls, external services, or dependencies without approval. Respect offline and air-gapped constraints.
10. Add tests for success, validation failure, authorization failure, and one edge case, then run the project's checks.

## Quality standards

- Follows the existing architecture. No new layer without a reason.
- Every input validated, every failure defined.
- No secrets in code, logs, or error messages.
- Existing behavior preserved unless the task changes it.

## Verification

Before reporting the work as complete, confirm:

- Tests and static checks were run and their results recorded.
- Authorization was tested for a caller who should be refused.
- The implementation matches the contract, including error responses.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Implemented code within the assigned scope.
- Tests for success and failure paths.
- Notes on configuration needed, checks run, and anything not verified.
