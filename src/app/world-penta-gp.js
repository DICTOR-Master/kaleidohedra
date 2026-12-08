// Penta-die ↔ Goldberg GP(2,1) (title a placeholder: DICTO names it; DICTO 2026-12-05: "this would be an interesting die to change into a
// regular Goldberg with Scutoid-Frusta and back again", and "a slider on the study branch"), in Polyhedraverse's Penta-die heptahedra
// family (study). The slider t runs from the canonical GP(1,2) (t = −1) through the Penta-die (t = 0) to the canonical GP(2,1) (t = 1);
// every solid is computed live by plane intersection (penta-gp-geometry.js, checked against the study's samples in
// tests/unit/penta-gp.test.mjs). Neutral tones, no element colours (as the study's figures): slate for the 12 faces on the five-fold
// axes, sand for the 60 others, orange for the 30 new edges (at t = 0 orange dots at the 30 corners where four faces meet). The Layer
// shows the 72 cells between the Penta-die and the solid at t (60 Scutoid-Frusta in sand, 12 frusta in slate) with Pull apart.
// Controls: See-through, Turn slowly, Down the 5-, 3- or 2-fold axis; the exact note under More. Drawn to the render standard
// (docs/RENDER-STANDARD.md): solid faces with polygon offset, crisp screen-space edges. Reached from the family's card and by
// ?open=pentagp[:<t>] (t from −1 to 1).
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { t as tr } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';
import { AXES, pentaGpAt, pentaGpLayer, edgesOf, fourFaceCorners } from './penta-gp-geometry.js';

export const PENTA_GP_COLOURS = { slate: 0x8c98aa, sand: 0xdecca6, orange: 0xe2761e };
const EDGE = 0x0b1220, GLASS_EDGE = 0xe8eefc, GLASS = 0.32;
const SIZE = 1.6;                                   // scene units per unit of the data
const VIEW_DIR = [0.35, 0.45, 1];
const MARKS = [-1, -0.5, 0, 0.5, 1];
const MARK_KEYS = ['m1', 'mh', '0', 'ph', 'p1'];
const lang = () => getSettings().language;
const toScene = (p) => [p[0] * SIZE, p[2] * SIZE, -p[1] * SIZE];
const unit = (a) => { const l = Math.hypot(...a) || 1; return a.map((x) => x / l); };
/** The slider's value from ?open=pentagp:<t> (clamped to [−1, 1]); null when not a number. */
export function parsePentaGpArg(arg) {
  const x = Number(arg);
  return arg !== '' && arg != null && Number.isFinite(x) ? Math.max(-1, Math.min(1, x)) : null;
}

