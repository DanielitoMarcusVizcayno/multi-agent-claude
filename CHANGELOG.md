# Changelog

## 2.0.0 (2026-11-15)

The repository changes from a project-level seven-role team into a user-level framework.

### Added

- 20 specialist agents in `framework/agents/`, each with an explicit tool allowlist.
- 30 skills in `framework/skills/`.
- Orchestration rule `framework/rules/development-framework.md`: task tiers, specialist routing,
  delegation briefs, parallel-work rules, independent verification, quality gates, governance.
- Installers and uninstallers for Windows (PowerShell 5.1 and later) and for macOS and Ubuntu (bash
  3.2 and later). Dry run by default. Existing files are never overwritten.
- Static validator `scripts/validate.mjs` and installer round-trip tests.
- GitHub Actions workflow that runs the validator and installer tests on Windows, macOS, and Ubuntu.
- `.gitattributes` forcing LF line endings.

### Changed

- The earlier pack (supervisor skill, six `team-*` agents, envelope and board contracts) moved
  unchanged to `legacy/team-v1/`. Its risk tiers, delegation contract, evidence requirement, and
  rule against self-certification were carried into the new orchestration rule in a lighter form.
  Run folders, JSON envelopes, and the task board were not carried over.
- `README.md` and `CLAUDE.md` rewritten for the framework.

### Decisions

- The orchestration layer ships as a user-level rules file, so a user's own `CLAUDE.md` is never
  edited.
- The main session coordinates. Specialists have no `Agent` tool.
- Only `technical-researcher` has web tools.
- No agent sets a model, permission mode, hooks, MCP servers, or memory.

### Verification at release

Performed on Linux with Node 22 and Claude Code 2.1.325:

- `node scripts/validate.mjs`: 2,412 static checks passed. A negative control (a reviewer given
  `Write` and `Agent`, and an unquoted description containing a colon) was correctly rejected.
- All 50 frontmatter blocks also parse with an independent YAML parser (PyYAML).
- `bash scripts/test-install.sh`: all 22 round-trip checks passed.
- Live load: after installing into a clean configuration folder, a Claude Code session's startup
  listing contained all 20 agents and all 30 skills.
- `node legacy/team-v1/scripts/validate.mjs`: passed after the move.

Performed by GitHub Actions on the release commit (run 43682103483), on `windows-latest`,
`macos-latest`, and `ubuntu-latest`:

- Static validator: passed on all three.
- Installer round trip under PowerShell 7: passed on all three.
- Installer round trip under Windows PowerShell 5.1: passed on Windows.
- Installer round trip under bash: passed on macOS and Ubuntu.

Not verified:

- Installation into a real, populated user configuration folder on Windows or macOS. The tests use
  a temporary folder with simulated existing files.
- That the rules file is loaded into a live session. The session used for the live load check had
  no credentials, so no prompt could be sent.
- Model behavior: whether Claude selects the intended agent or skill for a given request.
- `claude plugin validate` was tried on the installed skills and agents folders and reported
  success, but it also reported success for a deliberately malformed skill, so it is not counted
  as evidence.
- Name collisions with skills or agents already present on a real machine. The installer detects
  and skips them, but none were present in the test environment beyond the simulated ones.

## 1.0.0

Initial seven-role project pack, now in `legacy/team-v1/`.
