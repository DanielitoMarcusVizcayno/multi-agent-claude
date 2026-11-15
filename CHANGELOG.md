# Changelog

## 1.1.0 — 2026-11-15

### Fixed
- `CLAUDE.md` opened with "You are the Supervisor", and every subagent inherits `CLAUDE.md`, so each
  worker was told it was both the Supervisor and its own role. The shared charter no longer assigns an
  identity.
- `scripts/validate.mjs` failed on Windows: the repository root came from `URL.pathname` (`/e:/...`), and
  CRLF checkouts broke frontmatter parsing. It now uses `fileURLToPath`, `.gitattributes` keeps text LF,
  and the validator reports CRLF explicitly.

### Changed
- The charter moved from `CLAUDE.md` into the `team-protocol` skill. Worker agents preload it via
  `skills:`; the Supervisor loads it on demand; `CLAUDE.md` is now a short pointer, so sessions outside a
  team run no longer carry ~1,700 tokens of charter. The install now appends `CLAUDE.md` instead of
  overwriting it.
- `/team-run` moved from `.claude/commands/` (legacy format) to `.claude/skills/team-run/` with
  `disable-model-invocation: true`, so only the user can start a team run.
- Supervisor failure handling and conflict resolution moved to `team-supervisor/reference/`, loaded only
  when needed.
- `validate.mjs` reads `team/manifest.json` instead of an embedded copy, and no longer requires a root
  `README.md`.

### Added
- Supervisor scripts under `team-supervisor/scripts/`, pre-approved via `allowed-tools`: `init-run.mjs`,
  `board.mjs`, `check-envelope.mjs`, `gate-g2.mjs`. G2 now mechanically checks envelope-id uniqueness,
  artifact existence and placement, and write scope — previously stated as uncheckable by schema.
- `runs/<run>/envelopes.jsonl`: ledger of envelopes accepted at G2.
- Validator checks for every skill (name format, reserved words, description and listing limits, <500
  lines, linked files and scripts exist, scripts parse) and for agent skill preloads, including that every
  worker preloads the charter.
- `scripts/tests/`: end-to-end tests for the scripts and negative tests for the validator
  (`node --test scripts/tests/`).

## 1.0.0

Initial Claude Code port of the multi-agent team.
