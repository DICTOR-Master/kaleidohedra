// One Sphere, Two Solids (was The 120 Cones; DICTO 2026-12-04: "how about new app page with tetrahedra"; simpler wording 4 Dec: the
// cones are called wedges on screen, the exact mathematics stays in the note under More), in Polyhedraverse's Heptahedra family.
// The sphere's 120 Möbius triangles, each the floor of one thin cone from the centre (hepta-cones-geometry.js), and the two ways the
// cones join: the Join slider runs from the 120 cones on the midsphere (middle) to the dodecahedron's 60 centre tetrahedra (left: cones
// joined in twos along face centre to edge midpoint, 5-fold to 2-fold, flattened onto the dodecahedron's face planes) or to the
// icosahedron's 20 Cleo-Icos (right: joined in three pairs along face centre to edge midpoint, 3-fold to 2-fold, flattened onto the
// icosahedron's face planes). The joining lines are drawn light. Both: one dodecahedron tetrahedron and a Cleo-Icos over a common
// triangle, at the common midradius. Controls: Pull apart, See-through, Down the 5-, 3- or 2-fold axis, Turn slowly, and a link to
// Aristotle's Pyramid (Kaleidohedra), where the pieces are cut. Drawn to the render standard (docs/RENDER-STANDARD.md): solid faces
// with polygon offset, crisp screen-space edges. Reached from the Heptahedra family (dimension-wizard.js), the Studies and tools shelf
// and by ?open=heptacones[:<cones|dodeca|icosa|both>].
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { t } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';
import { CONES, MID, AXES, T0, X0, Y0, radiusAt, normalAt, dirAt, dodecaTetra } from './hepta-cones-geometry.js';

const EDGE = 0x0b1220, GLASS_EDGE = 0xe8eefc, JOIN = 0xfff4d6, GLASS = 0.32;
const VIOLET = 0x8a5cc4, BLUE = 0x3a70cd;            // the element colours of the dodecahedron and the icosahedron
const TONES = [0xb9c0cc, 0x8d96a6];                   // the cones: two neutral greys, mirror images alternating
const SIZE = 1.6;                                     // scene units per unit of the data (midradius φ ≈ 1.62 → 2.6)
const N = 6;                                          // each triangle's sides in N pieces (the arcs of the sphere)
const lang = () => getSettings().language;
const VIEW_DIR = [0.35, 0.45, 1];
export const HEPTA_CONES_VIEWS = ['cones', 'dodeca', 'icosa', 'both'];
const toScene = (p) => [p[0], p[2], -p[1]];
const sub = (a, b) => a.map((x, i) => x - b[i]);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const unit = (a) => { const l = Math.hypot(...a) || 1; return a.map((x) => x / l); };
// the direction of a dodecahedron tetrahedron's middle (its centroid), the same for both its cones
const dodecaDir = (cone) => unit(dodecaTetra(cone.x, cone.y).reduce((s, p) => s.map((x, k) => x + p[k]), [0, 0, 0]));
const lerpHex = (a, b, s) => new THREE.Color(a).lerp(new THREE.Color(b), s);

// The sides of a cone's triangle, by the mirror they lie in: '53' (5-fold to 3-fold), '52', '32'; each a list of weights (w5, w3, w2).
const SIDES = {
  53: Array.from({ length: N + 1 }, (_, k) => [1 - k / N, k / N, 0]),
  52: Array.from({ length: N + 1 }, (_, k) => [1 - k / N, 0, k / N]),
  32: Array.from({ length: N + 1 }, (_, k) => [0, 1 - k / N, k / N]),
};
// What each side is in each pairing: an edge of the piece, the line where two cones join (drawn light), a seam between pairs inside one
// piece (the Cleo-Icos' three pairs, drawn faint), or nothing (cones: every side an edge).
const ROLE = { dodeca: { 53: 'edge', 52: 'join', 32: 'edge' }, icosa: { 53: 'seam', 52: 'edge', 32: 'join' } };
// The radial lines from the centre to the 5-, 3- and 2-fold corners: edges of the piece or inside it.
const RADIAL = { dodeca: { 5: true, 3: true, 2: false }, icosa: { 5: true, 3: false, 2: false } };

