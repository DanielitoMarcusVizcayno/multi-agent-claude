---
name: security-audit
description: "Audit code, configuration, or a design for security weaknesses. Use for authentication, authorization, input handling, secrets, data protection, dependencies, threat modeling, or before releasing security-sensitive changes."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Security Audit

## When to use

Use this skill when:

- A change touches authentication, authorization, secrets, personal data, payments, file handling, or external input.
- A system or design needs a security assessment before release.

Do not use it when:

- The task is a general quality review with no security-relevant surface. Use code-review.

## Objectives

- Identify weaknesses an attacker could use, with their impact.
- Recommend specific, proportionate fixes.
- Never expose or exploit what is found.

## Prerequisites

- The code, configuration, or design in scope.
- What the system protects and who might attack it.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Define the scope, the assets worth protecting, and the trust boundaries where untrusted input enters.
2. Sketch the threats for each boundary: spoofing, tampering, information disclosure, denial of service, and privilege escalation.
3. Review authentication: credential handling, session or token lifetime, storage, and recovery flows.
4. Review authorization: every operation checked on the server, object-level access enforced, least privilege by default.
5. Review input handling: validation, output encoding, injection through queries, commands, templates, paths, and deserialization.
6. Review secrets: none in code, history, logs, or client bundles. Report the location of any secret found without printing its value.
7. Review data protection: encryption in transit and at rest where required, minimal collection, safe logging, retention.
8. Review dependencies and configuration: known advisories, unsafe defaults, debug settings, permissive cross-origin rules, missing security headers.
9. Review error handling and logging: no sensitive detail leaked, security events recorded.
10. For AI features, review prompt injection, tool permissions, and handling of model output.
11. Check that the project's network and offline constraints are honored.
12. Rate each finding by severity from likelihood and impact, and give a concrete fix.
13. Do not run attacks against live systems, and do not use destructive or intrusive tests without explicit approval.

## Quality standards

- Findings state location, weakness, impact, and remedy.
- Severity is justified.
- No secret values appear in the report.
- The audit changes nothing; fixes are proposed for the implementer.

## Verification

Before reporting the work as complete, confirm:

- Each finding references a specific file, line, or configuration.
- Each trust boundary in scope was examined and is listed.
- Areas not reviewed are stated.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Findings by severity with remedies.
- Threat summary and boundaries reviewed.
- Release verdict: acceptable, acceptable with conditions, or blocked.