export function createPentaGpWorld({ scene, fitView = () => {} }) {
  const STORAGE_KEY = storageKey('penta-gp-world');
  const group = new THREE.Group(), pivot = new THREE.Group(), spin = new THREE.Group();
  group.add(pivot); pivot.add(spin);
  group.visible = false;
  scene.add(group);
  const view = { t: 0, layer: false, apart: 0, see: false, axis: 0, turn: false };
  try {
    const d = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null');
    if (Number.isFinite(d?.t)) view.t = Math.max(-1, Math.min(1, d.t));
    if (Number.isFinite(d?.apart)) view.apart = Math.max(0, Math.min(1, d.apart));
    if ([0, 5, 3, 2].includes(d?.axis)) view.axis = d.axis;
    for (const k of ['layer', 'see', 'turn']) view[k] = d?.[k] === true;
  } catch { /* corrupt or blocked storage: defaults */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(view)); } catch { /* best-effort */ } };
  let active = false, skeleton = false, opacity = 1, radius = 2, drawn = {};

  const mat = (c) => new THREE.MeshStandardMaterial({ color: c, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05, flatShading: true });
  const slateMat = mat(PENTA_GP_COLOURS.slate), sandMat = mat(PENTA_GP_COLOURS.sand);
  const dotMat = new THREE.MeshStandardMaterial({ color: PENTA_GP_COLOURS.orange, roughness: 0.5, metalness: 0.05 });
  const dotGeo = new THREE.SphereGeometry(1, 16, 12);
  const lineMats = [];
  function clear() {
    for (const c of [...spin.children]) { spin.remove(c); if (c.geometry !== dotGeo) c.geometry.dispose(); }
    lineMats.splice(0).forEach((m) => m.dispose());
  }
  function setLook(m, o) {
    const see = o < 1;
    m.transparent = see; m.opacity = o; m.depthWrite = !see;
    m.userData.hollow = see;
    m.needsUpdate = true;
  }
  const stage = () => (view.t <= -0.9995 ? 'canonMinus' : view.t >= 0.9995 ? 'canonPlus' : view.t === 0 ? 'die' : view.t < 0 ? 'minus' : 'plus');

  // triangles of a convex polygon (a fan), pushed as scene points
  const fan = (pts, out) => { for (let k = 1; k < pts.length - 1; k++) out.push(...toScene(pts[0]), ...toScene(pts[k]), ...toScene(pts[k + 1])); };
  function addMesh(pos, m, glass) {
    if (skeleton || !pos.length) return;
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    geo.computeVertexNormals();
    setLook(m, glass ? Math.min(GLASS, opacity) : opacity);
    const mesh = new THREE.Mesh(geo, m);
    mesh.renderOrder = glass ? 2 : 0;
    spin.add(mesh);
  }
  function addLines(pos, colour, width, glass, op = 1) {
    if (!pos.length) return;
    const lg = new LineSegmentsGeometry();
    lg.setPositions(pos);
    const lm = new LineMaterial({ color: colour, linewidth: width, transparent: glass || op < 1, opacity: op, depthWrite: !glass });
    lineMats.push(lm);
    const line = new LineSegments2(lg, lm);
    line.frustumCulled = false;
    line.renderOrder = glass ? 3 : 1;
    spin.add(line);
  }
  function addDots(points, r) {
    if (!points.length) return;
    const inst = new THREE.InstancedMesh(dotGeo, dotMat, points.length), m = new THREE.Matrix4();
    points.forEach((p, k) => { m.makeScale(r, r, r).setPosition(...p); inst.setMatrixAt(k, m); });
    inst.renderOrder = 4;
    spin.add(inst);
  }

  function drawSolid() {
    const P = pentaGpAt(view.t), slate = [], sand = [], edges = [], orange = [];
    P.faces.forEach((f, i) => fan(f.map((v) => P.corners[v]), i < 12 ? slate : sand));
    const isNew = new Set(P.newEdges.map(([a, b]) => { const x = P.cornerOf[a], y = P.cornerOf[b]; return x < y ? `${x},${y}` : `${y},${x}`; }));
    for (const [a, b] of edgesOf(P.faces)) (isNew.has(`${a},${b}`) ? orange : edges).push(...toScene(P.corners[a]), ...toScene(P.corners[b]));
    addMesh(slate, slateMat, view.see); addMesh(sand, sandMat, view.see);
    const glass = view.see && !skeleton;
    addLines(edges, skeleton ? 0xffffff : glass ? GLASS_EDGE : EDGE, glass ? 1.5 : 2, glass, glass ? 0.6 : 1);
    addLines(orange, PENTA_GP_COLOURS.orange, 4, false);
    const dots = view.t === 0 ? fourFaceCorners(P).map((v) => toScene(P.corners[v])) : [];
    addDots(dots, 0.028 * SIZE);
    drawn = { corners: P.corners.length, edges: edgesOf(P.faces).length, faces: P.faces.length, newEdges: orange.length / 6, dots: dots.length,
      hexagons: P.faces.filter((f) => f.length === 6).length };
    return P.corners.map(toScene);
  }
  function drawLayer() {
    const cells = pentaGpLayer(view.t), slate = [], sand = [], edges = [], orange = [], dots = [], all = [];
    for (const c of cells) {
      const off = unit(c.centre).map((x) => x * view.apart * 0.9);
      const at = (p) => p.map((x, k) => x + off[k]);
      const out = c.face < 12 ? slate : sand;
      for (const tri of c.tris) for (const p of tri) out.push(...toScene(at(p)));
      for (const end of [c.innerEnd, c.outerEnd]) for (let k = 0; k < end.length; k++) edges.push(...toScene(at(end[k])), ...toScene(at(end[(k + 1) % end.length])));
      for (const rail of c.rails) for (let k = 0; k + 1 < rail.length; k++) edges.push(...toScene(at(rail[k])), ...toScene(at(rail[k + 1])));
      for (const m of c.marks) {
        const [a, b] = m.outer;
        if (Math.hypot(...a.map((x, k) => x - b[k])) > 1e-9) orange.push(...toScene(at(a)), ...toScene(at(b)));
        else dots.push(toScene(at(a)));
        dots.push(toScene(at(m.inner)));
      }
      for (const p of c.outerEnd) all.push(toScene(at(p)));
    }
    addMesh(slate, slateMat, view.see); addMesh(sand, sandMat, view.see);
    const glass = view.see && !skeleton;
    addLines(edges, skeleton ? 0xffffff : glass ? GLASS_EDGE : EDGE, glass ? 1.25 : 1.5, glass, glass ? 0.5 : 0.9);
    addLines(orange, PENTA_GP_COLOURS.orange, 3.5, false);
    addDots(dots, 0.022 * SIZE);
    drawn = { cells: cells.length, scutoidFrusta: cells.filter((c) => c.kind === 'scutoidFrustum').length, frusta: cells.filter((c) => c.kind === 'frustum').length,
      newEdges: orange.length / 6, dots: dots.length };
    return all;
  }
  function draw() {
    clear();
    drawn = {};
    if (!active) return;
    const pts = view.layer ? drawLayer() : drawSolid();
    radius = Math.max(...pts.map((p) => Math.hypot(...p)));
    spinPivot();
    renderPanel();
  }
  let angle = 0;
  const turnAxis = () => new THREE.Vector3(...(view.axis ? unit(toScene(AXES[view.axis])) : [0, 1, 0]));
  function spinPivot() { pivot.quaternion.setFromAxisAngle(turnAxis(), angle); }
  let raf = 0;
  const reduceMotion = () => window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
  function tick() {
    if (raf) return;
    const step = () => {
      raf = 0;
      if (!active || !view.turn || reduceMotion()) return;
      angle += 0.004;
      spinPivot();
      raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
  }
  const axisDir = () => { const a = unit(toScene(AXES[view.axis])); return [a[0] + 0.001, a[1] + 0.001, a[2] + 0.02]; };
  const fit = (dir = null) => fitView([0, 0, 0], radius * 1.12, dir, true);
  const fitStart = () => fit(view.axis ? axisDir() : VIEW_DIR);

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldpentaGp-panel';
  panel.className = 'qc-panel';
  panel.innerHTML = `
    <div class="w4d-row ch-param-caption pg-caption" aria-live="polite"></div>
    <div class="w4d-row pg-t-row"><label class="hull-pick"><span class="pg-t-label"></span> <input type="range" class="st-slider" data-pg-t min="-1000" max="1000" step="1" list="pg-marks"></label>
      <datalist id="pg-marks">${MARKS.map((m) => `<option value="${m * 1000}"></option>`).join('')}</datalist>
      <div class="pg-ends" style="display:grid;grid-template-columns:repeat(5,1fr);width:100%;gap:4px;color:#cfd6e4;font:var(--text-s)/1.25 var(--font-ui)">${MARK_KEYS.map((k, i) => `<button type="button" data-pg-mark="${MARKS[i]}" style="all:unset;cursor:pointer;text-align:${i === 0 ? 'left' : i === 4 ? 'right' : 'center'}"></button>`).join('')}</div></div>
    <div class="w4d-row w4d-options"><button type="button" data-pg-layer></button><button type="button" data-pg-see></button><button type="button" data-pg-turn></button></div>
    <div class="w4d-row pg-apart-row"><label class="hull-pick"><span class="pg-apart-label"></span> <input type="range" class="st-slider" data-pg-apart min="0" max="1000" step="1"></label></div>
    <div class="w4d-row w4d-options pg-axes"><span class="hull-pick pg-axis-label"></span> <button type="button" data-pg-axis="5"></button><button type="button" data-pg-axis="3"></button><button type="button" data-pg-axis="2"></button></div>
    <div class="w4d-row st-note pg-note fold"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'pentaGp');
  const tInput = panel.querySelector('[data-pg-t]'), apartInput = panel.querySelector('[data-pg-apart]');
  const layerBtn = panel.querySelector('[data-pg-layer]'), seeBtn = panel.querySelector('[data-pg-see]'), turnBtn = panel.querySelector('[data-pg-turn]');
  panel.querySelector('.pg-note').addEventListener('click', (e) => { e.currentTarget.classList.toggle('open'); renderPanel(); });
  const press = (b, on) => { b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); };
  const fmt = (x, L) => x.toLocaleString(L, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang(), st = stage();
    const cap = tr(`pentaGp.caption.${st}`, L, { t: fmt(view.t, L) });
    const layerCap = view.layer ? ` ${tr(view.t === 0 ? 'pentaGp.caption.layerDie' : 'pentaGp.caption.layer', L)}` : '';
    panel.querySelector('.pg-caption').textContent = cap + layerCap;
    panel.querySelector('.pg-t-label').textContent = tr('pentaGp.slider', L);
    panel.querySelectorAll('[data-pg-mark]').forEach((b, i) => { b.textContent = tr(`pentaGp.end.${MARK_KEYS[i]}`, L); b.style.color = Number(b.dataset.pgMark) === view.t ? '#ffffff' : ''; b.style.fontWeight = Number(b.dataset.pgMark) === view.t ? '600' : ''; });
    tInput.value = String(Math.round(view.t * 1000));
    layerBtn.textContent = tr('pentaGp.layer', L); press(layerBtn, view.layer);
    seeBtn.textContent = tr('pentaGp.see', L); press(seeBtn, view.see);
    turnBtn.textContent = tr('pentaGp.turn', L); press(turnBtn, view.turn);
    panel.querySelector('.pg-apart-row').hidden = !view.layer;
    panel.querySelector('.pg-apart-label').textContent = tr('pentaGp.apart', L);
    apartInput.value = String(Math.round(view.apart * 1000));
    panel.querySelector('.pg-axis-label').textContent = tr('pentaGp.axis', L);
    panel.querySelectorAll('[data-pg-axis]').forEach((b) => { b.textContent = tr(`pentaGp.axis.${b.dataset.pgAxis}`, L); press(b, Number(b.dataset.pgAxis) === view.axis); });
    const note = panel.querySelector('.pg-note'), noteOpen = note.classList.contains('open');
    note.textContent = noteOpen ? tr('pentaGp.note', L) : tr('poly.more', L);
    note.setAttribute('aria-expanded', String(noteOpen));
  }
  // the slider rests on its five marks: within 0.03 of a mark it takes the mark
  const snap = (v) => MARKS.find((m) => Math.abs(v - m) < 0.03) ?? v;
  tInput.addEventListener('input', () => { view.t = snap(Number(tInput.value) / 1000); save(); draw(); });
  tInput.addEventListener('change', () => { tInput.value = String(Math.round(view.t * 1000)); fit(); });
  panel.querySelector('.pg-ends').addEventListener('click', (e) => {
    const b = e.target.closest('[data-pg-mark]');
    if (!b) return;
    view.t = Number(b.dataset.pgMark); save(); draw(); fit();
  });
  apartInput.addEventListener('input', () => { view.apart = Number(apartInput.value) / 1000; save(); draw(); });
  apartInput.addEventListener('change', () => fit());
  layerBtn.addEventListener('click', () => { view.layer = !view.layer; save(); draw(); fitStart(); });
  seeBtn.addEventListener('click', () => { view.see = !view.see; save(); draw(); });
  turnBtn.addEventListener('click', () => { view.turn = !view.turn; save(); renderPanel(); tick(); });
  panel.querySelector('.pg-axes').addEventListener('click', (e) => {
    const b = e.target.closest('[data-pg-axis]');
    if (!b) return;
    const k = Number(b.dataset.pgAxis);
    view.axis = view.axis === k ? 0 : k; angle = 0; save(); spinPivot(); renderPanel(); fitStart();
  });
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  const solids = () => spin.children.filter((c) => c.isMesh && !c.isLineSegments2 && !c.isInstancedMesh);
  return {
    group,
    meshes: () => [],
    handleTap: () => false,
    /** ?open=pentagp:<t> and tool:pentaGpWorld:<t>: the slider at t. */
    setChain(arg) {
      const x = parsePentaGpArg(arg);
      if (x === null) return;
      view.t = snap(x); save();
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
    resetView() { Object.assign(view, { t: 0, layer: false, apart: 0, see: false, axis: 0, turn: false }); angle = 0; save(); if (active) { draw(); fitStart(); } },
    setSkeleton(on) { if (on !== skeleton) { skeleton = on; if (active) draw(); } },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return true; },
    clear() {},
    /** For the browser tests (?probe): what is shown. */
    probe: () => ({ ...view, stage: stage(), drawn: { ...drawn }, radius, angle, meshes: solids().length,
      glass: solids().filter((c) => c.material.transparent).length, colours: solids().map((c) => `#${c.material.color.getHexString()}`) }),
  };
}
