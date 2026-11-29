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
    for (let i = 0; i < rest.length; i++) {
      const a = rest[i];
      if (a === '--scope' && rest[i + 1]) { psArgs.push('-Scope', rest[++i]); }
      else if (a === '--target' && rest[i + 1]) { psArgs.push('-Target', rest[++i]); }
      else if (a === '--extra-skill' && rest[i + 1]) { extraSkills.push(rest[++i]); }
      else if (a === '--update') { psArgs.push('-Update'); }
      else if (a === '--backup') { psArgs.push('-Backup'); }
      else if (a === '--rollback') { psArgs.push('-Rollback'); }
      else if (a === '--dry-run') { psArgs.push('-DryRun'); }
    }
    if (extraSkills.length > 0) {
      psArgs.push('-ExtraSkillDirs', extraSkills.join(','));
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
  uas-skill install [--scope global|project] [--target all|antigravity|codex|claude|cursor|windsurf|hermes|openclaw] [--update] [--backup] [--dry-run]
  uas-skill verify
`);
