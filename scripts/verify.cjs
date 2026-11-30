#!/usr/bin/env node
'use strict';
const fs = require('fs');
const path = require('path');

const repoRoot = path.resolve(__dirname, '..');
const skillsDir = path.join(repoRoot, 'skills');

let violations = 0;
const log = (tag, msg) => console.log(`[${tag}] ${msg}`);
const fail = (msg) => { console.error(`[FAIL] ${msg}`); violations++; };

console.log('[*] UAS (uas-skill) — Verification Gate');
console.log(`[*] Repo: ${repoRoot}\n`);

// 1. Skills directory & skill enumeration (follow junctions/symlinks safely via statSync)
if (!fs.existsSync(skillsDir)) {
  console.error(`[ERROR] Skills directory not found: ${skillsDir}`);
  process.exit(1);
}

const skills = fs.readdirSync(skillsDir, { withFileTypes: true }).filter((entry) => {
  const full = path.join(skillsDir, entry.name);
  try {
    return fs.statSync(full).isDirectory() && fs.existsSync(path.join(full, 'SKILL.md'));
  } catch {
    return false;
  }
});

if (skills.length === 0) {
  fail('No skills found under skills/');
} else {
  log('PASS', `Discovered ${skills.length} universal skills (no artificial ceiling)`);
}

