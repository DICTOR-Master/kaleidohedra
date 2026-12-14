// Heptahedra Networks (#136; DICTO 2026-12-15), through the real UI: opened from Polyhedraverse's Heptahedra family (touch, iPad
// 820×1180) and by link (?open=heptanet, :seams, :twin, :families, :sixd). The theorem switch (four theorems). Theorem 1 Seams: the five
// parents with the counts of Table 1, both line styles and the key; Across a wall with the stepper, a seam and a continuing wall of the
// cube. Theorems 2, 2b: the slider and its snap points, walls continuing 30 / 0 / 0 (t = 1, φ, 1.3) and 24 / 0 / 36 (s = 1, 3/2, 2).
// Theorem 3 Families: the examples (convex or not, with volumes), a real tap choosing a piece. Theorem 5 Six dimensions: the four steps,
// the wall stepper, Pull apart. Edges ≥ 1.5 px; the panel on a phone (390×844) and a desktop (1440×900). No page errors. Screenshots in
// $SHOTS (default /tmp/hepta-networks-shots).
// A protected preview: set VERCEL_OIDC_TOKEN (e.g. through `vercel env run`) and it is sent as the trusted-source header.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-networks-shots';
const headers = process.env.VERCEL_OIDC_TOKEN ? { 'x-vercel-trusted-oidc-idp-token': process.env.VERCEL_OIDC_TOKEN } : {};
mkdirSync(SH, { recursive: true });
const P = '#worldheptaNetworks-panel';
const b = await chromium.launch();
let checks = 0;
const log = [];
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; log.push(`ok  ${msg}`); };
async function newPage(viewport, touch) {
  const ctx = await b.newContext({ viewport, hasTouch: touch, isMobile: touch, extraHTTPHeaders: headers });
  return ctx.newPage();
}
async function open(page, query) {
  const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto(`${BASE}/index.html?probe${query}`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  return errors;
}
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }
const probe = (page) => page.evaluate(() => window.__heptaNetworksProbe());
const shot = (page, name) => page.screenshot({ path: `${SH}/${name}.png` });
// what each step draws: convex pieces by kind
const DRAWN = {
  cone: { tan: 1, glass: 1, guide: 1 },
  wall: { tan: 2, slate: 1 },
  centre: { tan: 19, slate: 1 },
  volume: { tan: 1, glass: 1, slate: 1 },
};
const same = (a, e) => Object.keys(a).length === Object.keys(e).length && Object.entries(e).every(([k, n]) => a[k] === n);

