// Dual-Pair Cycles (paper #91, DICTO 2026-11-03) through the real UI, touch on phone (390×844) and iPad (landscape 1180×820, as the
// mock-up), mouse on the desktop (1280×800). The 3D+ wizard lists the world in Polyhedraverse's block; ?open=dualcycles:CO opens the
// sweep on Icosaxes; the slider's stations are evenly spaced, a drag near one lands on it; cut / wrap changes the station names (the
// cuboctahedron becomes the rhombic dodecahedron); the pair buttons switch pairs (short names on the phone); the ∞ player plays the
// sweep; the nested cycle opens D·I's polar Dharma cycle on OG with its touching links and gaps, the OG chooser and its film; the 4D
// slice switches honeycomb with the side (hidden for D·I); ✂ Golden Cut links to the world. No console errors.
// Screenshots in $SHOTS (default /tmp/dpc-shots): <dev>-<n>-<what>.png.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/dpc-shots';
mkdirSync(SH, { recursive: true });
const DEVICES = {
  phone: { viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true, deviceScaleFactor: 2 },
  ipad: { viewport: { width: 1180, height: 820 }, hasTouch: true, isMobile: true, deviceScaleFactor: 2 },
  desktop: { viewport: { width: 1280, height: 800 } },
};
const P = '#worlddualcycles-panel';
const b = await chromium.launch();
let checks = 0;
const ok = (c, msg) => { assert.ok(c, msg); checks++; };
for (const [dev, opts] of Object.entries(DEVICES)) {
  const ctx = await b.newContext(opts), page = await ctx.newPage(), errors = [], touch = !!opts.hasTouch;
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('console', (m) => { if (m.type() === 'error' && !/favicon|Failed to load resource/.test(m.text())) errors.push(m.text()); });
  const press = async (sel) => { await page.locator(sel).first().scrollIntoViewIfNeeded(); return touch ? page.tap(sel) : page.click(sel); };
  const probe = () => page.evaluate(() => window.__dualCyclesProbe());
  let shot = 0;
  const snap = async (what) => { await page.waitForTimeout(700); await page.screenshot({ path: `${SH}/${dev}-${String(++shot).padStart(2, '0')}-${what}.png` }); };
  const enter = async (q) => {
    await page.goto(`${BASE}/index.html?probe&site=polyhedraverse${q}`);
    await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 10000 }).then(() => page.keyboard.press('Enter')).catch(() => {});
  };

  // ---- the wizard's Studies and tools shelf (28 Dec: the books menu replaced the 3D+ list): the world's row opens it ----
  await enter('');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 30000 });
  const row = page.locator('[data-action="tool:dualCycles"]');
  ok(await row.count() === 1, `${dev}: the wizard lists Dual-Pair Cycles once`);
  ok(await row.getAttribute('data-app') === 'polyhedraverse', `${dev}: opens in Polyhedraverse`);
  await press('.bm-book[data-book="tools"] > .bm-head'); await page.waitForTimeout(500);
  if (!(await row.isVisible())) { await press('.bm-item[data-item="dualCycles"]'); await page.waitForTimeout(500); }
  await row.scrollIntoViewIfNeeded();
  await (touch ? row.tap() : row.click());
  await page.waitForSelector(`${P}.visible`, { timeout: 20000 }); await page.waitForTimeout(1200);
  ok((await page.textContent('#hud-world-title'))?.includes('Dual-Pair Cycles'), `${dev}: the title`);

  // ---- ?open=dualcycles:CO: the sweep, opening on its saved station (Icosaxes in the preset) ----
  await page.evaluate(() => { for (const k of Object.keys(localStorage)) if (/dualcycles/.test(k)) localStorage.removeItem(k); });
  await enter('&open=dualcycles:CO:sweep');
  await page.waitForSelector(`${P}.visible`, { timeout: 30000 }); await page.waitForTimeout(1500);
  let p = await probe();
  ok(p.pair === 'CO' && p.view === 'sweep' && p.mode === 'cut', `${dev}: C·O sweep, cut`);
  ok(p.station === 'Gs' && p.corners === 24 && p.faces === 14 && Math.abs(p.mu - 1.6180339887) < 1e-9, `${dev}: Icosaxes at μ = φ (${JSON.stringify(p)})`);
  const name = await page.textContent(`${P} [data-dpc-name]`);
  ok(name === 'Icosaxes' && await page.locator(`${P} [data-dpc-name].gold`).count() === 1, `${dev}: the gold heading ${name}`);
  ok((await page.textContent(`${P} [data-dpc-cap]`)).includes('φ = (1 + √5)/2'), `${dev}: the exact μ in the numbers line`);
  ok(await page.locator(`${P} .dpc-tick`).count() === 9 && await page.locator(`${P} .dpc-tick.gold`).count() === 4, `${dev}: nine ticks, four gold`);
  // evenly spaced ticks
  const xs = await page.$$eval(`${P} .dpc-tick`, (els) => els.map((e) => e.getBoundingClientRect().left));
  const gaps = xs.slice(1).map((x, i) => x - xs[i]);
  ok(Math.max(...gaps) - Math.min(...gaps) < 1.5, `${dev}: the stations evenly spaced (${gaps.map((g) => g.toFixed(1))})`);
  // names above the ticks on the wider screens, none on the phone
  const labelsShown = await page.locator(`${P} .dpc-labels`).isVisible();
  ok(dev === 'phone' ? !labelsShown : labelsShown, `${dev}: station names ${dev === 'phone' ? 'hidden (ticks only)' : 'above the ticks'}`);
  if (labelsShown) {
    const boxes = await page.$$eval(`${P} .dpc-label`, (els) => els.map((e) => { const r = e.getBoundingClientRect(); return [r.left, r.right, r.top]; }));
    const clash = boxes.some((a, i) => boxes.some((c, j) => j > i && Math.abs(a[2] - c[2]) < 2 && a[0] < c[1] && c[0] < a[1]));
    ok(!clash, `${dev}: the names do not overlap`);
  }
  // the slider is the full width of the panel (long), its thumb a big target
  const sl = await page.locator(`${P} [data-dpc-s]`).boundingBox(), pan = await page.locator(P).boundingBox();
  ok(sl.width > (dev === 'phone' ? 0.85 : 0.6) * pan.width && sl.height >= 44, `${dev}: a long, tall slider (${sl.width.toFixed(0)} of ${pan.width.toFixed(0)}, h ${sl.height})`);
  await snap('co-sweep-icosaxes');

  // a drag near a station lands on it: the Greater Golden Cut Cube (station 5)
  await page.locator(`${P} [data-dpc-s]`).fill('5.05');
  p = await probe();
  ok(p.station === 'G' && Math.abs(p.mu - 2.3041135360) < 1e-9, `${dev}: snapped to the Greater Golden Cut Cube (${p.s})`);
  ok((await page.textContent(`${P} [data-dpc-name]`)) === 'Greater Golden Cut Cube', `${dev}: its name`);
  await snap('co-sweep-ggcc');
  // between stations: free, not snapped
  await page.locator(`${P} [data-dpc-s]`).fill('4.5');
  p = await probe();
  ok(p.station === null && p.s === 4.5, `${dev}: free between stations`);
  // cut / wrap: the cuboctahedron becomes the rhombic dodecahedron
  await page.locator(`${P} [data-dpc-s]`).fill('4');
  ok((await page.textContent(`${P} [data-dpc-name]`)) === 'Cuboctahedron', `${dev}: cut at μ = 2`);
  await press(`${P} [data-dpc-mode="wrap"]`); await page.waitForTimeout(400);
  p = await probe();
  ok(p.mode === 'wrap' && p.corners === 14 && p.faces === 12, `${dev}: wrap at μ = 2 is the RD`);
  ok((await page.textContent(`${P} [data-dpc-name]`)) === 'Rhombic dodecahedron', `${dev}: the name follows the toggle`);
  if (labelsShown) ok((await page.textContent(`${P} .dpc-label[data-dpc-goto="4"]`)) === 'Rhombic dodecahedron', `${dev}: the tick's name follows too`);
  await snap('co-wrap-rd');
  await press(`${P} [data-dpc-mode="cut"]`);

  // ---- the pairs: D·I·C·T·O order, short names on the phone, no arrows ----
  const pairText = await page.$$eval(`${P} [data-dpc-pair]`, (els) => els.map((e) => e.innerText.trim()));
  ok(JSON.stringify(pairText) === JSON.stringify(dev === 'phone' ? ['Dodeca–Icosa', 'Cube–Octa', 'Tetra'] : ['Dodecahedron–Icosahedron', 'Cube–Octahedron', 'Tetrahedron']), `${dev}: pair buttons ${pairText}`);
  ok(!(await page.textContent(P)).match(/[◀▶←→⇄]/), `${dev}: no arrows in the panel's words`);
  await press(`${P} [data-dpc-pair="DI"]`); await page.waitForTimeout(400);
  await page.locator(`${P} [data-dpc-s]`).fill('1');
  p = await probe();
  ok(p.pair === 'DI' && p.station === 'Ls' && p.corners === 60 && Math.abs(p.mu - Math.sqrt(5)) < 1e-9, `${dev}: D·I at the Lesser Golden Cut Icosahedron, μ = √5`);
  ok((await page.textContent(`${P} [data-dpc-name]`)) === 'Lesser Golden Cut Icosahedron', `${dev}: its name`);
  ok(!(await page.locator(`${P} [data-dpc-view="slice"]`).isVisible()), `${dev}: no 4D slice for D·I (hidden, not greyed)`);
  await snap('di-sweep-lgci');
  // the ∞ player plays the sweep station to station
  await press(`${P} .inf-lobe[data-inf="unwrap"]`); await page.waitForTimeout(2600);
  p = await probe();
  ok(p.film.on && p.s > 1, `${dev}: the ∞ player moves the sweep (${p.s.toFixed(2)})`);
  await press(`${P} [data-inf-pause]`); await page.waitForTimeout(200);
  ok((await probe()).film.dir === 0, `${dev}: paused`);

  // ---- the nested cycle: D·I's polar Dharma cycle, on OG ----
  await press(`${P} [data-dpc-view="cycle"]`); await page.waitForTimeout(1200);
  p = await probe();
  ok(p.view === 'cycle' && p.cycle === 'dharma' && p.current === 'Q:og' && p.n === 6, `${dev}: the polar Dharma cycle on OG (${JSON.stringify(p)})`);
  ok(JSON.stringify(p.touches) === JSON.stringify([false, true, true, true, true, false]), `${dev}: four touching links, two gaps`);
  ok(Math.abs(p.closure - (2 + Math.sqrt(5))) < 1e-9, `${dev}: closes at φ³`);
  ok(await page.locator(`${P} .dpc-dot`).count() === 7 && await page.locator(`${P} .dpc-dot.now`).count() === 1, `${dev}: the station strip, the current one gold`);
  ok((await page.textContent(`${P} [data-dpc-strip]`)).includes('φ³'), `${dev}: the closing factor on the strip`);
  ok(await page.locator(`${P} [data-dpc-chips] button`).count() === 2 && !(await page.locator(`${P} [data-dpc-modes]`).isVisible()), `${dev}: the cycle chips; cut / wrap hidden`);
  ok(await page.locator(`${P} [data-dpc-og]`).count() === 3, `${dev}: OG and the Lesser / Greater Golden OG`);
  const inset = await page.locator('.dpc-inset-og').isVisible();
  ok(dev === 'phone' ? !inset : inset, `${dev}: the Golden OG inset ${dev === 'phone' ? 'hidden on the phone' : 'shown'}`);
  await snap('di-cycle-og');
  await press(`${P} [data-dpc-og="lesser"]`); await page.waitForTimeout(600);
  p = await probe();
  ok(p.og === 'lesser' && p.current === 'Q:lesser', `${dev}: the Lesser Golden OG in the cycle`);
  await snap('di-cycle-lesser-og');
  await press(`${P} [data-dpc-og="og"]`);
  // the film zooms into the turn (Unwrap: inwards)
  const z0 = (await probe()).zoom;
  await press(`${P} .inf-lobe[data-inf="unwrap"]`); await page.waitForTimeout(3000);
  p = await probe();
  ok(p.film.on && p.g < 2 && p.zoom > z0, `${dev}: the film zooms in (g ${p.g.toFixed(2)}, zoom ${z0.toFixed(3)} → ${p.zoom.toFixed(3)})`);
  await press(`${P} [data-inf-pause]`);
  await snap('di-cycle-film');
  // tapping a station on the strip goes there
  await press(`${P} .dpc-dot[data-dpc-station="4"]`); await page.waitForTimeout(500);
  ok((await probe()).current === 'H:P', `${dev}: the strip's icosahedron`);
  await press(`${P} [data-dpc-cycle="golden"]`); await page.waitForTimeout(800);
  p = await probe();
  ok(p.cycle === 'golden' && p.touches.every(Boolean) && Math.abs(p.closure - (1 + Math.sqrt(5)) / 2) < 1e-9, `${dev}: the D·I golden cycle closes at φ, every link touching`);
  ok(!(await page.locator(`${P} [data-dpc-ogs]`).isVisible()), `${dev}: the OG chooser only on the Dharma cycle`);

  // ---- C·O's cycles and the 4D slice ----
  await press(`${P} [data-dpc-pair="CO"]`); await page.waitForTimeout(800);
  p = await probe();
  ok(p.cycle === 'rdto' && Math.abs(p.closure - 2) < 1e-9 && p.n === 3, `${dev}: cube ⊂ RD ⊂ 2 TO ⊂ 2 cube closes at 2`);
  await snap('co-cycle-rdto');
  await press(`${P} [data-dpc-view="slice"]`); await page.waitForTimeout(1200);
  p = await probe();
  ok(p.view === 'slice' && p.honeycomb === 'rectTess' && Math.abs(p.mu - 2.3041135360) < 1e-9, `${dev}: the cube side's rectified tesseractic honeycomb at the Greater Golden Cut Cube (${JSON.stringify(p)})`);
  ok(await page.locator('.dpc-diagram').isVisible() && await page.locator('.dpc-diagram polygon').count() > 6, `${dev}: the diagram of where the slice sits`);
  await snap('co-slice-ggcc');
  await page.locator(`${P} [data-dpc-s]`).fill('3');
  p = await probe();
  ok(p.honeycomb === 'cell24' && Math.abs(p.h - 1 / ((1 + Math.sqrt(5)) / 2) ** 2) < 1e-9, `${dev}: the octahedron side switches to the 24-cell honeycomb, Icosaxes + Unborn Axes at h = 1/φ²`);
  ok((await page.textContent(`${P} [data-dpc-name]`)) === 'Icosaxes + Unborn Axes', `${dev}: its name`);
  await snap('co-slice-icosaxes');
  await press(`${P} [data-dpc-pair="TT"]`); await page.waitForTimeout(1200);
  p = await probe();
  ok(p.view === 'slice' && p.honeycomb === 'tess' && p.tiles > 10, `${dev}: T·T's tesseractic honeycomb`);
  await snap('tt-slice');
  await press(`${P} [data-dpc-view="cycle"]`); await page.waitForTimeout(800);
  p = await probe();
  ok(p.cycle === 'golden' && Math.abs(p.closure - (9 + 4 * Math.sqrt(5))) < 1e-9, `${dev}: T·T's golden cycle closes at φ⁶`);
  await snap('tt-cycle');

  // ---- ✂ Golden Cut links to the world ----
  if (dev !== 'desktop') {
    await enter('&open=goldencut:CUBE');
    await page.waitForSelector('[data-gcut-dpc]', { timeout: 30000 }); await page.waitForTimeout(800);
    await press('[data-gcut-dpc]');
    await page.waitForSelector(`${P}.visible`, { timeout: 20000 }); await page.waitForTimeout(1000);
    ok((await probe()).pair === 'CO', `${dev}: from the cube's Golden Cut to C·O`);
  }
  ok(!errors.length, `${dev}: no console errors: ${errors.join(' | ')}`);
  console.log(dev, 'ok');
  await ctx.close();
}
await b.close();
console.log(`dual-cycles: ${checks} checks passed`);
