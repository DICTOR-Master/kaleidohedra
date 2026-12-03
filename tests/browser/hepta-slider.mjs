// The Heptahedron Slider (DICTO 2026-12-03) and Euclid's roofs, through the real UI on a touch iPad (820×1180): the slider world opened
// from Polyhedraverse's DICTO Heptahedra family and by link; the slider at the four stops and in between (q = 3.5, 4.5, 5.05, 5.5);
// the body's pieces 4 / 8 / 20 at the stops, floor(q) pieces and the gap between; the piece's 7 faces; the 16-piece block at every
// value; Euclid's roofs in the Euclid–Kepler–Pacioli cell world from its View menu and by link, at h = 0, 1/φ, 1 and in between.
// No page errors. Screenshots in $SHOTS (default /tmp/hepta-slider-shots).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-slider-shots';
mkdirSync(SH, { recursive: true });
const P = '#worldheptaSlider-panel', RP = '#worldrooffold-panel';
const b = await chromium.launch();
let checks = 0;
const log = [];
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; log.push(`ok  ${msg}`); };
async function open(page, query) {
  const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto(`${BASE}/index.html?probe${query}`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  return errors;
}
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.tap('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }
const total = (d) => Object.entries(d).filter(([r]) => r !== 'heptaGap').reduce((a, [, x]) => a + x, 0);
const vp = { width: 820, height: 1180 };

// 1. From the DICTO Heptahedra family
{
  const page = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const errors = await open(page, '&site=polyhedraverse');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const card = page.locator('[data-hepta-slider]').first();
  ok(await card.count() === 1, 'family: the Heptahedron Slider card is in the DICTO Heptahedra family');
  const firstKit = await page.evaluate(() => { const s = document.querySelector('[data-section="kits-hepta"] .dim-wizard-grid'); return s?.firstElementChild?.hasAttribute('data-hepta-slider'); });
  ok(firstKit, 'family: the card sits first beside the heptahedra kits');
  await page.screenshot({ path: `${SH}/00-family-card.png` });
  await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  const probe = () => page.evaluate(() => window.__heptaSliderProbe());
  const caption = () => page.locator(`${P} .ch-param-caption`).textContent();
  const slide = async (u) => { await page.locator(`${P} .ch-param-row input`).fill(String(u)); await page.waitForTimeout(700); await page.locator(`${P} .ch-param-row input`).dispatchEvent('change'); await page.waitForTimeout(500); };
  const view = async (v) => { await page.selectOption(`${P} [data-select="part"]`, v); await page.waitForTimeout(700); };
  const faces = (q) => page.evaluate(async (q) => { const g = await import('/src/app/hepta-slider-geometry.js'); const H = g.pieceAt(q); return H.faces.map((f) => f.length).sort().join(','); }, q);
  ok((await probe()).part === 'body', 'opens on Round the centre');
  const STOPS = [[200, 3, 'heptaT', 4, 'tetrahedron, 4 pieces', 'T'], [400, 4, 'heptaO', 8, 'octahedron, 8 pieces', 'O'], [600, 5, 'heptaI', 20, 'icosahedron, 20 pieces (Cleo-Icos)', 'I']];
  for (const [u, q, role, n, words, key] of STOPS) {
    await view('body'); await slide(u);
    const pr = await probe(), cap = await caption();
    ok(pr.param.value === q, `stop ${key}: q = ${q}`);
    ok(pr.drawn[role] === n && total(pr.drawn) === n && !pr.drawn.heptaGap, `stop ${key}: body ${n} pieces, all ${role}, no gap (drawn ${JSON.stringify(pr.drawn)})`);
    ok(cap.includes(words), `stop ${key}: caption "${cap}"`);
    await page.screenshot({ path: `${SH}/stop-${key}-body.png` });
    await view('piece'); const pp = await probe();
    ok(total(pp.drawn) === 1, `stop ${key}: one piece`); ok(await faces(q) === '3,3,3,5,5,5,6', `stop ${key}: the piece has 7 faces (3 triangles, 3 pentagons, 1 hexagon)`);
    await page.screenshot({ path: `${SH}/stop-${key}-piece.png` });
    await view('tiling'); const pt = await probe();
    ok(total(pt.drawn) === 16 && pt.drawn[role] === 8 && pt.drawn[`${role}B`] === 8, `stop ${key}: block 16 pieces (8 + 8 point reflections)`);
    await page.screenshot({ path: `${SH}/stop-${key}-tiling.png` });
  }
  // the regular piece
  await view('body'); await slide(800);
  { const pr = await probe(), cap = await caption();
    ok(Math.abs(pr.param.value - 5.1043) < 1e-4, `regular: q = ${pr.param.value.toFixed(4)}`);
    ok(pr.drawn.heptaN === 5 && pr.drawn.heptaGap === 1, `regular: 5 neutral pieces round the edge and the gap (${JSON.stringify(pr.drawn)})`);
    ok(cap.startsWith('Regular piece (Conway–Torquato)') && cap.includes('θ = 60.00°') && cap.endsWith('gap 7.4°'), `regular: caption "${cap}"`);
    await page.screenshot({ path: `${SH}/stop-regular-body.png` });
    await view('tiling'); ok(total((await probe()).drawn) === 16, 'regular: block 16 pieces');
    await page.screenshot({ path: `${SH}/stop-regular-tiling.png` }); }
  // in between
  for (const [u, n, tag] of [[300, 3, 'q3.50'], [500, 4, 'q4.50'], [700, 5, 'q5.05'], [900, 5, 'q5.45']]) {
    await view('body'); await slide(u);
    const pr = await probe(), cap = await caption();
    ok(pr.param.value !== 3 && pr.param.value !== 4 && pr.param.value !== 5, `${tag}: an in-between value (q = ${pr.param.value.toFixed(3)})`);
    ok(pr.drawn.heptaN === n && pr.drawn.heptaGap === 1, `${tag}: ${n} neutral pieces round the edge + the gap (${JSON.stringify(pr.drawn)})`);
    ok(/does not close/.test(cap), `${tag}: caption "${cap}"`);
    await page.screenshot({ path: `${SH}/between-${tag}-body.png` });
    await view('tiling'); ok(total((await probe()).drawn) === 16, `${tag}: block 16 pieces`);
    await page.screenshot({ path: `${SH}/between-${tag}-tiling.png` });
    await view('piece'); ok(await faces(pr.param.value) === '3,3,3,5,5,5,6', `${tag}: the piece has 7 faces`);
    if (u === 500) await page.screenshot({ path: `${SH}/between-${tag}-piece.png` });
  }
  // pull apart at the icosahedron's stop
  await view('body'); await slide(600);
  await page.locator(`${P} .ch-apart-row input`).fill('400'); await page.waitForTimeout(700);
  await page.screenshot({ path: `${SH}/stop-I-body-apart.png` });
  ok(errors.length === 0, `family route: no page errors (${errors.join(' | ')})`);
  await page.close();
}
// 2. By link
{
  const page = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const errors = await open(page, '&site=polyhedraverse&open=heptaslider:o:tiling');
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1000);
  const pr = await page.evaluate(() => window.__heptaSliderProbe());
  ok(pr.part === 'tiling' && pr.param.value === 4 && pr.drawn.heptaO === 8, `link ?open=heptaslider:o:tiling opens the octahedron's block (${JSON.stringify(pr.drawn)})`);
  ok(errors.length === 0, `link: no page errors (${errors.join(' | ')})`);
  await page.close();
}
// 3. Euclid's roofs
{
  const page = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const errors = await open(page, '&site=kaleidohedra&open=roofFold');
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await page.waitForTimeout(800);
  const opts = await page.locator(`${RP} [data-select="mode"] option`).allTextContents();
  ok(opts.includes("Euclid's roofs"), `roofs: in the View menu (${opts.join(' / ')})`);
  await page.selectOption(`${RP} [data-select="mode"]`, 'roofs'); await page.waitForTimeout(900);
  const probe = () => page.evaluate(() => window.__roofFoldProbe());
  const cap = () => page.locator(`${RP} .rf-roof-caption`).textContent();
  const slide = async (u) => { await page.locator(`${RP} .rf-roof-row input`).fill(String(u)); await page.waitForTimeout(800); };
  ok(!(await page.locator(`${RP} [data-select="piece"]`).isVisible()), 'roofs: the build\'s Piece menu hides');
  for (const [u, stop, words, tag] of [[0, 'cube', 'cube', 'h0-cube'], [500, 'dodeca', 'dodecahedron (Euclid, Elements XIII.17)', 'h0.618-dodecahedron'], [1000, 'rhombic', 'rhombic dodecahedron (Kepler)', 'h1-rhombic'], [250, null, null, 'h0.309-between']]) {
    await slide(u);
    const pr = await probe(), c = await cap();
    ok(pr.roofs && pr.roofs.stop === stop && pr.roofs.roofs === 6 && pr.roofs.roofFaces === 24 && pr.roofs.cubeFaces === 6, `roofs ${tag}: 6 roofs on the cube (${JSON.stringify(pr.roofs)})`);
    ok(words ? c.endsWith(words) : !c.includes('·'), `roofs ${tag}: caption "${c}"`);
    await page.screenshot({ path: `${SH}/roofs-${tag}.png` });
  }
  await page.selectOption(`${RP} [data-select="mode"]`, 'built'); await page.waitForTimeout(600);
  ok((await probe()).roofs === null && await page.locator(`${RP} [data-select="piece"]`).isVisible(), 'roofs: back to As built, the build\'s controls return');
  ok(errors.length === 0, `roofs: no page errors (${errors.join(' | ')})`);
  await page.close();
  const p2 = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const e2 = await open(p2, '&site=kaleidohedra&open=roofFold:roofs');
  await p2.waitForTimeout(1500); await keep(p2); await p2.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await p2.waitForTimeout(600);
  ok((await p2.evaluate(() => window.__roofFoldProbe())).mode === 'roofs', 'roofs: ?open=roofFold:roofs opens the view');
  ok(e2.length === 0, `roofs link: no page errors (${e2.join(' | ')})`);
  await p2.close();
}
await b.close();
console.log(log.join('\n'));
console.log(`hepta-slider: ${checks} checks passed`);
