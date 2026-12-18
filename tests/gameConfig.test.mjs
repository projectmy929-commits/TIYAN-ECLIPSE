import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const html = await readFile(new URL('../index.html', import.meta.url), 'utf8');
const guardianModule = await readFile(new URL('../guardianStateMachine.js', import.meta.url), 'utf8');

test('Hangar exposes all four documented upgrade types', () => {
  for (const id of ['shield', 'boost', 'magnet', 'laser']) {
    assert.ok(html.includes("['" + id + "'"), 'Missing shop upgrade: ' + id);
  }
});

test('Laser upgrade level contributes to projectile damage', () => {
  assert.ok(html.includes('beam.userData.damage=9+save.upgrades.laser*4'));
});

test('Campaign retains four Guardian checkpoints in the Guardian module', () => {
  for (const sector of ['5', '10', '15', '20']) {
    assert.match(guardianModule, new RegExp('(?:^|\\n)\\s*' + sector + '\\s*:\\s*\\{'));
  }
});

test('Pilot reference is initialized before the animation loop can use it', () => {
  assert.ok(html.includes('g.userData.pilot=p'));
  assert.ok(html.includes('ship=makeShip();pilot=ship.userData.pilot||null;clock=new THREE.Clock()'));
  assert.ok(html.includes('if(pilot)pilot.rotation.z='));
  assert.ok(!html.includes('init3D();pilot=ship.children.find'));
});
