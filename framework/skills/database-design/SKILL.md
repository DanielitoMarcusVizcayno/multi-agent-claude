---
name: database-design
description: "Design or change a data model and its storage. Use for schemas, tables, collections, indexes, constraints, migrations, query patterns, or choosing between storage engines including embedded and local databases."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Database Design

## When to use

Use this skill when:

- New data must be stored or existing structures must change.
- Queries are slow or data integrity problems have appeared.

Do not use it when:

- The change only touches how already-stored data is displayed.

## Objectives

- Model the data correctly for how it is actually read and written.
- Protect integrity with constraints rather than hope.
- Change schemas safely, with a path forward and back.

## Prerequisites

- The entities, relationships, and access patterns required.
- The storage engine in use, or the constraints for choosing one.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. List entities, attributes, relationships, and cardinalities from the requirements.
2. List the main read and write patterns with rough volumes. Design for these.
3. Choose or confirm the storage engine by fit: relational, document, key-value, embedded, or file-based. Prefer the engine the project already uses. Respect local-first or offline constraints.
4. Define the schema: types, keys, nullability, defaults, uniqueness, foreign keys or equivalent, and check constraints.
5. Normalize to remove update anomalies, then denormalize only where a measured read pattern needs it and record why.
6. Define indexes from the query patterns. Each index names the query it serves.
7. Plan each schema change as a migration that is reversible or has a stated recovery path. Separate schema changes from data backfills. Avoid long locks on large tables.
8. Define how sensitive data is protected: least-privilege access, encryption where required, retention and deletion.
9. Define backup, restore, and how existing user data is preserved through the change.
10. Never run a destructive migration without explicit user approval.

## Quality standards

- Integrity rules live in the database where the engine supports them.
- Every index and every denormalization has a stated reason.
- Migrations are tested forward and back on representative data.
- Existing data is preserved unless the user explicitly approves otherwise.

## Verification

Before reporting the work as complete, confirm:

- Each access pattern is served by the schema and an index where needed.
- Migration scripts run cleanly on a copy or test database, with the result recorded.
- Rollback or recovery steps are written down.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Schema definition and relationship description.
- Migration scripts with rollback or recovery notes.
- Index list with the queries served, and data protection notes.
