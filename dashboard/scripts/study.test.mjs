import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

const study = JSON.parse(readFileSync(new URL('../public/study.json', import.meta.url)));
const { hours, stations, series, results, reference } = study;
const mean = values => values.reduce((sum, value) => sum + value, 0) / values.length;

test('hourly UTC index and station data have complete, unique keys', () => {
  assert.equal(stations.length, 13);
  assert.equal(new Set(stations.map(s => s.id)).size, 13);
  assert.equal(hours.length, 720);
  assert.equal(hours[0], '2025-11-12T18:00:00Z');
  assert.equal(hours.at(-1), '2025-12-12T17:00:00Z');
  for (let i = 1; i < hours.length; i++) {
    assert.equal(Date.parse(hours[i]) - Date.parse(hours[i - 1]), 3600_000);
  }
  assert.equal(results.length, 26);
  assert.equal(reference.length, 26);
  for (const station of stations) {
    for (const variable of ['temperature', 'wind']) {
      const rows = series[station.id][variable];
      assert.equal(rows.length, hours.length);
      assert.ok(rows.every(row => row.length === 3 && row.every(value => value === null || Number.isFinite(value))));
      for (const index of [1, 2]) {
        assert.equal(rows.filter(row => row[index] === null).length, 6);
      }
    }
  }
});

test('dashboard metrics match complete triplets and thesis MAE / RMSE to reported precision', () => {
  for (const r of results) {
    const reported = reference.find(x => x.id === r.id && x.variable === r.variable);
    const rows = series[r.id][r.variable].filter(row => row.every(value => value !== null));
    assert.equal(r.n, rows.length);
    for (const [provider, index] of [['smhi', 1], ['yr', 2]]) {
      const errors = rows.map(row => row[index] - row[0]);
      const values = {
        Bias: mean(errors), MAE: mean(errors.map(Math.abs)),
        RMSE: Math.sqrt(mean(errors.map(e => e ** 2))),
        Hit: 100 * mean(errors.map(e => Number(Math.abs(e) <= 2 + 1e-12))),
      };
      for (const [metric, value] of Object.entries(values)) {
        assert.ok(Math.abs(r[provider + metric] - value) < 1e-9);
      }
      for (const metric of ['MAE', 'RMSE']) {
        const key = provider + metric;
        assert.ok(Math.abs(r[key] - reported[key]) <= .0005, `${r.id} ${r.variable} ${key}`);
      }
    }
    assert.ok(Math.abs(r.smhiMAE - r.yrMAE - r.delta) < 1e-9);
    assert.ok(r.mde > 0 && [r.p1, r.p2].every(p => p > 0 && p <= 1));
  }
});
