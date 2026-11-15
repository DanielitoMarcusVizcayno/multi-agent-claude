#!/usr/bin/env node
// Static integrity checks for the Universal Claude Development Framework. No dependencies.
//
//   node scripts/validate.mjs [--quiet]
//
// Checks structure, YAML frontmatter, supported fields, permission boundaries, agent-to-skill
// mappings, duplicates, context budgets, and cross-platform file hygiene. It does not start
// Claude Code, so it cannot prove that the files load in a live session.

import { readFileSync, readdirSync, existsSync, statSync } from "node:fs";
import { join, dirname, resolve, relative } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const FW = join(ROOT, "framework");
const QUIET = process.argv.includes("--quiet");

const EXPECTED_AGENTS = [
  "lead-orchestrator", "product-manager", "technical-researcher", "software-architect",
  "frontend-engineer", "backend-engineer", "application-engineer", "database-engineer",
  "ai-engineer", "automation-engineer", "devops-engineer", "ui-designer", "ux-designer",
  "design-system-architect", "accessibility-specialist", "security-engineer", "qa-engineer",
  "code-reviewer", "performance-engineer", "technical-writer",
];
const EXPECTED_SKILLS = [
  "project-audit", "requirements-analysis", "implementation-plan", "technical-research",
  "system-design", "architecture-review", "api-design", "database-design", "frontend-development",
  "backend-development", "app-development", "code-refactoring", "debugging", "dependency-review",
  "ui-design", "ux-review", "design-system", "responsive-design", "dashboard-design",
  "accessibility-audit", "ai-integration", "agent-orchestration", "prompt-engineering",
  "security-audit", "offline-compliance", "code-review", "test-generation", "regression-testing",
  "performance-audit", "technical-documentation",
];

// Fields documented at https://code.claude.com/docs/en/sub-agents and /skills.
// Claude Code ignores unknown fields silently, so a typo would go unnoticed without this list.
const AGENT_FIELDS = new Set([
  "name", "description", "tools", "disallowedTools", "model", "permissionMode", "maxTurns",
  "autoCompactWindow", "skills", "mcpServers", "hooks", "memory", "background", "omitClaudeMd",
  "effort", "isolation", "color", "initialPrompt", "experimental",
]);
const SKILL_FIELDS = new Set([
  "name", "description", "when_to_use", "argument-hint", "arguments", "disable-model-invocation",
  "user-invocable", "allowed-tools", "disallowed-tools", "model", "effort", "context", "agent",
  "background", "hooks", "paths", "shell", "metadata", "license", "compatibility",
]);
// Framework policy (stricter than the platform): fields that would widen permissions or add
// automation or network integrations are not allowed in shipped files.
const AGENT_FORBIDDEN = ["permissionMode", "hooks", "mcpServers", "memory", "initialPrompt", "background"];
const SKILL_FORBIDDEN = ["allowed-tools", "hooks", "shell", "context", "agent", "model"];
const KNOWN_TOOLS = new Set(["Read", "Write", "Edit", "Bash", "Grep", "Glob", "Skill", "WebSearch", "WebFetch", "Agent"]);
const WRITE_TOOLS = ["Write", "Edit", "NotebookEdit"];
const READ_ONLY_AGENTS = new Set([
  "lead-orchestrator", "product-manager", "technical-researcher", "software-architect",
  "ux-designer", "accessibility-specialist", "security-engineer", "code-reviewer",
]);
const NO_SHELL_AGENTS = new Set([
  "lead-orchestrator", "product-manager", "technical-researcher", "software-architect",
  "ux-designer", "ui-designer", "technical-writer",
]);
const WEB_AGENTS = new Set(["technical-researcher"]);
const AGENT_SECTIONS = [
  "## Purpose", "## When to delegate here", "## Responsibilities", "## Operating procedure",
  "## Skills", "## Permission boundaries", "## Verification requirements", "## Deliverables",
  "## Return format",
];
const SKILL_SECTIONS = [
  "## When to use", "## Objectives", "## Prerequisites", "## Procedure", "## Quality standards",
  "## Verification", "## Deliverables",
];
const LIMITS = {
  agentDescription: 400, // keeps the agent listing small
  skillDescription: 300, // platform caps description + when_to_use at 1,536; we stay far below
  skillLines: 150,       // platform guidance is under 500 lines
  agentLines: 150,
  preloadedSkills: 3,    // preloaded skills are injected in full
  ruleLines: 200,        // platform guidance for CLAUDE.md and rules files
  skillListingChars: 8000,
};

