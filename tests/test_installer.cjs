#!/usr/bin/env node
'use strict';
const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');

const repoRoot = path.resolve(__dirname, '..');
const tmpHome = fs.mkdtempSync(path.join(os.tmpdir(), 'uas-test-home-'));
const extraDir = fs.mkdtempSync(path.join(os.tmpdir(), 'uas-extra-skill-'));

try {
  // Prepare a dummy external standalone skill to verify per-skill decoupling
  const customSkill = path.join(extraDir, 'custom-demo');
  fs.mkdirSync(customSkill, { recursive: true });
  fs.writeFileSync(
    path.join(customSkill, 'SKILL.md'),
    '---\nname: custom-demo\ndescription: "Demo standalone skill for installer verification."\n---\n\n# Demo\n',
    'utf8'
  );

  const sourcePlugin = path.join(customSkill, '.claude-plugin');
  fs.mkdirSync(sourcePlugin);
  fs.writeFileSync(path.join(sourcePlugin, 'plugin.json'), '{"name":"custom-demo"}');
  const legacyPlugin = path.join(tmpHome, '.agents', 'skills', 'custom-demo', '.claude-plugin');
  fs.mkdirSync(legacyPlugin, { recursive: true });
  fs.writeFileSync(path.join(legacyPlugin, 'plugin.json'), '{"name":"legacy-plugin"}');

  // Pre-create .windsurf, .hermes, and AppData/Local/hermes/skills to verify conditional wiring
  fs.mkdirSync(path.join(tmpHome, '.windsurf'), { recursive: true });
  fs.mkdirSync(path.join(tmpHome, '.hermes'), { recursive: true });
  fs.mkdirSync(path.join(tmpHome, 'AppData', 'Local', 'hermes', 'skills'), { recursive: true });

  // Regression test: .gemini itself is a Junction pointing to an external directory (e.g., D:\WSL\.gemini)
  const wslGemini = path.join(extraDir, 'wsl-gemini');
  fs.mkdirSync(wslGemini, { recursive: true });
  fs.writeFileSync(path.join(wslGemini, 'settings.json'), '{"ok":true}', 'utf8');
  fs.symlinkSync(wslGemini, path.join(tmpHome, '.gemini'), 'junction');

  const installPs1 = path.join(repoRoot, 'scripts', 'install.ps1');
  const env = { ...process.env, UAS_TEST_HOME: tmpHome };

  execFileSync(
    'powershell.exe',
    [
      '-NoProfile',
      '-ExecutionPolicy', 'Bypass',
      '-File', installPs1,
      '-Scope', 'global',
      '-Target', 'all',
      '-Update',
      '-ExtraSkillDirs', customSkill
    ],
    { env, encoding: 'utf8', stdio: 'pipe' }
  );

  // Assert Canonical Hub junctions & files
  const expectedSkills = fs.readdirSync(path.join(repoRoot, 'skills')).filter((name) =>
    fs.existsSync(path.join(repoRoot, 'skills', name, 'SKILL.md'))
  );
  assert.strictEqual(expectedSkills.length, 19, `Expected 19 universal skills, got ${expectedSkills.length}`);

  for (const name of [...expectedSkills, 'custom-demo']) {
    const linkedSkillMd = path.join(tmpHome, '.agents', 'skills', name, 'SKILL.md');
    assert.ok(fs.existsSync(linkedSkillMd), `Missing linked skill: ${linkedSkillMd}`);
  }

  assert.ok(fs.existsSync(path.join(sourcePlugin, 'plugin.json')), 'Source plugin manifest must survive');
  assert.ok(!fs.existsSync(legacyPlugin), 'Installed skill must be visible outside a plugin boundary');
  const metadataBackup = path.join(tmpHome, '.agents', '.plugin-metadata');
  const [savedPlugin] = fs.readdirSync(metadataBackup);
  assert.strictEqual(fs.readFileSync(path.join(metadataBackup, savedPlugin, 'plugin.json'), 'utf8'),
    '{"name":"legacy-plugin"}', 'Legacy installed metadata must be preserved');
  assert.ok(fs.existsSync(path.join(tmpHome, '.agents', 'rules', 'core-invariants.md')), 'Missing .agents/rules junction');
  const geminiSkillsDir = path.join(tmpHome, '.gemini', 'config', 'skills');
  assert.ok(fs.existsSync(path.join(geminiSkillsDir, 'ship', 'SKILL.md')), 'Missing Antigravity skills junction');
  const skillDirents = fs.readdirSync(geminiSkillsDir, { withFileTypes: true }).filter((d) => !d.name.startsWith('.'));
  assert.strictEqual(skillDirents.length, expectedSkills.length + 1, 'Unexpected skill entry count in Antigravity skills');
  for (const dirent of skillDirents) {
    assert.strictEqual(dirent.isDirectory(), true, `Skill '${dirent.name}' must satisfy DirEntry.isDirectory() for Go/Rust/Node scanners`);
    assert.strictEqual(dirent.isSymbolicLink(), false, `Skill '${dirent.name}' must not be a child ReparsePoint/symlink`);
  }
  assert.ok(fs.lstatSync(path.join(tmpHome, '.gemini')).isSymbolicLink(), '.gemini junction must be preserved');
  assert.ok(fs.existsSync(path.join(wslGemini, 'settings.json')), 'Existing files inside .gemini junction target must be preserved');
  assert.ok(fs.existsSync(path.join(wslGemini, 'AGENTS.md')), 'AGENTS.md must be written into .gemini junction target');
  assert.ok(fs.existsSync(path.join(tmpHome, '.claude', 'skills', 'test', 'SKILL.md')), 'Missing Claude skills junction');
  assert.ok(fs.existsSync(path.join(tmpHome, '.windsurf', 'skills', 'analyze', 'SKILL.md')), 'Missing Windsurf skills junction');
  assert.ok(fs.existsSync(path.join(tmpHome, 'AppData', 'Local', 'hermes', 'skills', 'antigravity_skills', 'ship', 'SKILL.md')), 'Missing Hermes 1-hop skills junction');
  assert.strictEqual(fs.lstatSync(path.join(tmpHome, 'AppData', 'Local', 'hermes', 'skills', 'antigravity_skills')).isSymbolicLink(), true, 'Hermes antigravity_skills must be a direct junction');

  const hubAgents = fs.readFileSync(path.join(tmpHome, '.agents', 'AGENTS.md'), 'utf8');
  const rootAgents = fs.readFileSync(path.join(tmpHome, 'AGENTS.md'), 'utf8');
  const codexAgents = fs.readFileSync(path.join(tmpHome, '.codex', 'AGENTS.md'), 'utf8');
  const claudeMd = fs.readFileSync(path.join(tmpHome, '.claude', 'CLAUDE.md'), 'utf8');

  assert.strictEqual(rootAgents, hubAgents, 'Root AGENTS.md must match ~/.agents/AGENTS.md');
  assert.strictEqual(codexAgents, hubAgents, 'Codex AGENTS.md must match ~/.agents/AGENTS.md');
  assert.ok(claudeMd.includes('@~/.agents/AGENTS.md'), 'CLAUDE.md must @import ~/.agents/AGENTS.md');

  const hermesRules = fs.readFileSync(path.join(tmpHome, '.hermes', 'RULES.md'), 'utf8');
  const hermesSoul = fs.readFileSync(path.join(tmpHome, 'AppData', 'Local', 'hermes', 'SOUL.md'), 'utf8');
  const geminiRules = fs.readFileSync(path.join(wslGemini, 'GEMINI.md'), 'utf8');
  assert.strictEqual(hermesSoul, hermesRules, 'Hermes active SOUL.md must match its adapter rules');
  for (const [client, rules] of [['Codex', codexAgents], ['Hermes', hermesSoul], ['Antigravity', geminiRules]]) {
    assert.match(rules, /Same-Chat Continuation/, `${client} must receive the continuation rule`);
    assert.match(rules, /Visual Formatting/, `${client} must receive visual formatting rules`);
  }
  assert.match(codexAgents, /Clickable File Links/, 'Codex AGENTS.md must include clickable file link discipline');

  // Verify -RulesOnly syncs rules cleanly without pruning existing standalone skills
  execFileSync(
    'powershell.exe',
    [
      '-NoProfile',
      '-ExecutionPolicy', 'Bypass',
      '-File', installPs1,
      '-Scope', 'global',
      '-Target', 'codex',
      '-Update',
      '-RulesOnly'
    ],
    { env, encoding: 'utf8', stdio: 'pipe' }
  );
  assert.ok(fs.existsSync(path.join(tmpHome, '.agents', 'skills', 'custom-demo', 'SKILL.md')), '-RulesOnly must preserve existing standalone skills without pruning');

  // Verify -SkipSkills preserves pre-existing skill contents without overwriting or pruning
  const preservedDir = path.join(tmpHome, '.agents', 'skills', 'preserved-external');
  fs.mkdirSync(preservedDir, { recursive: true });
  const preservedFile = path.join(preservedDir, 'SKILL.md');
  fs.writeFileSync(preservedFile, 'sentinel-content', 'utf8');
  execFileSync(
    'powershell.exe',
    [
      '-NoProfile',
      '-ExecutionPolicy', 'Bypass',
      '-File', installPs1,
      '-Scope', 'global',
      '-Target', 'all',
      '-Update',
      '-SkipSkills', 'preserved-external'
    ],
    { env, encoding: 'utf8', stdio: 'pipe' }
  );
  assert.strictEqual(fs.readFileSync(preservedFile, 'utf8'), 'sentinel-content', '-SkipSkills must preserve skipped skill without overwriting or pruning');

  // Verify cli.cjs forwards --rules-only and --skip-skills cleanly
  const cliJs = path.join(repoRoot, 'scripts', 'cli.cjs');
  execFileSync(
    process.execPath,
    [cliJs, 'install', '--scope', 'global', '--target', 'codex', '--update', '--rules-only', '--skip-skills', 'preserved-external'],
    { env, encoding: 'utf8', stdio: 'pipe' }
  );
  assert.strictEqual(fs.readFileSync(preservedFile, 'utf8'), 'sentinel-content', 'cli.cjs --skip-skills + --rules-only must preserve skipped skill');

  // Verify upgraded telemetry.py --scan
  const telemetryPy = path.join(repoRoot, 'skills', 'tokens', 'scripts', 'telemetry.py');
  const scanOut = execFileSync('python', [telemetryPy, '--scan', repoRoot, '--json'], { encoding: 'utf8' });
  const parsed = JSON.parse(scanOut);
  assert.ok(parsed.file_count > 10 && parsed.estimated_tokens > 1000, 'telemetry.py --scan failed');

  console.log(`[PASS] Installer & Hub test passed (${expectedSkills.length} UAS + 1 standalone skill, zero drift).`);
} finally {
  fs.rmSync(tmpHome, { recursive: true, force: true });
  fs.rmSync(extraDir, { recursive: true, force: true });
}