// 2. YAML frontmatter check: name === dir, single-line description 10..300 chars (no body size cap)
let fmErrors = 0;
for (const s of skills) {
  const filePath = path.join(skillsDir, s.name, 'SKILL.md');
  const content = fs.readFileSync(filePath, 'utf8');
  const fmMatch = content.match(/^---\r?\n([\s\S]*?)\r?\n---/);
  if (!fmMatch) {
    fail(`Missing YAML frontmatter in '${s.name}/SKILL.md'`);
    fmErrors++;
    continue;
  }
  const fm = fmMatch[1];
  const nameMatch = fm.match(/^name:\s*["']?([a-z0-9-]+)["']?\s*$/m);
  if (!nameMatch || nameMatch[1] !== s.name) {
    fail(`Frontmatter name mismatch in '${s.name}/SKILL.md' (got '${nameMatch ? nameMatch[1] : 'missing'}')`);
    fmErrors++;
  }
  const descMatch = fm.match(/^description:\s*["']?([^\r\n]+)["']?\s*$/m);
  if (!descMatch) {
    fail(`Missing single-line description in '${s.name}/SKILL.md'`);
    fmErrors++;
  } else {
    const desc = descMatch[1].replace(/^["']|["']$/g, '').trim();
    if (desc.length < 10 || desc.length > 300) {
      fail(`Description length out of bounds (10..300) in '${s.name}': ${desc.length} chars`);
      fmErrors++;
    }
  }
}
if (fmErrors === 0) log('PASS', `Frontmatter hygiene verified across ${skills.length} skills`);

// 3. Reference & script integrity inside each skill (zero dangling links)
let refErrors = 0;
for (const s of skills) {
  const skillRoot = path.join(skillsDir, s.name);
  const content = fs.readFileSync(path.join(skillRoot, 'SKILL.md'), 'utf8');
  const refMatches = [...content.matchAll(/references\/([a-zA-Z0-9_\-\.]+\.md)/g)];
  for (const m of refMatches) {
    const refFile = path.join(skillRoot, 'references', m[1]);
    if (!fs.existsSync(refFile)) {
      fail(`Dangling reference in '${s.name}/SKILL.md' -> 'references/${m[1]}'`);
      refErrors++;
    }
  }
  const scriptMatches = [...content.matchAll(/scripts\/([a-zA-Z0-9_\-\.]+\.(?:py|js|cjs|sh|ps1))/g)];
  for (const m of scriptMatches) {
    const scriptFile = path.join(skillRoot, 'scripts', m[1]);
    if (!fs.existsSync(scriptFile)) {
      fail(`Dangling script in '${s.name}/SKILL.md' -> 'scripts/${m[1]}'`);
      refErrors++;
    }
  }
}
if (refErrors === 0) log('PASS', 'Reference & script integrity: 0 dangling links');

// 4. JSON validity
let jsonCount = 0;
let jsonErrors = 0;
function walkFiles(dir, onFile) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === '.git' || entry.name === 'node_modules' || entry.name === '__pycache__' || entry.name === '.tmp') continue;
    const full = path.join(dir, entry.name);
    const st = fs.statSync(full);
    if (st.isDirectory()) walkFiles(full, onFile);
    else if (st.isFile()) onFile(full);
  }
}
walkFiles(repoRoot, (full) => {
  if (!full.endsWith('.json')) return;
  jsonCount++;
  try {
    JSON.parse(fs.readFileSync(full, 'utf8'));
  } catch (err) {
    fail(`Invalid JSON: ${path.relative(repoRoot, full)} — ${err.message}`);
    jsonErrors++;
  }
});
if (jsonErrors === 0) log('PASS', `JSON validity: ${jsonCount} files valid`);

// 5. Required files check
const requiredFiles = [
  'AGENTS.md',
  'README.md',
  'LICENSE',
  'package.json',
  'plugin.json',
  '.claude-plugin/plugin.json',
  'rules/core-invariants.md',
  'rules/execution-lifecycle.md',
  'rules/skill-governance.md',
  'rules/adapters/GEMINI.md',
  'rules/adapters/CLAUDE.md',
  'rules/adapters/HERMES.md',
  'rules/adapters/OPENCLAW.md',
  'scripts/install.ps1',
  'scripts/install.sh',
  'scripts/sync-hub.ps1',
  'scripts/cli.cjs',
  'templates/workspace-AGENTS.md',
  'templates/KNOWLEDGE_REGISTRY.md'
];
let reqMissing = 0;
for (const rf of requiredFiles) {
  if (!fs.existsSync(path.join(repoRoot, rf))) {
    fail(`Required file missing: ${rf}`);
    reqMissing++;
  }
}
if (reqMissing === 0) log('PASS', `Required repository structure: ${requiredFiles.length}/${requiredFiles.length} present`);

// 6. Anti-Personal-Leak Gate
const leakPatterns = [
  { name: 'Windows user path', re: /C:\\\\?Users\\\\/i },
  { name: 'macOS user path', re: /\/Users\/(?!<)[a-z0-9_-]+/i },
  { name: 'Personal handle', re: /\bhotme\b/i },
  { name: 'Private EA folder', re: /EA_METHA/i },
  { name: 'Private domain', re: /metha-survey/i },
  { name: 'Private project name', re: /\bmesurv\b/i },
  { name: 'Student ID', re: /6610554196/ },
  { name: 'Machine hostname', re: /NITROAN/i },
  { name: 'Decoupled skill reference', re: /\/medesign\b/i }
];
const selfExcluded = new Set([
  path.join('scripts', 'verify.cjs'),
  path.join('tests', 'test_installer.cjs')
]);
let leakCount = 0;
walkFiles(repoRoot, (full) => {
  const rel = path.relative(repoRoot, full);
  if (selfExcluded.has(rel)) return;
  if (!/\.(md|js|cjs|mjs|ts|py|ps1|sh|json|yaml|yml|txt)$/i.test(rel)) return;
  const content = fs.readFileSync(full, 'utf8');
  for (const pat of leakPatterns) {
    if (pat.re.test(content)) {
      fail(`Personal/coupled leak (${pat.name}) in ${rel}`);
      leakCount++;
    }
  }
});
if (leakCount === 0) log('PASS', 'Anti-personal-leak gate: 0 leaks detected');

// 7. Memory isolation
for (const forbidden of ['USER.md', 'MEMORY.md']) {
  if (fs.existsSync(path.join(repoRoot, 'rules', forbidden))) {
    fail(`Memory file '${forbidden}' must not exist inside rules/`);
  }
}
log('PASS', 'Memory isolation verified');

console.log('');
if (violations > 0) {
  console.error(`[BLOCKED] ${violations} invariant failure(s).`);
  process.exit(1);
}
console.log(`[OK] All UAS verification gates passed (${skills.length} skills).`);
