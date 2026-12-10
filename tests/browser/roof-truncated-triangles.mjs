// Euclid's roofs · the 20 truncated triangles (DICTO 2026-12-09) in the Euclid–Kepler–Pacioli cell world, through the real UI on a
// desktop (1400×1000): the view picked from the View menu after Euclid's roofs; the default (one pair + the heart, a quiet frame: no
// cube edges, corner dots only for one pair, a one-line caption); every pair in the menu; all 20 with the heart; along a three-fold
// axis; the hexagon kinds one at a time (Combine adds a second); the mirror and diagonal hexagons by cube (cube 1, cube 4, all five)
// and Align (most planes edge-on), the kaleidoscope (120 triangles); heart, circles, walls one at a time; the stack (one axis upright);
// the roof height off 1/φ (not flat; the solid firm, the loops bold, at h = 0, 0.3, 1/φ, 0.8, 1) and back (snaps to 1/φ); its stops tapped (desktop and phone). No page errors.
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
const hLabel = () => page.locator(`${RP} .rf-tt-h-label`).textContent();
const pairSel = `${RP} [data-select="ttPair"]`;
const active = async (k) => (await page.locator(`${RP} button[data-tt="${k}"].active`).count()) === 1;
const click = async (k, ms = 700) => { await page.click(`${RP} button[data-tt="${k}"]`); await page.waitForTimeout(ms); };
const setTT = async (k, on) => { if ((await active(k)) !== on) await click(k); };
const slide = async (u) => { await page.locator(`${RP} .rf-tt-h-row input`).fill(String(u)); await page.waitForTimeout(900); };
const options = await page.locator(`${RP} [data-select="mode"] option`).evaluateAll((o) => o.map((x) => [x.value, x.textContent]));
const at = options.findIndex(([v]) => v === 'roofTT');
ok(at > 0 && options[at - 1][0] === 'roofs' && options[at][1] === "Euclid's roofs · the 20 truncated triangles", `View menu: "${options[at]?.[1]}" after Euclid's roofs`);
await page.selectOption(`${RP} [data-select="mode"]`, 'roofTT'); await page.waitForTimeout(1400);