export function createHeptaConesWorld({ scene, fitView = () => {}, openAction = () => {} }) {
  const STORAGE_KEY = storageKey('hepta-cones-world');
  // group ⊃ pivot (turns about an axis through the origin) ⊃ spin (moves the middle of what is drawn to the origin)
  const group = new THREE.Group(), pivot = new THREE.Group(), spin = new THREE.Group();
  group.add(pivot); pivot.add(spin);
  group.visible = false;
  scene.add(group);
  const view = { view: 'cones', pair: 0, apart: 0, see: false, axis: 0, turn: false };
  try {
    const d = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null');
    if (['cones', 'both'].includes(d?.view)) view.view = d.view;
    if (Number.isFinite(d?.pair)) view.pair = Math.max(-1, Math.min(1, d.pair));
    if (Number.isFinite(d?.apart)) view.apart = Math.max(0, Math.min(1, d.apart));
    if ([0, 5, 3, 2].includes(d?.axis)) view.axis = d.axis;
    for (const k of ['see', 'turn']) view[k] = d?.[k] === true;
  } catch { /* corrupt or blocked storage: defaults */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(view)); } catch { /* best-effort */ } };
  let active = false, skeleton = false, opacity = 1, radius = 1, drawn = {};

  const mat = (c) => new THREE.MeshStandardMaterial({ color: c, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05 });
  const toneMats = TONES.map(mat), violetMat = mat(VIOLET), blueMat = mat(BLUE);
  const lineMats = [];
  function clear() {
    for (const c of [...spin.children]) { spin.remove(c); c.geometry.dispose(); }
    lineMats.splice(0).forEach((m) => m.dispose());
  }
  function setLook(m, o) {
    const see = o < 1;
    m.transparent = see; m.opacity = o; m.depthWrite = !see;
    m.userData.hollow = see;   // glass stays hollow in an X-ray cut (xray-caps.js)
    m.needsUpdate = true;
  }
  /** Where the slider stands: −1 the dodecahedron's tetrahedra, 0 the cones, +1 the Cleo-Icos. */
  const stage = () => (view.pair <= -0.999 ? 'dodeca' : view.pair >= 0.999 ? 'icosa' : Math.abs(view.pair) < 0.001 ? 'cones' : 'between');

  // One cone at pairing s, pulled out by off: its outer surface (a grid of N² small triangles) and its three walls to the centre, and
  // its lines. Returns the walls it leaves out (the joining walls once the cones are one piece).
  function addCone(cone, s, off, tris, norms, lines, pairing, whole) {
    const P = (w) => { const d = dirAt(cone, ...w), r = radiusAt(cone, d, s) * SIZE; return toScene(d.map((x, k) => x * r)).map((x, k) => x + off[k]); };
    const Nm = (w) => toScene(normalAt(cone, dirAt(cone, ...w), s));
    // the outer surface
    const grid = (i, j) => [i / N, j / N, (N - i - j) / N];
    const flip = cone.hand < 0;
    const tri = (a, b, c) => {
      const [A, B, C] = flip ? [a, c, b] : [a, b, c];
      for (const w of [A, B, C]) { tris.push(...P(w)); norms.push(...Nm(w)); }
    };
    for (let i = 0; i < N; i++) for (let j = 0; j < N - i; j++) {
      tri(grid(i, j), grid(i + 1, j), grid(i, j + 1));
      if (i + j < N - 1) tri(grid(i + 1, j), grid(i + 1, j + 1), grid(i, j + 1));
    }
    // the walls: a fan from the centre along each side; a wall inside a whole piece is left out
    const O = off;
    for (const [side, ws] of Object.entries(SIDES)) {
      const role = pairing ? ROLE[pairing][side] : 'edge';
      const pts = ws.map(P), third = P(side === '53' ? [0, 0, 1] : side === '52' ? [0, 1, 0] : [1, 0, 0]);
      // the side's line on the outer surface: a seam only once the pairs are one piece, an edge before
      const kind = !pairing ? 'edge' : role === 'seam' ? (whole ? 'seam' : 'edge') : role;
      for (let k = 0; k < N; k++) lines[kind].push(...pts[k], ...pts[k + 1]);
      if (whole && role !== 'edge') continue;
      // the wall, wound to face away from the cone's third corner (its normal and its winding agree, for the two-sided material)
      let n = unit(cross(sub(pts[0], O), sub(pts[N], O)));
      const out = dot(n, sub(third, O)) < 0;
      if (!out) n = n.map((x) => -x);
      for (let k = 0; k < N; k++) {
        tris.push(...O, ...(out ? pts[k] : pts[k + 1]), ...(out ? pts[k + 1] : pts[k]));
        norms.push(...n, ...n, ...n);
      }
    }
    // the radial lines from the centre
    for (const [fold, w] of [[5, [1, 0, 0]], [3, [0, 1, 0]], [2, [0, 0, 1]]]) {
      if (whole && pairing && !RADIAL[pairing][fold]) continue;
      lines.edge.push(...O, ...P(w));
    }
  }

  function draw() {
    clear();
    drawn = {};
    if (!active) return;
    const both = view.view === 'both';
    const s = both ? 0 : view.pair, a = Math.abs(s), pairing = s < 0 ? 'dodeca' : s > 0 ? 'icosa' : null;
    const groups = [];   // [material, cones, s, pairing, opacity-cap]
    if (both) {
      const dCones = CONES.filter((c) => c.dKey === `${X0}-${Y0}`), iCones = CONES.filter((c) => c.iKey === T0);
      groups.push({ mat: violetMat, cones: dCones, s: -1, pairing: 'dodeca', glass: view.see, name: 'dodeca' });
      groups.push({ mat: blueMat, cones: iCones, s: 1, pairing: 'icosa', glass: true, name: 'icosa' });
    } else {
      const colour = (tone) => (pairing ? lerpHex(tone, pairing === 'dodeca' ? VIOLET : BLUE, a) : new THREE.Color(tone));
      toneMats.forEach((m, k) => m.color.copy(colour(TONES[k])));
      for (const [k, hand] of [[0, 1], [1, -1]]) groups.push({ mat: toneMats[k], cones: CONES.filter((c) => c.hand === hand), s, pairing, glass: view.see, name: hand > 0 ? 'right' : 'left' });
    }
    const whole = (g) => Math.abs(g.s) >= 0.999;
    const segs = { edge: [], join: [], seam: [] }, glassSegs = { edge: [], join: [], seam: [] };
    const all = [];
    for (const g of groups) {
      const tris = [], norms = [];
      const lines = g.glass && !skeleton ? glassSegs : segs;
      for (const cone of g.cones) {
        // pulled out along a blend of its own direction and its piece's (the cones of one piece move together once joined)
        const own = dirAt(cone, 1, 1, 1);
        const piece = !g.pairing ? own : g.pairing === 'dodeca' ? dodecaDir(cone) : cone.three;
        const ga = Math.abs(g.s), dir = unit(own.map((x, k) => x * (1 - ga) + piece[k] * ga));
        const off = both ? [0, 0, 0] : toScene(dir.map((x) => x * view.apart * 0.9 * MID * SIZE));
        addCone(cone, g.s, off, tris, norms, lines, g.pairing, whole(g));
      }
      for (let k = 0; k < tris.length; k += 3) all.push([tris[k], tris[k + 1], tris[k + 2]]);
      drawn[g.name] = (drawn[g.name] ?? 0) + g.cones.length;
      if (!skeleton) {
        const geo = new THREE.BufferGeometry();
        geo.setAttribute('position', new THREE.Float32BufferAttribute(tris, 3));
        geo.setAttribute('normal', new THREE.Float32BufferAttribute(norms, 3));
        setLook(g.mat, g.glass ? Math.min(GLASS, opacity) : opacity);
        const mesh = new THREE.Mesh(geo, g.mat);
        mesh.renderOrder = g.glass ? 2 : 0;
        spin.add(mesh);
      }
    }
    // centre the drawing on what is drawn (Both sits off the centre of the sphere), so turning keeps it in place
    const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
    for (const p of all) p.forEach((x, k) => { lo[k] = Math.min(lo[k], x); hi[k] = Math.max(hi[k], x); });
    const centre = lo.map((x, k) => (x + hi[k]) / 2);
    radius = Math.max(...all.map((p) => Math.hypot(...p.map((x, k) => x - centre[k]))));
    spin.position.set(-centre[0], -centre[1], -centre[2]);
    const addLines = (pos, colour, width, glass, op = 1) => {
      if (!pos.length) return;
      const lg = new LineSegmentsGeometry();
      lg.setPositions(pos);
      const lm = new LineMaterial({ color: colour, linewidth: width, transparent: glass || op < 1, opacity: op, depthWrite: !glass });
      lineMats.push(lm);
      const line = new LineSegments2(lg, lm);
      line.frustumCulled = false;
      line.renderOrder = glass ? 3 : 1;
      spin.add(line);
    };
    addLines(segs.edge, skeleton ? 0xffffff : EDGE, 2, false);
    addLines(segs.join, JOIN, 2.5, false);
    addLines(segs.seam, skeleton ? 0xffffff : EDGE, 1.5, false, 0.45);
    addLines(glassSegs.edge, GLASS_EDGE, 1.5, true, 0.5);
    addLines(glassSegs.join, JOIN, 2, true, 0.85);
    addLines(glassSegs.seam, GLASS_EDGE, 1.5, true, 0.3);
    spinPivot();
    renderPanel();
  }
  // the turn: about the axis looked down, or the upright axis when none is chosen
  let angle = 0;
  const turnAxis = () => new THREE.Vector3(...(view.axis ? toScene(AXES[view.axis]) : [0, 1, 0]));
  function spinPivot() {
    pivot.quaternion.setFromAxisAngle(turnAxis(), angle);
  }
  let raf = 0;
  const reduceMotion = () => window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
  function tick() {
    if (raf) return;
    const step = () => {
      raf = 0;
      if (!active || !view.turn || reduceMotion()) return;
      angle += 0.004;
      pivot.quaternion.setFromAxisAngle(turnAxis(), angle);
      raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
  }

  const axisDir = () => { const a = toScene(AXES[view.axis]); return [a[0] + 0.001, a[1] + 0.001, a[2] + 0.02]; };
  // the camera looks at the middle of what is drawn (moved to the origin); a margin keeps it clear of the side buttons on a phone
  const fit = (dir = null) => fitView([0, 0, 0], radius * 1.15, dir, true);
  const fitStart = () => fit(view.axis ? axisDir() : VIEW_DIR);

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldheptaCones-panel';
  panel.className = 'qc-panel';
  panel.innerHTML = `
    <div class="w4d-row w4d-options hc-views"><button type="button" data-hc-view="cones"></button><button type="button" data-hc-view="both"></button></div>
    <div class="w4d-row ch-param-caption hc-caption" aria-live="polite"></div>
    <div class="w4d-row hc-pair-row"><label class="hull-pick"><span class="hc-pair-label"></span> <input type="range" class="st-slider" data-hc-pair min="-1000" max="1000" step="1"></label>
      <div class="hc-ends" style="display:flex;width:100%;justify-content:space-between;gap:8px;color:#cfd6e4;font:var(--text-s)/1.3 var(--font-ui)"><span class="hc-end-d" style="color:#b99be6"></span><span class="hc-end-c" style="color:#cfd6e4"></span><span class="hc-end-i" style="color:#86aef0;text-align:right"></span></div></div>
    <div class="w4d-row hc-apart-row"><label class="hull-pick"><span class="hc-apart-label"></span> <input type="range" class="st-slider" data-hc-apart min="0" max="1000" step="1"></label></div>
    <div class="w4d-row w4d-options"><button type="button" data-hc-see></button><button type="button" data-hc-turn></button></div>
    <div class="w4d-row w4d-options hc-axes"><span class="hull-pick hc-axis-label"></span> <button type="button" data-hc-axis="5"></button><button type="button" data-hc-axis="3"></button><button type="button" data-hc-axis="2"></button></div>
    <div class="w4d-row w4d-options ch-links"><button type="button" data-hc-link></button></div>
    <div class="w4d-row st-note hc-note fold"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'heptaCones');
  const pairInput = panel.querySelector('[data-hc-pair]'), apartInput = panel.querySelector('[data-hc-apart]');
  const seeBtn = panel.querySelector('[data-hc-see]'), turnBtn = panel.querySelector('[data-hc-turn]'), linkBtn = panel.querySelector('[data-hc-link]');
  // the exact note folded under More (a tap opens it, a tap folds it again)
  panel.querySelector('.hc-note').addEventListener('click', (e) => { e.currentTarget.classList.toggle('open'); renderPanel(); });
  const press = (b, on) => { b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); };
  // the caption: what the slider shows (the cones, joining, or joined) or Both
  const captionKey = () => {
    if (view.view === 'both') return 'heptaCones.caption.both';
    const st = stage();
    if (st === 'cones') return 'heptaCones.caption.cones';
    if (st === 'between') return view.pair < 0 ? 'heptaCones.caption.toDodeca' : 'heptaCones.caption.toIcosa';
    return `heptaCones.caption.${st}`;
  };
  const linkSolid = () => (view.view === 'cones' && view.pair > 0 ? 'icosahedron' : 'dodecahedron');
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang(), both = view.view === 'both';
    panel.querySelectorAll('[data-hc-view]').forEach((b) => { b.textContent = t(`heptaCones.view.${b.dataset.hcView}`, L); press(b, b.dataset.hcView === view.view); });
    panel.querySelector('.hc-caption').textContent = t(captionKey(), L);
    panel.querySelector('.hc-pair-row').hidden = both;
    panel.querySelector('.hc-pair-label').textContent = t('heptaCones.pair', L);
    panel.querySelector('.hc-end-d').textContent = t('heptaCones.end.dodeca', L);
    panel.querySelector('.hc-end-c').textContent = t('heptaCones.end.cones', L);
    panel.querySelector('.hc-end-i').textContent = t('heptaCones.end.icosa', L);
    panel.querySelector('.hc-apart-row').hidden = both;
    panel.querySelector('.hc-apart-label').textContent = t('heptaCones.apart', L);
    pairInput.value = String(Math.round(view.pair * 1000));
    apartInput.value = String(Math.round(view.apart * 1000));
    seeBtn.textContent = t('heptaCones.see', L); press(seeBtn, view.see);
    turnBtn.textContent = t('heptaCones.turn', L); press(turnBtn, view.turn);
    panel.querySelector('.hc-axis-label').textContent = t('heptaCones.axis', L);
    panel.querySelectorAll('[data-hc-axis]').forEach((b) => { b.textContent = t(`heptaCones.axis.${b.dataset.hcAxis}`, L); press(b, Number(b.dataset.hcAxis) === view.axis); });
    linkBtn.textContent = t(`heptaCones.link.${linkSolid()}`, L);
    const note = panel.querySelector('.hc-note'), noteOpen = note.classList.contains('open');
    note.textContent = noteOpen ? t('heptaCones.note', L) : t('poly.more', L);
    note.setAttribute('aria-expanded', String(noteOpen));
  }
  panel.querySelector('.hc-views').addEventListener('click', (e) => {
    const k = e.target.closest('[data-hc-view]')?.dataset.hcView;
    if (!k || k === view.view) return;
    view.view = k; save(); draw(); fitStart();
  });
  // the slider rests on the middle and on its ends: within 3% of a stop it takes the stop
  const snap = (v) => (Math.abs(v) < 0.03 ? 0 : v < -0.97 ? -1 : v > 0.97 ? 1 : v);
  pairInput.addEventListener('input', () => { view.pair = snap(Number(pairInput.value) / 1000); save(); draw(); });
  pairInput.addEventListener('change', () => { pairInput.value = String(Math.round(view.pair * 1000)); });
  apartInput.addEventListener('input', () => { view.apart = Number(apartInput.value) / 1000; save(); draw(); });
  apartInput.addEventListener('change', () => fit());
  seeBtn.addEventListener('click', () => { view.see = !view.see; save(); draw(); });
  turnBtn.addEventListener('click', () => { view.turn = !view.turn; save(); renderPanel(); tick(); });
  panel.querySelector('.hc-axes').addEventListener('click', (e) => {
    const b = e.target.closest('[data-hc-axis]');
    if (!b) return;
    const k = Number(b.dataset.hcAxis);
    view.axis = view.axis === k ? 0 : k; angle = 0; save(); spinPivot(); renderPanel(); fitStart();
  });
  linkBtn.addEventListener('click', () => openAction(`tool:aristotleWorld:${linkSolid()}`));
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  const solids = () => spin.children.filter((c) => c.isMesh && !c.isLineSegments2);
  const VIEW_ARGS = { cones: { view: 'cones', pair: 0 }, dodeca: { view: 'cones', pair: -1 }, icosa: { view: 'cones', pair: 1 }, both: { view: 'both' } };
  return {
    group,
    meshes: () => [],
    handleTap: () => false,
    /** ?open=heptacones:<cones|dodeca|icosa|both> and tool:heptaConesWorld:<the same>: that view. */
    setChain(arg) {
      if (!VIEW_ARGS[arg]) return;
      Object.assign(view, VIEW_ARGS[arg]); save();
      if (active) { draw(); fitStart(); }
    },
    setActive(on) {
      if (on === active) return;
      active = on;
      group.visible = on;
      if (!on) { panel.classList.remove('visible'); clear(); return; }
      draw();
      fitStart();
      tick();
    },
    resetView() { Object.assign(view, { view: 'cones', pair: 0, apart: 0, see: false, axis: 0, turn: false }); angle = 0; save(); if (active) { draw(); fitStart(); } },
    setSkeleton(on) { if (on !== skeleton) { skeleton = on; if (active) draw(); } },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return true; },
    clear() {},
    /** For the browser tests (?probe): what is shown. */
    probe: () => ({ ...view, stage: stage(), drawn: { ...drawn }, radius, angle, meshes: solids().length,
      glass: solids().filter((c) => c.material.transparent).length,
      lineWidths: lineMats.map((m) => m.linewidth), joinLines: lineMats.filter((m) => m.color.getHex() === JOIN).length,
      colours: solids().map((c) => `#${c.material.color.getHexString()}`) }),
  };
}
