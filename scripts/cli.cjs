#!/usr/bin/env node
'use strict';
const { spawnSync } = require('child_process');
const path = require('path');

const args = process.argv.slice(2);
const cmd = args[0] || 'help';
const rest = args.slice(1);
const repoRoot = path.resolve(__dirname, '..');

if (cmd === 'verify') {
  const res = spawnSync(process.execPath, [path.join(__dirname, 'verify.cjs')], { stdio: 'inherit' });
  process.exit(res.status ?? 1);
}

if (cmd === 'install') {
  if (process.platform === 'win32') {
    const psArgs = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(__dirname, 'install.ps1')];
    const extraSkills = [];
    const skipSkills = [];
    for (let i = 0; i < rest.length; i++) {
      const a = rest[i];
      if (a === '--scope' && rest[i + 1]) { psArgs.push('-Scope', rest[++i]); }
      else if (a === '--target' && rest[i + 1]) { psArgs.push('-Target', rest[++i]); }
      else if (a === '--extra-skill' && rest[i + 1]) { extraSkills.push(rest[++i]); }
      else if (a === '--skip-skills' && rest[i + 1]) { skipSkills.push(rest[++i]); }
      else if (a === '--update') { psArgs.push('-Update'); }
      else if (a === '--rules-only') { psArgs.push('-RulesOnly'); }
      else if (a === '--backup') { psArgs.push('-Backup'); }
      else if (a === '--rollback') { psArgs.push('-Rollback'); }
      else if (a === '--dry-run') { psArgs.push('-DryRun'); }
      else {
        console.error(`Unknown install option: ${a}`);
        process.exit(1);
      }
    }
    if (extraSkills.length > 0) {
      psArgs.push('-ExtraSkillDirs', extraSkills.join(','));
    }
    if (skipSkills.length > 0) {
      psArgs.push('-SkipSkills', skipSkills.join(','));
    }
    const res = spawnSync('powershell.exe', psArgs, { cwd: process.cwd(), stdio: 'inherit' });
    process.exit(res.status ?? 1);
  } else {
    const res = spawnSync('bash', [path.join(__dirname, 'install.sh'), ...rest], { cwd: process.cwd(), stdio: 'inherit' });
    process.exit(res.status ?? 1);
  }
}

console.log(`uas-skill CLI (${repoRoot})

Commands:
  uas-skill install [--scope global|project] [--target all|antigravity|codex|claude|cursor|windsurf|hermes|openclaw] [--extra-skill <dir>] [--skip-skills <csv>] [--rules-only] [--update] [--backup] [--rollback] [--dry-run]
  uas-skill verify
`);
