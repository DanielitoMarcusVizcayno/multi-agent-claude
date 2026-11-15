# Delegation contract

How the main session and the specialist agents exchange work. The orchestration rule
(`rules/development-framework.md`) is the authority; this page gives worked examples.

## Brief (main session to agent)

```
OBJECTIVE: Add server-side validation to the signup endpoint.
CONTEXT: src/api/signup.ts, src/api/errors.ts, tests/api/signup.test.ts
WRITE SCOPE: src/api/signup.ts, tests/api/signup.test.ts. Nothing else.
CONSTRAINTS: No new dependencies. Use the existing error model in src/api/errors.ts.
DONE WHEN: Invalid email and short password return 400 with field errors. Existing tests still
  pass. New tests cover both failures. `npm test` passes.
RETURN: the standard STATUS block.
```

Rules:

- One task per agent, with one outcome.
- Pass paths, not pasted content.
- Name the write scope and end it with "nothing else". Use "read-only" for advisory and review work.
- State approvals explicitly. Without one, agents treat new dependencies, network use, and external
  services as not approved.
- Never hand a reviewer the author's conclusions. Give the requirement and the diff.

## Return (agent to main session)

```
STATUS: done
SUMMARY: Signup now rejects invalid email and short passwords with field-level 400 errors.
CHANGED: src/api/signup.ts, tests/api/signup.test.ts
EVIDENCE: npm test -> 42 passed, 0 failed. Manual POST with bad email -> 400, body lists "email".
NOT VERIFIED: Rate limiting behavior, outside this task.
FOLLOW-UPS: The login endpoint has the same missing validation. Suggest backend-engineer.
```

`STATUS` is `done`, `partial`, or `blocked`. A `blocked` return must contain a precise question.

## Reviewing a return

Before accepting a result, the main session checks:

1. The files listed under CHANGED are inside the write scope.
2. The evidence is specific: a command or method with an observed result.
3. Every item in DONE WHEN is covered by evidence or listed under NOT VERIFIED.
4. Follow-ups are recorded, not silently implemented.

If a check fails, return the task with the exact defect. After two failed cycles, involve the user.

## Review pairings

| Work produced by | Verified by |
|---|---|
| Any engineer (code) | `code-reviewer` |
| Any engineer (behavior against criteria) | `qa-engineer` |
| Changes to auth, secrets, personal data, payments, uploads | `security-engineer` |
| User-facing interface work | `accessibility-specialist` |
| `software-architect` design at T3 | A second `software-architect` run using `architecture-review`, or the user |
| `technical-writer` documentation | The engineer who owns the code, or the main session against the repository |

## Parallel work

Safe to run together:

- Several read-only agents (research, review, audit) on the same code.
- Builders whose write scopes are disjoint, for example `frontend-engineer` on `web/` and
  `backend-engineer` on `server/` against an already agreed API contract.

Run in sequence:

- Any two tasks that may edit the same file.
- A builder and the reviewer of that builder's work.
- A design and the implementation that depends on it.