// the default: one pair of truncated triangles and the heart, nothing else
let pr = await probe(), cap = await caption();
ok(pr && pr.flat && pr.pair === 0 && pr.loops === 2 && pr.heart && !pr.cube && pr.dots && !pr.circles && !pr.walls && pr.regular + pr.mirror + pr.diagonal === 0 && pr.defect < 1e-9, `default: one flat pair + the heart, no cube edges (${JSON.stringify(pr)})`);
ok(cap === 'Truncated triangles · 3 long + 3 short · 20, in 10 parallel pairs', `one-line caption: "${cap}"`);
ok((await hLabel()).includes('= 1/φ') && !(await page.locator(`${RP} [data-select="piece"]`).isVisible()), `slider label "${await hLabel()}"; the build's Piece menu hidden`);
const pairs = await page.locator(`${pairSel} option`).evaluateAll((o) => o.map((x) => x.textContent));
ok(pairs.length === 11 && pairs.filter((p) => p.includes('through a cube edge')).length === 6 && pairs.filter((p) => p.includes('across a cube diagonal')).length === 4, 'pair menu: all 20 + 10 pairs, 6 through a cube edge, 4 across a diagonal');
await page.screenshot({ path: `${SH}/00-default.png` });
// the details live in the Info panel
await click('info');
const info = await page.locator('#worldrooffold-info').textContent();
ok(await page.locator('#worldrooffold-info').isVisible() && info.includes('every angle 120°') && info.includes('regular icosahedron of edge 2/φ²'), 'Info: the details (120°, the heart)');
await click('info');
await setTT('heart', false);
pr = await probe();
ok(!pr.heart && pr.loops === 2, 'heart off: the pair alone');
await page.screenshot({ path: `${SH}/01-view.png` });
await page.selectOption(pairSel, '2'); await page.waitForTimeout(1000);
pr = await probe();
ok(pr.pair === 2 && pr.loops === 2 && pr.flat && pr.dots, 'pair 3 (across a cube diagonal): two flat loops, corner dots');
await page.screenshot({ path: `${SH}/02-one-pair.png` });
// all 20 with the heart: no corner dots
await page.selectOption(pairSel, 'all'); await page.waitForTimeout(800);
await setTT('heart', true); await page.waitForTimeout(400);
pr = await probe();
ok(pr.pair === 'all' && pr.loops === 20 && pr.heart && !pr.dots, 'all 20 with the heart; no corner dots');
await page.screenshot({ path: `${SH}/03-all-20-heart.png` });
await setTT('along', true); await page.waitForTimeout(600);
await page.screenshot({ path: `${SH}/04-along-axis.png` });
await setTT('heart', false);
await page.screenshot({ path: `${SH}/05-along-axis-no-heart.png` });
await setTT('along', false); await page.waitForTimeout(500);
// heart, circles, walls one at a time
await setTT('heart', true); await setTT('circles', true); await page.waitForTimeout(600);
pr = await probe();
ok(pr.circles && !pr.heart && await active('circles') && !(await active('heart')), 'small circles turn the heart off');
await page.screenshot({ path: `${SH}/06-small-circles.png` });
await setTT('walls', true);
pr = await probe();
ok(pr.walls && !pr.circles, 'pit walls turn the circles off');
await page.screenshot({ path: `${SH}/07-pit-walls.png` });
await setTT('walls', false);
// the hexagon kinds one at a time
const btns = await page.locator(`${RP} .rf-tt-options button`).evaluateAll((x) => x.map((e) => e.textContent));
ok(['3 long + 3 short', '6 equal', '4 long + 2 short', '2 long + 4 short', 'Combine', 'Stack', 'Cube edges'].every((w) => btns.includes(w)), `toggles: ${btns.join(' | ')}`);
await setTT('regular', true);
pr = await probe(); cap = await caption();
ok(pr.regular === 10 && pr.loops === 0 && !(await active('tri')) && cap === 'Regular hexagons · 6 equal · 10, through the centre', `6 equal turns the truncated triangles off: "${cap}"`);
await page.screenshot({ path: `${SH}/09-regular-hexagons.png` });
const cubeSel = `${RP} [data-select="ttCubeSet"]`;
ok(!(await page.locator(cubeSel).isVisible()) && !(await page.locator(`${RP} button[data-tt="align"]`).count()), 'Cube picker and Align hidden without the mirror or diagonal hexagons');
// the mirror and diagonal hexagons by cube: cube 1 by default (its set filled lightly, the cube faint), or all five (outlines by cube)
await setTT('mirror', true);
pr = await probe(); cap = await caption();
ok(pr.mirror === 3 && pr.regular === 0 && pr.cubeSet === 0 && pr.refCube && cap === 'Mirror-plane hexagons · 4 long + 2 short · cube 1: its 3 face-parallel mirror planes (15 in all)', `mirror, cube 1: "${cap}"`);
const cubeOpts = await page.locator(`${cubeSel} option`).evaluateAll((o) => o.map((x) => x.textContent));
ok(await page.locator(cubeSel).isVisible() && cubeOpts.join('|') === 'cube 1|cube 2|cube 3|cube 4|cube 5|all five', `Cube picker: ${cubeOpts.join(' | ')}`);
await page.screenshot({ path: `${SH}/17-mirror-cube1.png` });
await page.selectOption(cubeSel, 'all'); await page.waitForTimeout(900);
pr = await probe(); cap = await caption();
ok(pr.mirror === 15 && !pr.refCube && pr.cubesShown.join() === '0,1,2,3,4' && cap === 'Mirror-plane hexagons · 4 long + 2 short · all five cubes, 3 face-parallel mirror planes each (15 in all)', `mirror, all five: "${cap}"`);
await page.screenshot({ path: `${SH}/18-mirror-all.png` });
await page.selectOption(cubeSel, '0'); await page.waitForTimeout(700);
await setTT('diagonal', true);
pr = await probe(); cap = await caption();
ok(pr.diagonal === 6 && pr.mirror === 0 && pr.refCube && pr.cubesShown.join() === '0' && cap === 'Diagonal hexagons · 2 long + 4 short · cube 1: its 6 diagonal mirror planes (30 in all)', `diagonal, cube 1: "${cap}"`);
await page.screenshot({ path: `${SH}/15-diag-cube1.png` });
await page.selectOption(cubeSel, '3'); await page.waitForTimeout(700);
pr = await probe();
ok(pr.diagonal === 6 && pr.cubesShown.join() === '3' && (await caption()).includes('cube 4: its 6'), 'diagonal, cube 4: its own 6');
await page.selectOption(cubeSel, 'all'); await page.waitForTimeout(900);
pr = await probe(); cap = await caption();
ok(pr.diagonal === 30 && !pr.refCube && pr.cubesShown.join() === '0,1,2,3,4' && cap === 'Diagonal hexagons · 2 long + 4 short · all five cubes, 6 diagonal mirror planes each (30 in all)', `diagonal, all five: "${cap}"`);
await page.screenshot({ path: `${SH}/16-diag-all.png` });
// Align: the direction seeing the most planes edge-on (all five diagonal: a three-fold axis, 6 of 30; cube 1: 3 of 6)
await setTT('align', true); await page.waitForTimeout(600);
pr = await probe(); cap = await caption();
ok(pr.align?.family === 'three' && pr.align.count === 6 && pr.align.of === 30 && cap.endsWith(' · aligned along a three-fold axis (a cube diagonal): 6 of 30 planes edge-on'), `aligned, all five: "${cap}"`);
await page.screenshot({ path: `${SH}/20-aligned-diag-all.png` });
await page.selectOption(cubeSel, '0'); await page.waitForTimeout(900);
pr = await probe(); cap = await caption();
ok(pr.align?.family === 'three' && pr.align.count === 3 && pr.align.of === 6 && cap.endsWith('3 of 6 planes edge-on'), `aligned, cube 1: "${cap}"`);
await page.screenshot({ path: `${SH}/19-aligned-diag-cube1.png` });
await setTT('mirror', true); await page.waitForTimeout(600);
pr = await probe();
ok(pr.align?.family === 'edge' && pr.align.count === 2 && pr.align.of === 3, 'aligned, mirror cube 1: a cube edge, 2 of 3 edge-on');
// the 15 mirror hexagons aligned: a five-fold axis (one pentagon facing, its 5 mirror planes edge-on); the kaleidoscope's 120 triangles
await page.selectOption(cubeSel, 'all'); await page.waitForTimeout(900);
pr = await probe();
ok(pr.align?.family === 'five' && pr.align.count === 5 && pr.align.of === 15 && (await caption()).endsWith('aligned along a five-fold axis: 5 of 15 planes edge-on'), `aligned, mirror all five: ${JSON.stringify(pr.align)}`);
await page.screenshot({ path: `${SH}/21-mirror-fivefold.png` });
await setTT('kaleido', true);
pr = await probe(); cap = await caption();
ok(pr.kaleido === 120 && cap.includes('15 mirror planes · each pentagon cut into 10 · 120 triangles, one per symmetry'), `kaleidoscope: 120 triangles: "${cap}"`);
await page.screenshot({ path: `${SH}/22-kaleidoscope.png` });
await setTT('kaleido', false); await page.selectOption(cubeSel, '0'); await page.waitForTimeout(600);
await setTT('align', false); await setTT('diagonal', true);
// Combine: truncated triangles with the regular hexagons
await setTT('combine', true); await setTT('tri', true); await setTT('regular', true);
pr = await probe();
ok(pr.loops === 20 && pr.regular === 10 && pr.diagonal === 0, 'Combine: truncated triangles + regular hexagons (the last two)');
await page.screenshot({ path: `${SH}/14-combine.png` });
await setTT('combine', false);
pr = await probe();
ok(pr.regular === 10 && pr.loops === 0, 'Combine off: the last turned on stays');
await setTT('tri', true);
// the cube edges on their toggle
await setTT('cube', true);
ok((await probe()).cube, 'cube edges on their toggle');
await setTT('cube', false);
// the stack: one axis upright, only its three layers and the faint frame
await page.selectOption(pairSel, '0'); await page.waitForTimeout(600);
await setTT('heart', true); await setTT('stack', true); await page.waitForTimeout(800);
pr = await probe(); cap = await caption();
ok(pr.stack && pr.upright > 0.999999 && pr.pair === 0 && pr.loops === 2 && pr.regular === 1 && !pr.heart && !pr.dots && !pr.cube && cap.startsWith('One axis · truncated triangle, regular hexagon, truncated triangle'), `stack: ${JSON.stringify(pr)}`);
await page.screenshot({ path: `${SH}/12-stack.png` });
await page.selectOption(pairSel, '2'); await page.waitForTimeout(1200);
pr = await probe();
ok(pr.pair === 2 && pr.upright > 0.999999, 'stack on pair 3 (across a cube diagonal), its axis upright');
await page.screenshot({ path: `${SH}/13-stack-pair3.png` });
await setTT('stack', false); await setTT('heart', false);
// the roof height off 1/φ: not flat
await page.selectOption(pairSel, '0'); await page.waitForTimeout(800);
// the slider's stops: tap each, h jumps there, its label highlighted; 44 px targets; short labels on a phone
const stopBtn = (k) => page.locator(`${RP} .rf-tt-stops button[data-stop="${k}"]`);
for (const [k, h] of [['cube', 0], ['rhombic', 1], ['dodeca', 1 / ((1 + Math.sqrt(5)) / 2)]]) {
  await stopBtn(k).click(); await page.waitForTimeout(700);
  pr = await probe();
  const bb = await stopBtn(k).boundingBox();
  ok(Math.abs(pr.h - h) < 1e-12 && (await stopBtn(k).getAttribute('class')).includes('active') && bb.width >= 44 && bb.height >= 44, `stop "${await stopBtn(k).textContent()}": h = ${pr.h.toFixed(4)}, highlighted, ${Math.round(bb.width)}×${Math.round(bb.height)} px`);
}
// the tick sits under the thumb's centre at h = 1/φ
const thumbX = await page.locator(`${RP} .rf-tt-h-row input`).evaluate((e) => { const r = e.getBoundingClientRect(); return r.left + 20 + (Number(e.value) / 1000) * (r.width - 40); });
const tickX = await page.locator(`${RP} .rf-tt-stops .tick[data-stop="dodeca"]`).evaluate((e) => { const r = e.getBoundingClientRect(); return r.left + r.width / 2; });
ok(Math.abs(thumbX - tickX) < 2, `the 1/φ tick under the thumb (${thumbX.toFixed(1)} vs ${tickX.toFixed(1)})`);
await page.screenshot({ path: `${SH}/28-slider-stops.png` });
await page.setViewportSize({ width: 390, height: 844 }); await page.waitForTimeout(900);
const shortTxt = await page.locator(`${RP} .rf-tt-stops button`).evaluateAll((x) => x.map((e) => e.innerText.trim()));
const boxes = await page.locator(`${RP} .rf-tt-stops button`).evaluateAll((x) => x.map((e) => { const r = e.getBoundingClientRect(); return [r.left, r.right, r.width, r.height]; }));
ok(shortTxt.join('|') === 'Cube|Dodeca|RD' && boxes.every(([l, r, w, hh]) => l >= 0 && r <= 390 && w >= 44 && hh >= 44), `phone: short labels ${shortTxt.join(' · ')}, on screen, 44 px targets`);
await stopBtn('rhombic').click(); await page.waitForTimeout(700);
ok((await probe()).h === 1, 'phone: tap RD → h = 1');
await page.screenshot({ path: `${SH}/29-slider-stops-phone.png` });
await stopBtn('dodeca').click(); await page.waitForTimeout(500);
await page.setViewportSize({ width: 1400, height: 1000 }); await page.waitForTimeout(900);
await slide(300);
pr = await probe();
ok(!pr.flat && pr.defect > 0.01 && (await hLabel()).includes('not flat'), `h off 1/φ: not flat (defect ${pr.defect.toFixed(4)}), label "${await hLabel()}"`);
await page.screenshot({ path: `${SH}/08-h-off.png` });
// the slider view reads as a solid (DICTO 2026-12-09: "nearly invisible"): off 1/φ firm faces and edges, the cube green, the loops bold
for (const [u, name] of [[0, '23-slider-h0'], [243, '24-slider-h03'], [500, '25-slider-hphi'], [738, '26-slider-h08'], [1000, '27-slider-h1']]) {
  await slide(u); await page.waitForTimeout(300);
  pr = await probe(); cap = await caption();
  if (u === 500) ok(pr.flat && pr.quiet && pr.tubes === 0, `h = 1/φ with the truncated triangles: the quiet frame (${name})`);
  else ok(!pr.quiet && pr.cube && pr.tubes === 12 && (u === 0 || u === 1000 || cap.includes('off one plane')), `h at u = ${u}: solid faces, cube edges, 2 bold loops; caption "${cap}" (${name})`);
  await page.screenshot({ path: `${SH}/${name}.png` });
}
await slide(300);
await slide(488);
ok((await probe()).flat, 'the slider snaps back to h = 1/φ: flat');
await page.selectOption(`${RP} [data-select="mode"]`, 'roofs'); await page.waitForTimeout(800);
ok((await page.evaluate(() => window.__roofFoldProbe())).roofs?.roofs === 6 && !(await page.locator(`${RP} .rf-tt-row`).isVisible()), 'Euclid\'s roofs still works; the triangle controls hide');
ok(errors.length === 0, `no page errors (${errors.join(' | ')})`);
console.log(`${checks} checks passed`);
await b.close();
