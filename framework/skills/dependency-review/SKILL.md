---
name: dependency-review
description: "Evaluate adding, upgrading, or removing a dependency. Use before introducing a package or external service, when auditing third-party code for security, license, maintenance, size, or offline suitability."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Dependency Review

## When to use

Use this skill when:

- A new package, library, tool, or external service is proposed.
- Dependencies need an upgrade or a health check.

Do not use it when:

- The dependency is already in use and the task does not change its version or usage.

## Objectives

- Decide whether the dependency is justified at all.
- Confirm it is compatible, maintained, licensed appropriately, and safe.
- Keep the dependency set small and deliberate.

## Prerequisites

- The need the dependency is meant to serve.
- The project's manifests, lockfiles, and constraints.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. State the need. Check whether the standard library, the platform, or an existing dependency already covers it.
2. Verify the package exists under exactly that name in the project's registry. Never assume a package or version exists.
3. Check compatibility with the project's language version, runtime, platforms, and existing dependencies.
4. Check maintenance: recent releases, issue activity, and whether it is deprecated.
5. Check the license against the project's needs.
6. Check security: known advisories for the version, install scripts, and the size of its transitive dependency tree.
7. Check behavior: does it make network calls, collect telemetry, or need a cloud service. For air-gapped or local-first projects this may rule it out.
8. Check cost: bundle or binary size and startup impact.
9. For upgrades, read the changelog for breaking changes and plan the code changes needed.
10. Pin the version through the project's lockfile. Do not install, upgrade, or remove anything without the user's approval.
11. If network access is not permitted, limit the review to what is already installed and say what could not be checked.

## Quality standards

- The recommendation is add, upgrade, replace, remove, or avoid, with reasons.
- Every claim about the package is verified or labelled unverified.
- Alternatives were considered, including writing a small amount of code instead.
- No change is made to manifests without approval.

## Verification

Before reporting the work as complete, confirm:

- Package name and version were confirmed in a registry or the lockfile.
- License and advisory checks state their source and date.
- Compatibility was checked against the actual versions in the project.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Recommendation with justification.
- Risk notes: security, license, maintenance, size, network behavior.
- Required code changes and a rollback path for upgrades.
