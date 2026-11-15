---
name: offline-compliance
description: "Verify that a project honors local-first, offline, or air-gapped requirements. Use when a project must run without network access, avoid cloud services, telemetry, external APIs, CDNs, or remote assets."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Offline Compliance

## When to use

Use this skill when:

- The project states local-first, offline-capable, or air-gapped operation.
- A change adds a dependency, asset, or integration to such a project.

Do not use it when:

- The project has no offline or network restriction. Do not impose one.

## Objectives

- Confirm the application works with no network where it must.
- Find every network dependency, obvious or hidden.
- Keep new work from breaking the constraint.

## Prerequisites

- The project's stated offline or network policy.
- Access to the source, configuration, and dependency manifests.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Read the project's stated policy and restate it precisely: fully air-gapped, offline-capable with optional sync, or local-first. If none is stated, stop and confirm with the user. Do not assume.
2. Search the source and configuration for network use: URLs, hosts, fetch and socket calls, SDK clients, update checks, and analytics.
3. Check assets: fonts, scripts, styles, images, and models loaded from remote hosts or CDNs. These must be bundled locally.
4. Check dependencies for network behavior, telemetry, license checks, and download-on-install or download-on-first-run steps.
5. Check build and install steps: can the project be built and installed from local or mirrored sources.
6. Check data: storage is local, and any sync is optional, explicit, and safe to leave off.
7. Check AI features: models and inference run locally, with no hosted API fallback.
8. Check defaults: nothing phones home, auto-updates, or reports errors externally unless the policy allows it.
9. Where possible, run the application with the network disabled and exercise the core tasks. Record what happened.
10. List each violation with location and a local alternative.

## Quality standards

- The policy being checked is stated up front.
- Every network touchpoint is found, listed, and classified as allowed or not.
- Hidden dependencies such as fonts, CDNs, and install-time downloads are covered.
- No new network dependency is introduced by the audit itself.

## Verification

Before reporting the work as complete, confirm:

- The search patterns used are listed.
- Any offline run was actually performed, with results. If it was not possible, that is stated.
- Each dependency flagged has evidence of its network behavior.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Network touchpoint inventory with classification.
- Violations with local alternatives.
- Compliance verdict and untested areas.
