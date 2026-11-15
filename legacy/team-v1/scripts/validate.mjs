#!/usr/bin/env node
// Integrity checks for this agent-team port. No dependencies.
//
//   node scripts/validate.mjs [--quiet]
//
// Verifies each role definition's frontmatter against the platform's rules, the JSON contracts
// (including that the envelope schema accepts a valid handoff and rejects a verdict with no verdict),
// and that the charter, manifest and files on disk agree.

import { readFileSync, existsSync, statSync } from "node:fs";
import { join, dirname, resolve } from "node:path";

const ROOT = resolve(dirname(new URL(import.meta.url).pathname), "..");
const QUIET = process.argv.includes("--quiet");
const MANIFEST = {"pack":"multi-agent-claude","platform":"Claude Code","version":"1.0.0","charter":"CLAUDE.md","generated_from":"multi-agent (DeepSeek Harness pack) v1.0.0","roles":[{"id":"supervisor","title":"Supervisor","kind":"skill","path":".claude/skills/team-supervisor/SKILL.md","run_dir":null},{"id":"researcher","title":"Researcher","kind":"agent","path":".claude/agents/team-researcher.md","run_dir":"research"},{"id":"planner","title":"Planner","kind":"agent","path":".claude/agents/team-planner.md","run_dir":"plan"},{"id":"executor","title":"Executor","kind":"agent","path":".claude/agents/team-executor.md","run_dir":"exec"},{"id":"qa","title":"Test & QA","kind":"agent","path":".claude/agents/team-qa.md","run_dir":"qa"},{"id":"security","title":"Security Architect","kind":"agent","path":".claude/agents/team-security.md","run_dir":"security"},{"id":"monitor","title":"Monitor","kind":"agent","path":".claude/agents/team-monitor.md","run_dir":"monitor"}],"contracts":{"envelope":"team/contracts/envelope.schema.json","task":"team/contracts/task.schema.json","plan":"team/contracts/plan.schema.json"},"limits":{"description_max":700,"name_max":100}};

const failures = [];
const warnings = [];
const fail = (m) => failures.push(m);
const warn = (m) => warnings.push(m);

function parseFrontmatter(text, file) {
  if (!text.startsWith("---\n")) return { error: `${file}: does not start with ---` };
  const end = text.indexOf("\n---", 3);
  if (end === -1) return { error: `${file}: unterminated frontmatter` };
  const fields = {};
  for (const line of text.slice(4, end).split("\n")) {
    if (!line.trim() || /^\s/.test(line)) continue; // skip indented list items
    const m = line.match(/^([A-Za-z][A-Za-z0-9_-]*):\s*(.*)$/);
    if (!m) return { error: `${file}: unparseable frontmatter line: ${line.slice(0, 60)}` };
    let v = m[2].trim();
    if ((v.startsWith('"') && v.endsWith('"')) || (v.startsWith("'") && v.endsWith("'"))) v = v.slice(1, -1);
    fields[m[1]] = v;
  }
  return { fields, body: text.slice(end + 4) };
}

// ------------------------------------------------------------------ roles

