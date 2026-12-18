import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const html = await readFile(new URL('../index.html', import.meta.url), 'utf8');
const guardianModule = await readFile(new URL('../guardianStateMachine.js', import.meta.url), 'utf8');

test('Hangar exposes all four documented upgrade types', () => {
  for (const id of ['shield', 'boost', 'magnet', 'laser']) {
    assert.match(html, new RegExp("\\['" + id + "'"), 'Missing shop upgrade: ' + id);
  }
});

test('Laser upgrade level contributes to projectile damage', () => {
  assert.match(html, /beam\\.userData\\.damage\\s*=\\s*9\\s*\\+\\s*save\\.upgrades\\.laser\\s*\\*\\s*4/);
});

test('Campaign retains four Guardian checkpoints in the Guardian module', () => {
  for (const sector of ['5', '10', '15', '20']) {
    assert.match(guardianModule, new RegExp('(?:^|\\n)\\s*' + sector + '\\s*:\\s*\\{'));
  }
});
