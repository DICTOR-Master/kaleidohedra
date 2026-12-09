// Euclid's roofs · the 20 truncated triangles (DICTO 2026-12-09) in the Euclid–Kepler–Pacioli cell world, through the real UI on a
// desktop (1400×1000): the view picked from the View menu after Euclid's roofs; one pair (flat, both planes, the caption naming the
// truncated triangle), every pair in the menu; all 20 with the heart; along a three-fold axis; the small circles and the pit walls;
// the roof height off 1/φ (the six corners leave their plane, the caption says so) and back (snaps to 1/φ). No page errors.
// Screenshots in $SHOTS (default /tmp/roof-tt-shots).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/roof-tt-shots';
mkdirSync(SH, { recursive: true });
const RP = '#worldrooffold-panel';
const b = await chromium.launch();
let checks = 0;
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; console.log(`ok  ${msg}`); };
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }

const page = await b.newPage({ viewport: { width: 1400, height: 1000 } });
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
await page.goto(`${BASE}/index.html?probe&site=kaleidohedra`);
await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 });
await page.keyboard.press('Enter');
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
const EKP = '[data-action="tool:roofFoldWorld"]';
if (!(await page.locator(EKP).count())) { const d3 = page.locator('.dim-wizard-card-btn[data-dim="3D"]'); if (await d3.count()) await d3.first().click(); await page.waitForTimeout(900); }
const book = await page.locator(EKP).first().evaluate((e) => e.closest('.bm-book')?.querySelector('[data-book-toggle]')?.dataset.bookToggle ?? null);
if (book && !(await page.locator(EKP).first().isVisible())) { await page.locator(`[data-book-toggle="${book}"]`).first().click(); await page.waitForTimeout(700); }
const ekp = page.locator(EKP).first();
await ekp.scrollIntoViewIfNeeded(); await ekp.click();
await page.waitForTimeout(800); await keep(page);
await page.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await page.waitForTimeout(800);
ok(true, 'the EKP world opens from the menu');