const TABLE1 = { tetra: [6, 0], octa: [12, 0], cube: [36, 12], ico: [30, 30], dodeca: [90, 90] };
// 1. From the Heptahedra family, by touch
{
  const page = await newPage({ width: 820, height: 1180 }, true);
  const errors = await open(page, '&site=polyhedraverse');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const card = page.locator('[data-hepta-networks]').first();
  ok(await card.count() === 1, 'family: the Heptahedra Networks card is in the Heptahedra family');
  ok(await page.evaluate(() => document.querySelector('[data-section="kits-hepta"] .dim-wizard-grid')?.children[3]?.hasAttribute('data-hepta-networks')), 'family: fourth, after the Cones');
  await shot(page, '00-family-card');
  await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  ok(await page.locator(`${P} .hn-theorems`).isVisible() && await page.locator(`${P} [data-hn-theorem]`).count() === 4, 'theorem switch shown, four theorems');
  ok((await probe(page)).theorem === 'seams', 'opens on Theorem 1, Seams');
  const tap = async (sel, ms = 800) => { await page.tap(`${P} ${sel}`); await page.waitForTimeout(ms); };
  const tapStep = (s) => tap(`[data-hn-step="${s}"]`);

  // Theorem 1: Seams
  ok(await page.locator(`${P} .hn-key`).isVisible() && (await page.locator(`${P} .hn-key svg`).count()) === 2, 'seams: the drawn key of the two line styles');
  for (const k of Object.keys(TABLE1)) {
    await tap(`[data-hn-parent="${k}"]`);
    const pr = await probe(page);
    ok(pr.parent === k && pr.info.wallsTotal === TABLE1[k][0] && pr.info.seams === TABLE1[k][1] && pr.styled.seam === TABLE1[k][1] && pr.styled.cont === TABLE1[k][0] - TABLE1[k][1],
      `seams ${k}: ${pr.info.wallsTotal} walls, ${pr.info.seams} seams, drawn in their styles (Table 1)`);
    ok(pr.lineWidths.every((w) => w >= 1.5) && (pr.info.seams === pr.info.wallsTotal || pr.dashed > 0), `seams ${k}: edges ≥ 1.5 px, continuing walls dashed`);
    await shot(page, `ipad-seams-${k}`);
  }
  ok((await page.locator(`${P} .hn-note`).textContent()).includes('dodecahedron_every_wall'), 'seams: note names dodecahedron_every_wall');
  await tap('[data-hn-parent="cube"]');
  ok((await probe(page)).check.includes('24 walls (i, j) = (2, 0): continues') && (await probe(page)).check.includes('12 walls (i, j) = (0.5000, 0.5000): seam'), 'seams cube: the two kinds with (i, j)');
  await tapStep('across');
  ok(await page.locator(`${P} .hn-wall-row`).isVisible(), 'across: the wall stepper');
  const seen = {};
  for (let k = 0; k < 36 && Object.keys(seen).length < 2; k++) {
    const pr = await probe(page);
    if (!seen[pr.info.kind]) {
      seen[pr.info.kind] = pr.swall;
      const want = pr.info.kind === 'continues' ? pr.info.on === pr.info.own : pr.info.on < pr.info.own;
      ok(want && pr.drawn['dot:tan'] === 20 && pr.drawn['dot:slate'] === 10 && /Z′ = iX \+ jY \+ kZ/.test(pr.check), `across cube wall ${pr.swall + 1}: ${pr.info.kind}, ${pr.info.on} of ${pr.info.own} on A's lattice`);
      await shot(page, `ipad-across-cube-${pr.info.kind}`);
    }
    await tap('[data-hn-next]', 300);
  }
  ok(Object.keys(seen).length === 2, 'across cube: a seam and a continuing wall both reached');
  await tap('[data-hn-parent="ico"]');
  { const pr = await probe(page); ok(pr.info.kind === 'seam' && pr.info.on === pr.info.onWall && pr.drawn['dot:dotglass'] > 0, 'across ico: a seam, only the wall on A\'s lattice'); await shot(page, 'ipad-across-ico'); }
  await tap('[data-hn-parent="octa"]');
  { const pr = await probe(page); ok(pr.info.kind === 'continues' && pr.info.on === 20, 'across octa: the lattice continues'); await shot(page, 'ipad-across-octa'); }

  // Theorems 2 and 2b
  await tap('[data-hn-theorem="twin"]');
  ok((await probe(page)).step === 'fuller' && await page.locator(`${P} .hn-move-row`).isVisible(), 'twin: Fuller\'s movement and its slider');
  await tap('[data-hn-snap="0"]');
  { const pr = await probe(page); ok(pr.t === 1 && pr.info.continues === 30 && pr.info.proved.continues === 30 && pr.check.includes('face-centred cubic'), 't = 1: all 30 continue, fcc'); await shot(page, 'ipad-twin-t1'); }
  await page.locator(`${P} [data-hn-move]`).fill('300'); await page.waitForTimeout(700);
  { const pr = await probe(page); ok(Math.abs(pr.t - 1.3) < 1e-9 && pr.info.continues === 0 && pr.check.startsWith('every wall a seam'), 't = 1.3: every wall a seam'); await shot(page, 'ipad-twin-t13'); }
  await page.locator(`${P} [data-hn-move]`).fill('615'); await page.waitForTimeout(700);
  { const pr = await probe(page); ok(pr.t === pr.phi && pr.caption.includes('icosahedron') && pr.info.continues === 0, 'the slider snaps to t = φ: the icosahedron, no wall continues'); await shot(page, 'ipad-twin-phi'); }
  await tapStep('cubemove');
  for (const [i, s, c] of [[0, 1, 24], [1, 1.5, 0], [2, 2, 36]]) {
    await tap(`[data-hn-snap="${i}"]`);
    const pr = await probe(page);
    ok(pr.s === s && pr.info.continues === c && pr.info.proved.continues === c && pr.info.wallsTotal === 36, `s = ${s}: ${c} of 36 continue`);
    await shot(page, `ipad-twin-s${String(s).replace('.', '')}`);
  }
  ok((await probe(page)).check.includes('body-centred cubic'), 's = 2: one lattice, bcc');
  ok((await page.locator(`${P} .hn-note`).textContent()).includes('cube_rd_classify'), 'twin: note names cube_rd_classify');

  // Theorem 3: Families
  await tap('[data-hn-theorem="families"]');
  ok(await page.locator(`${P} .hn-key`).isHidden(), 'families: no line key');
  ok(await page.locator(`${P} .hn-steps`).isHidden() && await page.locator(`${P} .hn-examples`).isVisible(), 'families: one step, the examples');
  for (const [k, conv, txt] of [['piece', true, 'a single piece'], ['box', true, 'a 2 × 1 × 1 box'], ['lone', false, 'without its window']]) {
    await tap(`[data-hn-example="${k}"]`);
    const pr = await probe(page);
    ok(pr.info.convex === conv && pr.check.includes(txt) && pr.check.includes(`union ${pr.info.union} · hull ${pr.info.hull}`), `families ${k}: ${pr.check}`);
    await shot(page, `ipad-families-${k}`);
  }
  await tap('[data-hn-example="clear"]');
  let tapped = false;
  for (const i of [15, 13, 11, 7, 14]) {
    const at = await page.evaluate((j) => window.__heptaNetworksPieceAt(j), i);
    if (!at) continue;
    await page.touchscreen.tap(at.x, at.y); await page.waitForTimeout(700);
    if ((await probe(page)).sel.length === 1) { tapped = true; break; }
  }
  { const pr = await probe(page); ok(tapped && pr.info.count === 1 && pr.info.convex, `families: a tap chose a piece (${JSON.stringify(pr.sel)})`); }
  await shot(page, 'ipad-families-tapped');
  ok((await page.locator(`${P} .hn-note`).textContent()).includes('convex_iff'), 'families: note names convex_iff');

  // Theorem 5: Six dimensions
  await tap('[data-hn-theorem="sixd"]');
  for (const s of ['cone', 'wall', 'centre', 'volume']) {
    await tapStep(s);
    const pr = await probe(page);
    ok(pr.theorem === 'sixd' && pr.step === s && same(pr.drawn, DRAWN[s]), `${s}: pieces ${JSON.stringify(pr.drawn)}`);
    ok(pr.lineWidths.every((w) => w >= 1.5), `${s}: edges ≥ 1.5 px`);
    ok(await page.locator(`${P} .hn-wall-row`).isVisible() === (s === 'wall'), `${s}: wall stepper only on A wall`);
    ok(await page.locator(`${P} .hn-apart-row`).isVisible() === (s === 'centre'), `${s}: Pull apart only on The centre`);
    await shot(page, `ipad-${s}`);
  }
  await tapStep('cone');
  ok(/from the axes [+−]e\d, [+−]e\d, [+−]e\d of six-dimensional space/.test((await probe(page)).caption), 'cone: caption names three axes of six-dimensional space');
  ok((await page.locator(`${P} .hn-note`).textContent()).includes('golden_rhombohedron'), 'cone: note names golden_rhombohedron');
  await tapStep('wall');
  const w0 = (await probe(page)).wall;
  await page.tap(`${P} [data-hn-prev]`); await page.waitForTimeout(500);
  ok((await probe(page)).wall === (w0 + 29) % 30, 'wall: previous wraps round the 30 walls');
  await page.tap(`${P} [data-hn-next]`); await page.tap(`${P} [data-hn-next]`); await page.waitForTimeout(500);
  { const pr = await probe(page); ok(pr.wall === (w0 + 1) % 30 && pr.caption.includes('cos = 1/√5, 1/√5, −1/√5: oblate'), `wall ${pr.wall + 1}: caption`); }
  await tapStep('centre');
  await page.locator(`${P} [data-hn-apart]`).fill('600'); await page.waitForTimeout(600);
  ok(Math.abs((await probe(page)).apart - 0.6) < 1e-9, 'centre: Pull apart moves');
  await page.locator(`${P} [data-hn-apart]`).fill('0');
  await tapStep('volume');
  { const c = (await probe(page)).caption; ok(c.includes('ratio 1.6180 = φ') && c.includes('√5 is irrational'), 'volume: ratio φ and the statement'); }
  ok(errors.length === 0, `family route: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
// 2. By link, on a desktop and a phone
for (const [name, vp, touch, q, want] of [['desktop', { width: 1440, height: 900 }, false, 'heptanet:sixd', 'sixd'], ['phone', { width: 390, height: 844 }, true, 'heptanet', 'seams'],
  ['desktop-seams', { width: 1440, height: 900 }, false, 'heptanet:seams', 'seams'], ['desktop-twin', { width: 1440, height: 900 }, false, 'heptanet:twin', 'twin'],
  ['desktop-families', { width: 1440, height: 900 }, false, 'heptanet:families', 'families'], ['phone-twin', { width: 390, height: 844 }, true, 'heptanet:twin', 'twin'],
  ['phone-families', { width: 390, height: 844 }, true, 'heptanet:families', 'families']]) {
  const page = await newPage(vp, touch);
  const errors = await open(page, `&site=polyhedraverse&open=${q}`);
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1500);
  ok((await probe(page)).theorem === want, `${name}: ?open=${q} opens ${want}`);
  if (want === 'families') { await page.click(`${P} [data-hn-example="lone"]`); await page.waitForTimeout(800); }
  if (want === 'seams') { await page.click(`${P} [data-hn-parent="cube"]`); await page.waitForTimeout(800); }
  await shot(page, `${name}-open`);
  if (want === 'sixd') { await page.click(`${P} [data-hn-step="centre"]`); await page.waitForTimeout(800); await shot(page, `${name}-centre`); }
  ok(errors.length === 0, `${name}: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
await b.close();
console.log(log.join('\n'));
console.log(`hepta-networks: ${checks} checks passed`);