for (const role of MANIFEST.roles) {
  const file = join(ROOT, role.path);
  if (!existsSync(file)) {
    fail(`${role.id}: missing ${role.path}`);
    continue;
  }
  const text = readFileSync(file, "utf8");
  const bytes = statSync(file).size;
  const fm = parseFrontmatter(text, role.path);

  if (fm.error) {
    fail(fm.error);
    continue;
  }
  const f = fm.fields;
  // OpenCode derives an agent's id from its filename and has no `name` frontmatter field.
  if (MANIFEST.platform === "OpenCode") {
    const base = role.path.split("/").pop().replace(/\.md$/, "");
    if (base !== `team-${role.id}`) fail(`${role.path}: filename must be team-${role.id}.md (OpenCode derives the id)`);
    if ("name" in f) fail(`${role.path}: OpenCode ignores a name field; identity comes from the filename`);
  } else if (f.name !== `team-${role.id}`) {
    fail(`${role.path}: name is "${f.name}", expected team-${role.id}`);
  }
  if (!f.description) fail(`${role.path}: missing description`);
  else if (f.description.length > MANIFEST.limits.description_max)
    fail(`${role.path}: description is ${f.description.length} chars, limit ${MANIFEST.limits.description_max}`);
  if ((f.description || "").length < 40) warn(`${role.path}: description is very short`);

  // Platform-specific required fields.
  if (MANIFEST.platform === "OpenCode" && role.kind === "agent" && !f.mode)
    fail(`${role.path}: OpenCode agents need a mode (primary or subagent)`);
  if (MANIFEST.platform === "Gemini CLI" && role.kind === "agent" && f.kind !== "local")
    fail(`${role.path}: Gemini subagents need kind: local`);
  if (MANIFEST.platform === "Google Antigravity" && role.kind === "agent" && f.subagent !== "true")
    fail(`${role.path}: Antigravity subagents need subagent: true`);

  if (bytes > 16000) fail(`${role.path}: ${bytes} bytes is too large for a role definition`);
  if (role.kind === "skill" && bytes > 8192)
    fail(`${role.path}: ${bytes} bytes exceeds the 8 KB practical limit for a skill body`);
  if (/\b(TODO|TBD|FIXME)\b/.test(text)) fail(`${role.path}: contains a TODO/TBD/FIXME marker`);
  if (text.includes("\t")) fail(`${role.path}: contains a tab`);
  if (fm.body.split("\n").length < 25) warn(`${role.path}: body is only ${fm.body.split("\n").length} lines`);
}

// ------------------------------------------------------------------ contracts

const ENVELOPE_VALID = {
  envelope: "team/v1",
  id: "env-4f2a91c3",
  run: "r-20261114-1015-add-rate-limit",
  from: "qa",
  to: "supervisor",
  kind: "verdict",
  task: "T-005",
  status: "done",
  summary: "All three criteria verified against the running app; no open defects.",
  verdict: "PASS",
  artifacts: ["runs/r-20261114-1015-add-rate-limit/qa/T-005.md"],
  evidence: ["burst 150 -> 100x200 then 50x429: scripts/burst.sh"],
};

const ENVELOPE_INVALID = { ...ENVELOPE_VALID, id: "env-zzz", kind: "done", status: "completed", summary: "done" };
const ENVELOPE_NO_VERDICT = { ...ENVELOPE_VALID, verdict: undefined };
delete ENVELOPE_NO_VERDICT.verdict;

function typeOf(v) {
  if (v === null) return "null";
  if (Array.isArray(v)) return "array";
  return typeof v === "number" ? (Number.isInteger(v) ? "integer" : "number") : typeof v;
}

function resolveRef(ref, root) {
  if (!ref.startsWith("#/")) return null;
  let node = root;
  for (const part of ref.slice(2).split("/")) node = node[part];
  return node;
}

function check(schema, data, path, errs, root) {
  if (!schema) return;
  if (schema.$ref) {
    if (schema.$ref.startsWith("#/")) {
      const target = resolveRef(schema.$ref, root);
      if (!target) throw new Error(`unresolvable ref ${schema.$ref}`);
      return check(target, data, path, errs, root);
    }
    const sub = JSON.parse(readFileSync(join(ROOT, "team/contracts", schema.$ref), "utf8"));
    return check(sub, data, path, errs, sub);
  }
  if (schema.allOf) for (const s of schema.allOf) check(s, data, path, errs, root);
  if (schema.if) {
    const probe = [];
    check(schema.if, data, path, probe, root);
    if (probe.length === 0 && schema.then) check(schema.then, data, path, errs, root);
  }
  if (schema.type && schema.type !== typeOf(data)) {
    errs.push(`${path}: expected ${schema.type}, got ${typeOf(data)}`);
    return;
  }
  if ("const" in schema && data !== schema.const) errs.push(`${path}: expected const ${JSON.stringify(schema.const)}`);
  if (schema.enum && !schema.enum.includes(data)) errs.push(`${path}: ${JSON.stringify(data)} not allowed`);
  if (typeof data === "string") {
    if (schema.minLength != null && data.length < schema.minLength) errs.push(`${path}: too short`);
    if (schema.maxLength != null && data.length > schema.maxLength) errs.push(`${path}: too long`);
    if (schema.pattern && !new RegExp(schema.pattern).test(data)) errs.push(`${path}: does not match ${schema.pattern}`);
  }
  if (Array.isArray(data)) {
    if (schema.minItems != null && data.length < schema.minItems) errs.push(`${path}: too few items`);
    if (schema.maxItems != null && data.length > schema.maxItems) errs.push(`${path}: too many items`);
    if (schema.items) data.forEach((v, i) => check(schema.items, v, `${path}[${i}]`, errs, root));
  }
  if (data && typeof data === "object" && !Array.isArray(data)) {
    for (const k of schema.required || []) if (!(k in data)) errs.push(`${path}: missing "${k}"`);
    for (const [k, v] of Object.entries(data)) {
      if (schema.properties?.[k]) check(schema.properties[k], v, `${path}.${k}`, errs, root);
      else if (schema.additionalProperties === false) errs.push(`${path}: unexpected "${k}"`);
    }
  }
}

