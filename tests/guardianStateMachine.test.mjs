import test from 'node:test';
import assert from 'node:assert/strict';
import { Guardian, GuardianState } from '../guardianStateMachine.js';

test('Guardian waits while outside combat range', () => {
  const guardian = new Guardian({ hp: 100, pattern: 'volley' });
  guardian.update(1, false);
  assert.equal(guardian.state, GuardianState.IDLE);
});

test('Guardian telegraphs and fires only once per attack cycle', () => {
  let attacks = 0;
  const guardian = new Guardian({ hp: 100, pattern: 'volley' }, {
    onAttack: () => attacks++
  });
  guardian.update(0.4, true);
  assert.equal(attacks, 0);
  guardian.update(0.4, true);
  guardian.update(0.5, true);
  assert.equal(attacks, 1);
});

test('Cooldown exposes the 1.5x weakness window', () => {
  const guardian = new Guardian({ hp: 100, pattern: 'ring' });
  guardian.update(0.8, true);
  guardian.update(1.1, true);
  guardian.update(0.8, true);
  assert.equal(guardian.state, GuardianState.COOLDOWN);
  assert.equal(guardian.takeDamage(10), 15);
  assert.equal(guardian.hp, 85);
});

test('Defeated Guardian cannot attack or take more damage', () => {
  const guardian = new Guardian({ hp: 12, pattern: 'prime' });
  guardian.takeDamage(12);
  assert.equal(guardian.state, GuardianState.DEFEATED);
  assert.equal(guardian.takeDamage(10), 0);
  guardian.update(10, true);
  assert.equal(guardian.hp, 0);
});

test('Invalid damage is ignored', () => {
  const guardian = new Guardian({ hp: 50, pattern: 'target' });
  assert.equal(guardian.takeDamage(0), 0);
  assert.equal(guardian.takeDamage(Number.NaN), 0);
  assert.equal(guardian.hp, 50);
});