const probe = async () => (await page.evaluate(() => window.__roofFoldProbe())).triangles;
const caption = () => page.locator(`${RP} .rf-tt-caption`).textContent();
const options = await page.locator(`${RP} [data-select="mode"] option`).evaluateAll((o) => o.map((x) => [x.value, x.textContent]));
const at = options.findIndex(([v]) => v === 'roofTT');
ok(at > 0 && options[at - 1][0] === 'roofs' && options[at][1] === "Euclid's roofs · the 20 truncated triangles", `View menu: "${options[at]?.[1]}" after Euclid's roofs`);
await page.selectOption(`${RP} [data-select="mode"]`, 'roofTT'); await page.waitForTimeout(1200);
// reset to the default state (the view is remembered between visits)
const pairSel = `${RP} [data-select="ttPair"]`;
await page.selectOption(pairSel, '0'); await page.waitForTimeout(600);
const setTT = async (k, on) => { if ((await page.locator(`${RP} button[data-tt="${k}"].active`).count() === 1) !== on) { await page.click(`${RP} button[data-tt="${k}"]`); await page.waitForTimeout(500); } };
for (const k of ['regular', 'mirror', 'diagonal', 'stack', 'heart', 'circles', 'walls', 'along']) await setTT(k, false);
await setTT('tri', true);
const slide = async (u) => { await page.locator(`${RP} .rf-tt-h-row input`).fill(String(u)); await page.waitForTimeout(900); };
await slide(505); await page.waitForTimeout(800);
let pr = await probe(), cap = await caption();
ok(pr && pr.flat && pr.loops === 2 && pr.pair === 0 && pr.defect < 1e-9, `one pair at h = 1/φ: two flat loops (${JSON.stringify(pr)})`);
ok(cap.includes('truncated triangle') && cap.includes('every angle 120°') && cap.includes('h = 1/φ') && cap.includes('±√3/3'), `caption: "${cap}"`);
ok(!(await page.locator(`${RP} [data-select="piece"]`).isVisible()) && await page.locator(`${RP} .rf-tt-h-row`).isVisible(), 'the build\'s Piece menu hidden; the roof-height slider shown');
const pairs = await page.locator(`${pairSel} option`).evaluateAll((o) => o.map((x) => x.textContent));
ok(pairs.length === 11 && pairs.filter((p) => p.includes('through a cube edge')).length === 6 && pairs.filter((p) => p.includes('across a cube diagonal')).length === 4, `pair menu: all 20 + 10 pairs, 6 through a cube edge, 4 across a diagonal`);
await page.screenshot({ path: `${SH}/01-view.png` });
// one pair across a cube diagonal
await page.selectOption(pairSel, '2'); await page.waitForTimeout(1000);
pr = await probe();
ok(pr.pair === 2 && pr.loops === 2 && pr.flat, 'pair 3 (across a cube diagonal): two flat loops');
await page.screenshot({ path: `${SH}/02-one-pair.png` });
// all 20 with the heart
await page.selectOption(pairSel, 'all'); await page.waitForTimeout(800);
await page.click(`${RP} button[data-tt="heart"]`); await page.waitForTimeout(1000);
pr = await probe(); cap = await caption();
ok(pr.pair === 'all' && pr.loops === 20 && pr.heart && cap.includes('regular icosahedron of edge 2/φ²'), `all 20 with the heart (${JSON.stringify(pr)})`);
await page.screenshot({ path: `${SH}/03-all-20-heart.png` });
// along a three-fold axis
await page.click(`${RP} button[data-tt="along"]`); await page.waitForTimeout(1200);
ok(await page.locator(`${RP} button[data-tt="along"].active`).count() === 1, 'along the axis: on');
await page.screenshot({ path: `${SH}/04-along-axis.png` });
await page.click(`${RP} button[data-tt="heart"]`); await page.waitForTimeout(800);
await page.screenshot({ path: `${SH}/05-along-axis-no-heart.png` });
await page.click(`${RP} button[data-tt="along"]`); await page.waitForTimeout(900);
// small circles
await page.click(`${RP} button[data-tt="circles"]`); await page.waitForTimeout(1200);
pr = await probe(); cap = await caption();
ok(pr.circles && cap.includes('arccos(1/3)'), 'small circles drawn, caption arccos(1/3)');
await page.screenshot({ path: `${SH}/06-small-circles.png` });
await page.click(`${RP} button[data-tt="circles"]`); await page.waitForTimeout(600);
// pit walls
await page.click(`${RP} button[data-tt="walls"]`); await page.waitForTimeout(1000);
pr = await probe(); cap = await caption();
ok(pr.walls && cap.includes('Vacuus-Solid (dodecahedron, 5 − 2√5)'), 'pit walls drawn, caption Vacuus-Solid (dodecahedron, 5 − 2√5)');
await page.screenshot({ path: `${SH}/07-pit-walls.png` });
await page.click(`${RP} button[data-tt="walls"]`); await page.waitForTimeout(600);
// the hexagon kinds by their sides: 6 equal (10 regular), 4 long + 2 short (15 mirror), 2 long + 4 short (30 diagonal)
const btns = await page.locator(`${RP} .rf-tt-options button`).evaluateAll((x) => x.map((e) => e.textContent));
ok(['3 long + 3 short', '6 equal', '4 long + 2 short', '2 long + 4 short', 'Stack'].every((w) => btns.includes(w)), `toggles: ${btns.join(' | ')}`);
await setTT('regular', true); await page.waitForTimeout(600);
pr = await probe(); cap = await caption();
ok(pr.regular === 10 && pr.loops === 20 && cap.includes('Regular hexagons, 10, central: 6 equal (φ)'), `all 20 with the 10 regular central hexagons (${pr.regular})`);
await page.screenshot({ path: `${SH}/09-regular-hexagons.png` });
await setTT('regular', false); await setTT('tri', false); await setTT('mirror', true); await page.waitForTimeout(600);
pr = await probe(); cap = await caption();
ok(pr.mirror === 15 && pr.loops === 0 && cap.includes('4 long (√((5 + √5)/2) ≈ 1.902) + 2 short'), 'the 15 mirror-plane hexagons, 4 long + 2 short');
await page.screenshot({ path: `${SH}/10-mirror-hexagons.png` });
await setTT('mirror', false); await setTT('diagonal', true); await page.waitForTimeout(600);
pr = await probe(); cap = await caption();
ok(pr.diagonal === 30 && cap.includes('2 long (pentagon diagonals, 2) + 4 short'), 'the 30 diagonal hexagons, 2 long + 4 short');
await page.screenshot({ path: `${SH}/11-diagonal-hexagons.png` });
await setTT('diagonal', false); await setTT('tri', true);
// the stack: one axis, truncated triangle, regular hexagon, truncated triangle
await setTT('stack', true); await page.waitForTimeout(1300);
pr = await probe(); cap = await caption();
ok(pr.stack && pr.pair === 0 && pr.loops === 2 && pr.regular === 1 && cap.includes('truncated triangle (−√3/3), regular hexagon (0), truncated triangle (+√3/3)'), `stack: ${JSON.stringify(pr)}`);
await page.screenshot({ path: `${SH}/12-stack.png` });
await page.selectOption(pairSel, '2'); await page.waitForTimeout(1200);
ok((await probe()).pair === 2, 'stack on pair 3 (across a cube diagonal)');
await page.screenshot({ path: `${SH}/13-stack-pair3.png` });
await setTT('stack', false);
// the roof height off 1/φ: not flat; one pair to see it
await page.selectOption(pairSel, '0'); await page.waitForTimeout(800);
await slide(300);
pr = await probe(); cap = await caption();
ok(!pr.flat && pr.defect > 0.01 && cap.includes('not flat') && cap.includes('flat only at h = 1/φ'), `h off 1/φ: not flat (defect ${pr.defect.toFixed(4)}), "${cap.split('·').slice(-1)[0].trim()}"`);
await page.screenshot({ path: `${SH}/08-h-off.png` });
await slide(488);
pr = await probe();
ok(pr.flat && pr.defect < 1e-9, 'the slider snaps back to h = 1/φ: flat');
// the build's views still work
await page.selectOption(`${RP} [data-select="mode"]`, 'roofs'); await page.waitForTimeout(800);
ok((await page.evaluate(() => window.__roofFoldProbe())).roofs?.roofs === 6 && !(await page.locator(`${RP} .rf-tt-row`).isVisible()), 'Euclid\'s roofs still works; the triangle controls hide');
await page.selectOption(`${RP} [data-select="mode"]`, 'roofTT'); await page.waitForTimeout(800);
ok(errors.length === 0, `no page errors (${errors.join(' | ')})`);
console.log(`${checks} checks passed`);
await b.close();