function validate(schemaRel, data) {
  const schema = JSON.parse(readFileSync(join(ROOT, schemaRel), "utf8"));
  const errs = [];
  check(schema, data, "$", errs, schema);
  return errs;
}

for (const [name, rel] of Object.entries(MANIFEST.contracts)) {
  if (!existsSync(join(ROOT, rel))) fail(`contract missing: ${rel}`);
  else {
    try {
      const s = JSON.parse(readFileSync(join(ROOT, rel), "utf8"));
      if (!s.$id) fail(`${name}: missing $id`);
      if (!s.required?.length) fail(`${name}: no required fields`);
    } catch (e) {
      fail(`${name}: does not parse — ${e.message}`);
    }
  }
}

if (existsSync(join(ROOT, MANIFEST.contracts.envelope))) {
  const okErrs = validate(MANIFEST.contracts.envelope, ENVELOPE_VALID);
  if (okErrs.length) fail(`valid envelope rejected: ${okErrs.join("; ")}`);

  const badErrs = validate(MANIFEST.contracts.envelope, ENVELOPE_INVALID);
  if (badErrs.length === 0) fail("negative fixture accepted — envelope schema is too weak");

  const noVerdictErrs = validate(MANIFEST.contracts.envelope, ENVELOPE_NO_VERDICT);
  if (noVerdictErrs.length === 0) fail("verdict without a verdict field was accepted — conditional rule missing");
}

// ------------------------------------------------------------------ cross-references

const charterPath = join(ROOT, MANIFEST.charter);
if (!existsSync(charterPath)) fail(`charter missing: ${MANIFEST.charter}`);
else {
  const charter = readFileSync(charterPath, "utf8");
  for (const role of MANIFEST.roles) {
    if (!charter.includes(`\`${role.id}\``)) fail(`${MANIFEST.charter}: does not mention role ${role.id}`);
  }
  for (const gate of ["G0", "G1", "G2", "G3", "G4"]) {
    if (!charter.includes(gate)) fail(`${MANIFEST.charter}: does not define gate ${gate}`);
  }
  if (!charter.includes("team/v1")) fail(`${MANIFEST.charter}: envelope version team/v1 not stated`);
}

if (!existsSync(join(ROOT, "README.md"))) fail("missing README.md");

// ------------------------------------------------------------------ report

const checks = MANIFEST.roles.length + 4;
if (!QUIET) {
  console.log(`${MANIFEST.pack} ${MANIFEST.version} — ${MANIFEST.platform}`);
  console.log(`  roles: ${MANIFEST.roles.length} (${MANIFEST.roles.filter((r) => r.kind === "agent").length} agents, ${MANIFEST.roles.filter((r) => r.kind === "skill").length} skills)`);
  console.log("");
}
for (const w of warnings) console.log(`warning: ${w}`);
for (const f of failures) console.log(`error:   ${f}`);

if (failures.length === 0) {
  console.log(`PASS — ${checks} checks: role frontmatter, platform limits, contracts, envelope accept/reject, charter cross-references`);
} else {
  console.log(`FAIL — ${failures.length} error(s)`);
}
process.exit(failures.length === 0 ? 0 : 1);
