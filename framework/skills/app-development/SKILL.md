---
name: app-development
description: "Build or change desktop, mobile, or cross-platform application code. Use for native or hybrid apps, local storage, OS integration, packaging, installers, updates, permissions, and offline behavior."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# App Development

## When to use

Use this skill when:

- The task targets a desktop or mobile application rather than a browser page or a server.
- Packaging, installation, platform permissions, or local data storage are involved.

Do not use it when:

- The task is purely web frontend or server-side. Use frontend-development or backend-development.

## Objectives

- Deliver application code that behaves correctly on each target platform.
- Keep user data safe on the device and intact across updates.
- Make the app functional, not a visual prototype.

## Prerequisites

- The target platforms and their minimum versions.
- The project's framework and build toolchain.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Confirm target platforms, versions, and the framework in use from the project files.
2. Follow the existing application structure: process or thread model, navigation, state, and storage layers.
3. Keep platform-specific code behind a small interface so shared logic stays portable. Handle path separators, case sensitivity, line endings, and home directory differences across Windows, macOS, and Linux.
4. Store user data in the platform's proper location. Persist preferences and application state where users expect it.
5. Design for offline first where it fits: the app starts and core tasks work without a network. Add network features only as the project permits.
6. Request only the permissions the feature needs, at the moment it needs them, and handle refusal gracefully.
7. Keep the interface responsive: move long work off the main or UI thread and show progress.
8. Handle lifecycle events: start, suspend, resume, low resources, and shutdown without data loss.
9. Plan data migration for updates so existing user data survives a version change.
10. Build and run on each target that is available. State clearly which platforms were not tested.

## Quality standards

- No platform assumed without checking. Cross-platform claims are tested or labelled untested.
- User data is never lost by an update or a crash during save.
- Secrets use the platform's secure storage, never plain files.
- No telemetry or background network use without explicit approval.

## Verification

Before reporting the work as complete, confirm:

- The app was built and launched on the available platforms, with results recorded.
- Core tasks were exercised offline where offline support is required.
- Data survives a restart and a simulated upgrade where applicable.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Implemented code within the assigned scope.
- Build and run notes per platform, including untested platforms.
- Notes on permissions, storage locations, and migration.