const failures = [];
const warnings = [];
let checks = 0;
const fail = (m) => failures.push(m);
const warn = (m) => warnings.push(m);
const ok = (cond, msg) => { checks++; if (!cond) fail(msg); return cond; };
const rel = (p) => relative(ROOT, p).split("\\").join("/");

// Minimal YAML subset: scalars, quoted scalars, block lists, one-level maps.
function parseFrontmatter(text, file) {
  if (!text.startsWith("---\n")) return { error: `${file}: must start with --- on the first line` };
  const end = text.indexOf("\n---\n", 3);
  if (end === -1) return { error: `${file}: unterminated frontmatter` };
  const fields = {};
  let key = null;
  for (const line of text.slice(4, end).split("\n")) {
    if (!line.trim()) continue;
    if (line.includes("\t")) return { error: `${file}: tab character in frontmatter` };
    const item = line.match(/^\s+-\s+(.*)$/);
    const sub = line.match(/^\s+([A-Za-z][\w-]*):\s*(.*)$/);
    const top = line.match(/^([A-Za-z][\w-]*):\s*(.*)$/);
    if (top) {
      key = top[1];
      if (key in fields) return { error: `${file}: duplicate frontmatter key ${key}` };
      const v = top[2].trim();
      if (v === "") fields[key] = null;
      else {
        const quoted = /^".*"$/.test(v) || /^'.*'$/.test(v);
        if (!quoted && /: |^[\[{>|*&!%@`]| #/.test(v))
          return { error: `${file}: value of ${key} needs quotes to be valid YAML` };
        fields[key] = quoted ? v.slice(1, -1) : v;
      }
    } else if (item && key) {
      if (fields[key] === null) fields[key] = [];
      if (!Array.isArray(fields[key])) return { error: `${file}: mixed value types for ${key}` };
      fields[key].push(item[1].trim().replace(/^["']|["']$/g, ""));
    } else if (sub && key) {
      if (fields[key] === null) fields[key] = {};
      if (Array.isArray(fields[key]) || typeof fields[key] !== "object")
        return { error: `${file}: mixed value types for ${key}` };
      fields[key][sub[1]] = sub[2].trim().replace(/^["']|["']$/g, "");
    } else {
      return { error: `${file}: unparseable frontmatter line: ${line.slice(0, 60)}` };
    }
  }
  return { fields, body: text.slice(end + 5) };
}

function hygiene(text, file) {
  ok(!text.includes("\r"), `${file}: contains CRLF line endings; use LF`);
  ok(!text.includes("\u2014"), `${file}: contains an em dash`);
  ok(text.charCodeAt(0) !== 0xfeff, `${file}: starts with a byte order mark`);
  ok(text.endsWith("\n"), `${file}: must end with a newline`);
}

function splitTools(v) {
  const out = [];
  let depth = 0, cur = "";
  for (const ch of String(v)) {
    if (ch === "(") depth++;
    if (ch === ")") depth--;
    if (ch === "," && depth === 0) { out.push(cur.trim()); cur = ""; } else cur += ch;
  }
  if (cur.trim()) out.push(cur.trim());
  return out;
}

function listDir(dir) {
  return existsSync(dir) ? readdirSync(dir).sort() : [];
}

// ------------------------------------------------------------------ structure
for (const d of ["agents", "skills", "rules", "docs"])
  ok(existsSync(join(FW, d)) && statSync(join(FW, d)).isDirectory(), `framework/${d}: directory missing`);

// ------------------------------------------------------------------ skills
const skillDirs = listDir(join(FW, "skills"));
ok(!skillDirs.includes("manifest.json"),
  "framework/skills/manifest.json must not exist (older Claude Code versions move listed skills to trash)");
const skills = new Map();
for (const name of EXPECTED_SKILLS) ok(skillDirs.includes(name), `skill missing: ${name}`);
for (const dir of skillDirs) {
  const p = join(FW, "skills", dir);
  if (!statSync(p).isDirectory()) { fail(`framework/skills/${dir}: unexpected file`); continue; }
  ok(EXPECTED_SKILLS.includes(dir), `framework/skills/${dir}: not in the expected skill list`);
  ok(/^[a-z][a-z0-9-]*$/.test(dir), `framework/skills/${dir}: use lowercase letters, digits, and hyphens`);
  const entries = readdirSync(p);
  const file = `framework/skills/${dir}/SKILL.md`;
  if (!ok(entries.includes("SKILL.md"), `${file}: missing (the name is case-sensitive on Linux)`)) continue;
  const text = readFileSync(join(p, "SKILL.md"), "utf8");
  hygiene(text, file);
  const fm = parseFrontmatter(text, file);
  if (!ok(!fm.error, fm.error)) continue;
  const f = fm.fields;
  for (const k of Object.keys(f)) ok(SKILL_FIELDS.has(k), `${file}: unsupported frontmatter field ${k}`);
  for (const k of SKILL_FORBIDDEN) ok(!(k in f), `${file}: field ${k} is not allowed by framework policy`);
  ok(f.name === dir, `${file}: name must equal the directory name`);
  ok(!String(f.name || "").startsWith("anthropic-skills"), `${file}: reserved name prefix`);
  ok(typeof f.description === "string" && f.description.length >= 40, `${file}: description missing or too short`);
  ok(String(f.description || "").length <= LIMITS.skillDescription,
    `${file}: description is ${String(f.description || "").length} chars, limit ${LIMITS.skillDescription}`);
  ok(/\bUse (when|for|before|after)\b/.test(String(f.description || "")), `${file}: description must state when to use the skill`);
  ok(f.metadata && f.metadata.framework === "ucdf" && /^\d+\.\d+\.\d+$/.test(f.metadata.version || ""),
    `${file}: metadata.framework and metadata.version are required`);
  for (const s of SKILL_SECTIONS) ok(fm.body.includes(`\n${s}\n`), `${file}: missing section "${s}"`);
  ok(/\n1\. /.test(fm.body), `${file}: procedure must be a numbered list`);
  const lines = text.split("\n").length;
  ok(lines <= LIMITS.skillLines, `${file}: ${lines} lines, limit ${LIMITS.skillLines}`);
  skills.set(dir, { description: f.description, users: [] });
}

// ------------------------------------------------------------------ agents
const agentFiles = listDir(join(FW, "agents"));
const agents = new Map();
for (const name of EXPECTED_AGENTS) ok(agentFiles.includes(`${name}.md`), `agent missing: ${name}`);
for (const fileName of agentFiles) {
  const file = `framework/agents/${fileName}`;
  if (!ok(fileName.endsWith(".md"), `${file}: unexpected file`)) continue;
  const name = fileName.slice(0, -3);
  ok(EXPECTED_AGENTS.includes(name), `${file}: not in the expected agent list`);
  const text = readFileSync(join(FW, "agents", fileName), "utf8");
  hygiene(text, file);
  const fm = parseFrontmatter(text, file);
  if (!ok(!fm.error, fm.error)) continue;
  const f = fm.fields;
  for (const k of Object.keys(f)) ok(AGENT_FIELDS.has(k), `${file}: unsupported frontmatter field ${k}`);
  for (const k of AGENT_FORBIDDEN) ok(!(k in f), `${file}: field ${k} is not allowed by framework policy`);
  ok(f.name === name, `${file}: name must equal the file name`);
  ok(/^[a-z][a-z0-9-]*$/.test(name) && name.length <= 256, `${file}: invalid agent name`);
  ok(typeof f.description === "string" && f.description.length >= 40, `${file}: description missing or too short`);
  ok(String(f.description || "").length <= LIMITS.agentDescription,
    `${file}: description is ${String(f.description || "").length} chars, limit ${LIMITS.agentDescription}`);
  ok(/\bUse (to|for|when|after|before)\b/.test(String(f.description || "")), `${file}: description must state when to delegate`);

  // permission boundaries
  ok(typeof f.tools === "string", `${file}: an explicit tools allowlist is required (least privilege)`);
  const tools = splitTools(f.tools || "");
  const bare = tools.map((t) => t.replace(/\(.*\)$/, ""));
  for (const t of bare) ok(KNOWN_TOOLS.has(t), `${file}: unknown tool ${t}`);
  ok(new Set(bare).size === bare.length, `${file}: duplicate tool in allowlist`);
  ok(!bare.some((t) => t.startsWith("mcp__")), `${file}: MCP tools are not allowed`);
  if (READ_ONLY_AGENTS.has(name))
    ok(!bare.some((t) => WRITE_TOOLS.includes(t)), `${file}: read-only agent must not have Write or Edit`);
  if (NO_SHELL_AGENTS.has(name)) ok(!bare.includes("Bash"), `${file}: this agent must not have Bash`);
  ok(WEB_AGENTS.has(name) === (bare.includes("WebSearch") || bare.includes("WebFetch")),
    `${file}: web tools are reserved for ${[...WEB_AGENTS].join(", ")}`);
  if (name === "lead-orchestrator") {
    const agentTool = tools.find((t) => t.startsWith("Agent"));
    if (ok(agentTool && /^Agent\(.+\)$/.test(agentTool), `${file}: must use an Agent(...) allowlist`)) {
      const allowed = agentTool.slice(6, -1).split(",").map((s) => s.trim());
      const expected = EXPECTED_AGENTS.filter((a) => a !== name);
      ok(allowed.length === expected.length && expected.every((a) => allowed.includes(a)),
        `${file}: Agent(...) allowlist must name exactly the other 19 agents`);
    }
  } else {
    ok(!bare.includes("Agent"), `${file}: specialists must not have the Agent tool (delegation stays one level deep)`);
  }
  ok(bare.includes("Skill"), `${file}: Skill tool required to load on-demand skills`);

  // skills
  const preloaded = f.skills === undefined ? [] : f.skills;
  ok(Array.isArray(preloaded), `${file}: skills must be a list`);
  ok(preloaded.length <= LIMITS.preloadedSkills, `${file}: preloads ${preloaded.length} skills, limit ${LIMITS.preloadedSkills}`);
  const section = (fm.body.split("\n## Skills\n")[1] || "").split("\n## ")[0];
  const [preText, demandText = ""] = section.split("Load on demand");
  const inPre = [...preText.matchAll(/^- `([a-z0-9-]+)`$/gm)].map((m) => m[1]);
  const onDemand = [...demandText.matchAll(/^- `([a-z0-9-]+)`$/gm)].map((m) => m[1]);
  ok(JSON.stringify(inPre) === JSON.stringify(preloaded), `${file}: Skills section does not match the skills frontmatter`);
  ok(preloaded.length + onDemand.length >= 1, `${file}: no relevant skills listed`);
  for (const s of [...preloaded, ...onDemand]) ok(skills.has(s), `${file}: references unknown skill ${s}`);
  ok(!preloaded.some((s) => onDemand.includes(s)), `${file}: a skill is listed as both preloaded and on demand`);
  for (const s of preloaded) skills.get(s)?.users.push(`\`${name}\` P`);
  for (const s of onDemand) skills.get(s)?.users.push(`\`${name}\` O`);

  for (const s of AGENT_SECTIONS) ok(fm.body.includes(`\n${s}\n`), `${file}: missing section "${s}"`);
  ok(/bypassPermissions|dontAsk/.test(text) === false, `${file}: must not mention permission-skipping modes`);
  const lines = text.split("\n").length;
  ok(lines <= LIMITS.agentLines, `${file}: ${lines} lines, limit ${LIMITS.agentLines}`);
  agents.set(name, { description: f.description, preloaded, onDemand });
}

// ------------------------------------------------------------------ mappings and duplicates
for (const [name, s] of skills) ok(s.users.length > 0, `skill ${name} is not mapped to any agent`);

const matrixPath = join(FW, "docs", "agent-skill-matrix.md");
if (ok(existsSync(matrixPath), "framework/docs/agent-skill-matrix.md: missing")) {
  const matrix = readFileSync(matrixPath, "utf8");
  hygiene(matrix, "framework/docs/agent-skill-matrix.md");
  for (const [name, a] of agents) {
    const row = matrix.split("\n").find((l) => l.startsWith(`| \`${name}\` |`));
    if (!ok(row, `matrix: no row for agent ${name}`)) continue;
    const cells = row.split("|").map((c) => c.trim());
    const pre = [...cells[3].matchAll(/`([a-z0-9-]+)`/g)].map((m) => m[1]);
    const dem = [...cells[4].matchAll(/`([a-z0-9-]+)`/g)].map((m) => m[1]);
    ok(JSON.stringify(pre) === JSON.stringify(a.preloaded) && JSON.stringify(dem) === JSON.stringify(a.onDemand),
      `matrix: row for ${name} does not match the agent definition`);
  }
  for (const [name, s] of skills) {
    const row = matrix.split("\n").find((l) => l.startsWith(`| \`${name}\` |`) && / [PO](,| \|)/.test(l));
    const listed = row ? row.split("|")[2].split(",").map((c) => c.trim()).sort().join(", ") : "";
    ok(listed === [...s.users].sort().join(", "), `matrix: row for skill ${name} does not match the agent definitions`);
  }
}

const seen = new Map();
for (const [kind, map] of [["agent", agents], ["skill", skills]]) {
  for (const [name, v] of map) {
    const key = String(v.description).toLowerCase();
    ok(!seen.has(key), `duplicate description: ${kind} ${name} and ${seen.get(key)}`);
    seen.set(key, `${kind} ${name}`);
  }
}
// An agent and a skill may share a domain, but must never share a name.
for (const name of agents.keys()) ok(!skills.has(name), `name used by both an agent and a skill: ${name}`);

// ------------------------------------------------------------------ orchestration rule
const rulePath = join(FW, "rules", "development-framework.md");
if (ok(existsSync(rulePath), "framework/rules/development-framework.md: missing")) {
  const rule = readFileSync(rulePath, "utf8");
  hygiene(rule, "framework/rules/development-framework.md");
  ok(!rule.startsWith("---"), "rule: must not have frontmatter (a paths field would stop it loading everywhere)");
  const lines = rule.split("\n").length;
  ok(lines <= LIMITS.ruleLines, `rule: ${lines} lines, limit ${LIMITS.ruleLines}`);
  for (const name of agents.keys()) ok(rule.includes(`\`${name}\``), `rule: routing table does not mention ${name}`);
  for (const m of rule.matchAll(/`([a-z]+(?:-[a-z]+)+)`/g)) {
    ok(agents.has(m[1]) || skills.has(m[1]), `rule: refers to unknown agent or skill ${m[1]}`);
  }
  ok(!/^@\S/m.test(rule), "rule: must not import other files");
}

// ------------------------------------------------------------------ repository hygiene
for (const f of ["install/install.sh", "install/uninstall.sh", "install/install.ps1", "install/uninstall.ps1",
  "scripts/test-install.sh", "scripts/test-install.ps1", "README.md", "CHANGELOG.md", "CLAUDE.md",
  ".gitattributes", "framework/docs/delegation-contract.md"]) {
  if (ok(existsSync(join(ROOT, f)), `${f}: missing`)) hygiene(readFileSync(join(ROOT, f), "utf8"), f);
}
for (const f of ["install/install.sh", "install/uninstall.sh", "install/install.ps1", "install/uninstall.ps1"]) {
  if (!existsSync(join(ROOT, f))) continue;
  const t = readFileSync(join(ROOT, f), "utf8");
  ok(!/\b(curl|wget|Invoke-WebRequest|Invoke-RestMethod|iwr|irm|Start-BitsTransfer)\b/.test(t),
    `${f}: installers must not make network calls`);
  ok(!/settings\.json["']?\s*(>|\|\s*Set-Content|\|\s*Out-File)/.test(t), `${f}: installers must not write settings.json`);
}

// ------------------------------------------------------------------ report
const listing = [...skills.entries()].reduce((n, [name, s]) => n + name.length + String(s.description).length + 4, 0);
ok(listing <= LIMITS.skillListingChars,
  `skill listing is about ${listing} chars, over the framework budget of ${LIMITS.skillListingChars}`);
const preloadMax = Math.max(0, ...[...agents.values()].map((a) => a.preloaded.length));

if (!QUIET) {
  console.log("Universal Claude Development Framework: static validation");
  console.log(`  agents: ${agents.size} of ${EXPECTED_AGENTS.length}   skills: ${skills.size} of ${EXPECTED_SKILLS.length}`);
  console.log(`  skill listing cost: about ${listing} characters for ${skills.size} skills`);
  console.log(`  preloaded skills per agent: at most ${preloadMax}`);
  for (const w of warnings) console.log(`  warning: ${w}`);
}
if (failures.length) {
  for (const f of failures) console.error(`FAIL ${f}`);
  console.error(`\nFAIL: ${failures.length} of ${checks} checks failed`);
  process.exit(1);
}
console.log(`PASS: ${checks} static checks (structure, frontmatter, permissions, mappings, duplicates, budgets, hygiene)`);
console.log("Not covered: loading in a live Claude Code session. See README, section Validation.");
