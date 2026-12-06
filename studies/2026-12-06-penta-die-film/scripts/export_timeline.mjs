// The Penta-die film's event timeline, for its score: every piece's landing time (film seconds), kind, copy or flip, passage, shell,
// and the reversal (lift-off and landing again), with the piece's place on screen at that moment (for stereo placement).
// Taken from the music study's scripts/export_schedule.mjs (studies/2026-12-06-penta-die-music) and extended for v4, whose delivered film
// is a loop: the forward film (0..T_END) followed by its frames in reverse. Each forward event at film time t also happens in the
// backward half at t' = (2N - 1)/30 - t (N = forward frames), with type + 10 (10: the piece leaves where it landed, 11: it comes back
// where it had lifted off, 12: it leaves where it had landed again).
// It RUNS the film's own code (read only): the timeline, helpers, schedule and camera sections of page/film.js are cut out by their
// section markers and executed with three.js's core classes and the film's data.json, so the random waves, the reversal and the
// camera are exactly the film's. Nothing in the film study is changed. With Claude (Anthropic).
// Usage: node export_schedule.mjs <film.js> <data.json> <three.core.js> <out.json> [shellflips 1|0]
import { readFileSync, writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
const [filmPath, dataPath, threePath, outPath, sf = '1'] = process.argv.slice(2);
const THREE = await import(pathToFileURL(threePath).href);
const src = readFileSync(filmPath, 'utf8'), DATA = JSON.parse(readFileSync(dataPath, 'utf8'));
const seg = (a, b) => { const i = src.indexOf(a), j = src.indexOf(b, i); if (i < 0 || j < 0) throw new Error(`marker not found: ${a} .. ${b}`); return src.slice(i, j); };
const tEnd = +src.match(/export const FPS = 30, T_END = ([\d.]+)/)[1];
const FETCH = "await (await fetch('./data.json')).json()";
if (!src.includes(FETCH)) throw new Error('data.json fetch line not found');
const code = [
  `const W = 1920, H = 1080, SHELL_FLIPS = ${sf === '1'};`, `const FPS = 30, T_END = ${tEnd};`,
  seg('// ---------- timeline', '// ---------- scene'),
  (() => { const x = seg('// ---------- pieces and their schedule', 'shellRadius.push(reach('); return x + src.slice(src.indexOf('shellRadius.push(reach(', src.indexOf(x)), src.indexOf('\n', src.indexOf('shellRadius.push(reach(', src.indexOf(x)))); })().replace(FETCH, 'DATA'),   // up to the passages' reach (the camera needs it)
  'const group = new THREE.Group(); group.quaternion.setFromUnitVectors(u0, new THREE.Vector3(0, 0, 1)); group.updateMatrixWorld();',
  'const camera = new THREE.PerspectiveCamera(35, W / H, 0.05, 1000);',
  seg('// ---------- camera', '// ---------- one frame'),
  'return { items, story, P, REV, TURNS, placeCamera, camera, group, tanHalf };',
].join('\n');
const AsyncFunction = Object.getPrototypeOf(async function () {}).constructor;
const F = await new AsyncFunction('THREE', 'DATA', code)(THREE, DATA);
const { items, story, P, REV, TURNS, placeCamera, camera, group, tanHalf } = F;
const SHELL_FLIPS = sf === '1';

// passages by position in the film's item list (the order film.js adds them), checked against the flips' growth marker s0
const tags = []; // [passage, shell, role]
const push = (n, passage, shell, roles) => { for (let i = 0; i < n; i++) roles.forEach((r) => tags.push([passage, shell, r])); };
push(1, 'first', 0, ['copy']); push(4, 'ring', 0, ['copy']); push(355, 'body', 0, ['copy']); push(360, 'flips', 0, ['flip']);
P.shells.forEach((_, si) => { const n = si + 1; push((360 * (n + 1) * (n + 2)) / 2, `shell${n}`, n, SHELL_FLIPS ? ['copy', 'flip'] : ['copy']); });
if (P.cap) push(360 * 15, 'cap', 4, ['copy']);
if (tags.length !== items.length) throw new Error(`item count ${items.length} != expected ${tags.length}`);
items.forEach((it, i) => { if ((it.s0 > 0) !== (tags[i][2] === 'flip')) throw new Error(`role check failed at item ${i}`); });

// story time -> film time: forward s; in the reversal window the film runs story back (lift-off) then forward again
const a = REV.t0, b = a + REV.back, c = b + REV.hold, d = c + REV.fwd, low = a - REV.back * REV.speed;
const filmTimes = (s) => {
  if (s < low) return [[s, 'strike']];
  if (s < a) return [[s, 'strike'], [a + (a - s) / REV.speed, 'lift'], [c + (s - low) / REV.speed, 'restrike']];
  return [[s + (d - a), 'strike']];
};
const KINDS = Object.keys(DATA.shapes), ROLE = { copy: 0, flip: 1 }, TYPE = { strike: 0, lift: 1, restrike: 2 };
const PASS = ['first', 'ring', 'body', 'flips', 'shell1', 'shell2', 'shell3', 'cap'];
const events = []; let worstStory = 0;
const V = new THREE.Vector3(), aspect = 1920 / 1080;
items.forEach((it, i) => {
  for (const [t, type] of filmTimes(it.t1)) {
    worstStory = Math.max(worstStory, Math.abs(story(t) - it.t1));
    placeCamera(Math.round(t * 30)); camera.updateMatrixWorld();
    V.copy(it.p).applyQuaternion(group.quaternion).applyMatrix4(camera.matrixWorldInverse);
    const x = V.x / (-V.z * tanHalf * aspect), y = V.y / (-V.z * tanHalf);   // screen position (-1..1 inside the frame)
    events.push([+t.toFixed(5), KINDS.indexOf(it.kind), ROLE[tags[i][2]], PASS.indexOf(tags[i][0]), tags[i][1], TYPE[type], +x.toFixed(4), +y.toFixed(4), +it.p.length().toFixed(4)]);
  }
});
const NFWD = Math.round(tEnd * 30), forward = events.length;
for (let i = 0; i < forward; i++) { const e = events[i]; events.push([+((2 * NFWD - 1) / 30 - e[0]).toFixed(5), ...e.slice(1, 5), e[5] + 10, ...e.slice(6)]); }
events.sort((p, q) => p[0] - q[0]);
// summary for checking against the film's README passage table
const lines = [];
for (const ps of PASS) {
  const E = events.filter((e) => PASS[e[3]] === ps && e[5] === 0);   // forward first landings if (!E.length) continue;
  lines.push(`${ps.padEnd(7)} ${String(E.length).padStart(5)} first landings, film ${E[0][0].toFixed(2)}-${E.at(-1)[0].toFixed(2)} s` +
    ` (copies ${E.filter((e) => e[2] === 0).length}, flips ${E.filter((e) => e[2] === 1).length})`);
}
const lifts = events.filter((e) => e[5] === 1), s3 = items.filter((_, i) => tags[i][0] === 'shell3').length;
lines.push(`reversal: ${lifts.length} pieces lift off at film ${lifts[0]?.[0].toFixed(2)}-${lifts.at(-1)?.[0].toFixed(2)} s` +
  ` (${(100 * lifts.filter((e) => PASS[e[3]] === 'shell3').length / s3).toFixed(1)}% of shell 3's ${s3}), all land again by ${events.filter((e) => e[5] === 2).at(-1)?.[0].toFixed(2)} s`);
lines.push(`loop: forward ${tEnd} s (${NFWD} frames) then reversed, ${2 * NFWD} frames = ${(2 * NFWD) / 30} s; backward events ${events.length - forward} (types 10-12), last at ${events.at(-1)[0].toFixed(2)} s`);
lines.push(`pieces ${items.length}, events ${events.length}, forward film end ${tEnd} s; story(film time) reproduces every landing to ${worstStory.toExponential(1)} s`);
console.log(lines.join('\n'));
writeFileSync(outPath, JSON.stringify({
  film: filmPath.split('/').at(-1), T_END: tEnd, loop: { forward_frames: NFWD, total_frames: 2 * NFWD, total_s: (2 * NFWD) / 30, backward: 'frames in reverse: forward event at t also at (2N-1)/30 - t, type + 10' }, FPS: 30, shellFlips: SHELL_FLIPS, REV, passages: P, turns: TURNS, kinds: KINDS,
  columns: ['t', 'kind', 'role 0 copy 1 flip', 'passage ' + PASS.join('/'), 'shell', 'type 0 strike 1 lift 2 restrike; backward half 10 leaves (strike reversed) 11 returns (lift reversed) 12 leaves (restrike reversed)', 'screen x', 'screen y', 'radius'],
  summary: lines, events,
}));
console.log(worstStory < 1e-6 ? 'FINAL ok' : 'FINAL FAIL (story mapping)');
