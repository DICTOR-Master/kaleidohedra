// Heptahedra Networks (DICTO 2026-12-15: "can we do apps for the most recent DICTO heptahedra papers that demonstrate the proofs"), in
// Polyhedraverse's DICTO Heptahedra family: paper #136 (DICTO DOI 10.5281/zenodo.25209516), one view per theorem. The first view is
// Theorem 5, "Six dimensions" (hepta-networks-geometry.js), shown step by step as the proof goes:
//   One cone    one face (cyan) and its cone's edges, its first cube as the heptahedron (tan, solid) and the window (glass), and the three
//               axes of six-dimensional space its corners come from;
//   A wall      any of the 30 walls (previous / next): the two first cubes (tan, moved a little apart) and the oblate rhombohedron between them (slate);
//   The centre  the twenty first cubes (the rhombic hexecontahedron), one in slate, with Pull apart along the face normals so the
//               shared central rhombi are seen;
//   Volume      the prolate and oblate volumes and their ratio φ, and why no solid with an oblate part is made of pieces.
// Each step's note names its Lean theorems. Colours: tan and slate as in the paper's figures. Drawn to the render standard
// (docs/RENDER-STANDARD.md): solid faces with polygon offset, crisp screen-space edges, no emissive haze. The theorem switch is
// ready for the paper's other theorems and hidden while there is one. Reached from the DICTO Heptahedra family (dimension-wizard.js)
// and by ?open=heptanet[:sixd]. Panel text: English here for now (title and card text in i18n.js, all languages).
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';
import { PHI, CORNERS, FACES, WALLS, frame, mapBy, cellOf, box, wallRows, faceNormal, faceAxes, H0, W0, hullFaces,
  VOL_PROLATE, VOL_OBLATE, VOL_PIECE } from './hepta-networks-geometry.js';

const TAN = 0xc9b48a, SLATE = 0x7a8ca0, GUIDE = 0x22c3e6;   // tan rgb(201,180,138), slate rgb(122,140,160): the paper's figures
const EDGE = 0x0b1220, GLASS_EDGE = 0xe8eefc, GLASS = 0.24, FAINT = 0.08;
const PAPER = 'Paper #136 · Theorem 5 · DICTO DOI 10.5281/zenodo.25209516';
const fmt = (x) => x.toFixed(4);
// The paper's theorems, one view each; only Theorem 5 is built so far.
const THEOREMS = {
  sixd: {
    label: 'Theorem 5 · Six dimensions',
    steps: ['cone', 'wall', 'centre', 'volume'],
  },
};
const THEOREM_KEYS = Object.keys(THEOREMS);
const TEXT = {
  'step.cone': 'One cone', 'step.wall': 'A wall', 'step.centre': 'The centre', 'step.volume': 'Volume',
  apart: 'Pull apart', prev: '‹ Previous', next: 'Next ›',
  'caption.cone': (f) => `Face ${f + 1} of 20 · corners ${FACES[f].map((i) => `${CORNERS[i].sign > 0 ? '+' : '−'}v${CORNERS[i].axis}`).join(', ')} · from the axes ${faceAxes(f)} of six-dimensional space · heptahedron (tan) and window (glass)`,
  'caption.wall': (w) => `Wall ${w + 1} of 30 · cos = 1/√5, 1/√5, −1/√5: oblate · first cubes tan (moved a little apart), the oblate rhombohedron slate between them`,
  'caption.centre': () => 'The twenty first cubes: the rhombic hexecontahedron · 60 central rhombi shared in 30 pairs, 60 outer',
  'caption.volume': () => `Prolate (8/27)(3+√5) = ${fmt(VOL_PROLATE)} · oblate (8/27)(1+√5) = ${fmt(VOL_OBLATE)} · ratio ${fmt(VOL_PROLATE / VOL_OBLATE)} = φ · every piece has half the prolate volume; √5 is irrational, so no solid with an oblate part is made of pieces`,
  'note.cone': `The twelve corners of the icosahedron are ±v1 … ±v6, v1 = (0,1,φ), v2 = (0,−1,φ), v3 = (1,φ,0), v4 = (−1,φ,0), v5 = (φ,0,1), v6 = (φ,0,−1); the corner ±vk comes from the axis ±ek of six-dimensional space. Over a face X, Y, Z the cone's frame map u ↦ (2/3)(u1 X + u2 Y + u3 Z) takes the unit cube to the first cube, a prolate golden rhombohedron (all three cosines 1/√5), and the plane u1 + u2 + u3 = 3/2 cuts it into the heptahedron and the window. Lean: golden_rhombohedron, cell_rhombohedron. ${PAPER}.`,
  'note.wall': `Two neighbouring cones share two corners: a wall (30 in all). On a shared corner a and the two far corners c and d, the vectors (2/3)(a, c, d) at the centre span an oblate golden rhombohedron: cosines 1/√5, 1/√5, −1/√5. Lean: wall_rhombohedron. ${PAPER}.`,
  'note.centre': `The twenty first cubes meet at the centre. Each has three rhombi there, and each of these 60 central rhombi is shared with the neighbouring cone across a wall: 30 pairs, leaving 60 outer rhombi, as in the rhombic hexecontahedron. Pull apart moves each cube out along its face normal. Lean: first_cubes_meet, central_face_nbr. ${PAPER}.`,
  'note.volume': `At this scale the prolate rhombohedron (the first cube, left: heptahedron and window) has volume (8/27)(3+√5) and the oblate one (right) (8/27)(1+√5); their ratio is φ. The heptahedron and the window each have (4/27)(3+√5) = ${fmt(VOL_PIECE)}: every piece has half the prolate volume; √5 is irrational, so no solid with an oblate part is made of pieces. Lean: volume_cell, cells_volume_ne. ${PAPER}.`,
};
const say = (k, ...a) => (typeof TEXT[k] === 'function' ? TEXT[k](...a) : TEXT[k]);
const lang = () => getSettings().language;

export function createHeptaNetworksWorld({ scene, fitView = () => {} }) {
  const STORAGE_KEY = storageKey('hepta-networks-world');
  const group = new THREE.Group();
  group.visible = false;
  scene.add(group);
  const DEFAULT = { theorem: 'sixd', step: 'cone', wall: 0, apart: 0 };
  const view = { ...DEFAULT };
  try {
    const d = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null');
    if (THEOREM_KEYS.includes(d?.theorem)) view.theorem = d.theorem;
    if (THEOREMS[view.theorem].steps.includes(d?.step)) view.step = d.step;
    if (Number.isInteger(d?.wall) && d.wall >= 0 && d.wall < WALLS.length) view.wall = d.wall;
    if (Number.isFinite(d?.apart)) view.apart = Math.max(0, Math.min(1, d.apart));
  } catch { /* corrupt or blocked storage: defaults */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(view)); } catch { /* best-effort */ } };
  let active = false, skeleton = false, opacity = 1, radius = 1, centre = [0, 0, 0], viewDir = [0.35, 0.3, 1], drawn = {};

  const solid = (color) => new THREE.MeshStandardMaterial({ color, flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05 });
  const glassMat = (color, o) => new THREE.MeshStandardMaterial({ color, flatShading: true, side: THREE.DoubleSide, transparent: true, opacity: o, depthWrite: false, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.25, metalness: 0 });
  const mats = { tan: solid(TAN), slate: solid(SLATE), glass: glassMat(0xdfe8f2, GLASS), faint: glassMat(0xdfe8f2, FAINT), guide: glassMat(GUIDE, 0.35) };
  const lineMats = [];
  function clear() {
    for (const c of [...group.children]) { group.remove(c); c.geometry.dispose(); }
    lineMats.splice(0).forEach((m) => m.dispose());
  }
  // solids follow Translucent; glass keeps its own opacity (never more than the solids')
  function look(kind) {
    const m = mats[kind];
    if (kind === 'tan' || kind === 'slate') {
      const see = opacity < 1;
      m.transparent = see; m.opacity = opacity; m.depthWrite = !see; m.userData.hollow = see;
    } else {
      m.opacity = Math.min({ glass: GLASS, faint: FAINT, guide: 0.35 }[kind], opacity); m.userData.hollow = true;
    }
    m.needsUpdate = true;
    return m;
  }

  // One convex piece: { P (points), kind (tan | slate | glass | faint | guide), off (shift) }
  function draw() {
    clear();
    drawn = {};
    if (!active) return;
    const pieces = [], extra = [];   // extra: { segs, color, width, opacity }
    const shift = (P, o) => P.map((p) => p.map((x, k) => x + o[k]));
    const step = view.step;
    if (step === 'cone') {
      const f = 0, M = frame(f);
      pieces.push({ P: H0.map((u) => mapBy(M, u)), kind: 'tan' }, { P: W0.map((u) => mapBy(M, u)), kind: 'glass' });
      // the face (cyan) and the cone's three edges from the centre to its corners; no icosahedron shell over the pieces
      const tri = FACES[f].map((i) => CORNERS[i].p);
      pieces.push({ P: tri, kind: 'guide', flat: true });
      extra.push({ segs: [tri[0], tri[1], tri[1], tri[2], tri[2], tri[0]].flat(), color: GUIDE, width: 2.5, opacity: 1 });
      extra.push({ segs: tri.flatMap((q) => [0, 0, 0, ...q]), color: GUIDE, width: 1.5, opacity: 0.6 });
      // seen from the side of the cone, so the heptahedron (centre end) and the window (face end) are both in view
      const cn = faceNormal(f), e = tri[0].map((x, k) => x - tri[1][k]), el = Math.hypot(...e);
      viewDir = cn.map((x, k) => 0.55 * x + e[k] / el);
    } else if (step === 'wall') {
      const w = WALLS[view.wall];
      // the two first cubes (tan) moved a little out along their own face normals, so the oblate rhombohedron (slate) between them shows
      const out = 0.35;
      pieces.push({ P: shift(cellOf(w.f), faceNormal(w.f).map((x) => x * out)), kind: 'tan' },
        { P: shift(cellOf(w.g), faceNormal(w.g).map((x) => x * out)), kind: 'tan' }, { P: box(wallRows(w)), kind: 'slate' });
      // seen from outside over the shared corner a, where the oblate rhombohedron sits in the notch between the two cubes
      const av = CORNERS[w.a].p, al = Math.hypot(...av), n = faceNormal(w.f).map((x, k) => x + faceNormal(w.g)[k]);
      viewDir = av.map((x, k) => x / al + 0.3 * n[k]);
    } else if (step === 'centre') {
      for (let f = 0; f < 20; f++) pieces.push({ P: shift(cellOf(f), faceNormal(f).map((x) => x * view.apart * 1.6)), kind: f === 0 ? 'slate' : 'tan' });
      viewDir = [0.62, 0.38, 0.69];
    } else {
      // the prolate rhombohedron (its two pieces) beside the oblate one, each centred on its own middle
      const M = frame(0), w = WALLS[0], ob = box(wallRows(w));
      const mid = (P) => P.reduce((s, p) => s.map((x, k) => x + p[k] / P.length), [0, 0, 0]);
      const cp = mid(box(M)), co = mid(ob), gap = 1.9;
      const toL = cp.map((x, k) => -x + (k === 0 ? -gap : 0)), toR = co.map((x, k) => -x + (k === 0 ? gap : 0));
      pieces.push({ P: shift(H0.map((u) => mapBy(M, u)), toL), kind: 'tan' }, { P: shift(W0.map((u) => mapBy(M, u)), toL), kind: 'glass' });
      pieces.push({ P: shift(ob, toR), kind: 'slate' });
      viewDir = [0.15, 0.35, 1];
    }

    const tris = {}, segs = { solid: [], glass: [], faint: [] }, all = [];
    for (const pc of pieces) {
      const faces = pc.flat ? [[0, 1, 2]] : hullFaces(pc.P);
      for (const p of pc.P) all.push(p);
      for (const fc of faces) {
        for (let t = 1; t + 1 < fc.length; t++) (tris[pc.kind] ??= []).push(...pc.P[fc[0]], ...pc.P[fc[t]], ...pc.P[fc[t + 1]]);
        if (pc.flat) continue;
        const bucket = pc.kind === 'faint' ? 'faint' : pc.kind === 'glass' ? 'glass' : 'solid';
        for (let e = 0; e < fc.length; e++) segs[bucket].push(...pc.P[fc[e]], ...pc.P[fc[(e + 1) % fc.length]]);
      }
      drawn[pc.kind] = (drawn[pc.kind] ?? 0) + 1;
    }
    const lo = [0, 1, 2].map((k) => Math.min(...all.map((p) => p[k]))), hi = [0, 1, 2].map((k) => Math.max(...all.map((p) => p[k])));
    centre = lo.map((x, k) => (x + hi[k]) / 2);
    radius = Math.max(...all.map((p) => Math.hypot(...p.map((x, k) => x - centre[k]))));
    if (!skeleton) {
      // glass after the solids, so the solids show through it
      for (const kind of ['tan', 'slate', 'guide', 'faint', 'glass']) {
        if (!tris[kind]) continue;
        const g = new THREE.BufferGeometry();
        g.setAttribute('position', new THREE.Float32BufferAttribute(tris[kind], 3));
        g.computeVertexNormals();
        const mesh = new THREE.Mesh(g, look(kind));
        mesh.renderOrder = ['faint', 'glass', 'guide'].includes(kind) ? 1 : 0;
        group.add(mesh);
      }
    }
    const lines = (pos, color, width, o) => {
      if (!pos.length) return;
      const lg = new LineSegmentsGeometry();
      lg.setPositions(pos);
      const lm = new LineMaterial({ color, linewidth: width, transparent: o < 1, opacity: o, depthWrite: o >= 1 });
      lineMats.push(lm);
      const line = new LineSegments2(lg, lm);
      line.frustumCulled = false;
      group.add(line);
    };
    lines(segs.solid, skeleton ? 0xffffff : EDGE, 2, 1);
    lines(segs.glass, GLASS_EDGE, 1.5, skeleton ? 0.9 : 0.6);
    lines(segs.faint, GLASS_EDGE, 1.5, 0.35);
    for (const x of extra) lines(x.segs, x.color, x.width, x.opacity);
    renderPanel();
  }
  // a margin of 1.2 keeps the solids clear of the side buttons on a phone
  const fit = (dir = null) => fitView(centre, radius * 1.2, dir, true);
  const fitStart = () => fit(viewDir);

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldheptaNetworks-panel';
  panel.className = 'qc-panel';
  panel.innerHTML = `
    <div class="w4d-row w4d-options hn-theorems">${THEOREM_KEYS.map((k) => `<button type="button" data-hn-theorem="${k}"></button>`).join('')}</div>
    <div class="w4d-row w4d-options hn-steps"></div>
    <div class="w4d-row ch-param-caption hn-caption" aria-live="polite"></div>
    <div class="w4d-row w4d-options hn-wall-row"><button type="button" data-hn-prev></button><button type="button" data-hn-next></button></div>
    <div class="w4d-row hn-apart-row"><label class="hull-pick"><span class="hn-apart-label"></span> <input type="range" class="st-slider" data-hn-apart min="0" max="1000" step="1"></label></div>
    <div class="w4d-row st-note hn-note fold"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'heptaNetworks');
  const stepsRow = panel.querySelector('.hn-steps'), apartInput = panel.querySelector('[data-hn-apart]');
  const prevBtn = panel.querySelector('[data-hn-prev]'), nextBtn = panel.querySelector('[data-hn-next]');
  panel.querySelector('.hn-note').addEventListener('click', (e) => e.currentTarget.classList.toggle('open'));
  const press = (b, on) => { b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); };
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const th = THEOREMS[view.theorem];
    panel.querySelector('.hn-theorems').hidden = THEOREM_KEYS.length < 2;
    panel.querySelectorAll('[data-hn-theorem]').forEach((b) => { b.textContent = THEOREMS[b.dataset.hnTheorem].label; press(b, b.dataset.hnTheorem === view.theorem); });
    if (stepsRow.dataset.theorem !== view.theorem) {
      stepsRow.dataset.theorem = view.theorem;
      stepsRow.innerHTML = th.steps.map((s) => `<button type="button" data-hn-step="${s}"></button>`).join('');
    }
    stepsRow.querySelectorAll('[data-hn-step]').forEach((b) => { b.textContent = say(`step.${b.dataset.hnStep}`); press(b, b.dataset.hnStep === view.step); });
    panel.querySelector('.hn-caption').textContent = say(`caption.${view.step}`, view.step === 'wall' ? view.wall : 0);
    panel.querySelector('.hn-wall-row').hidden = view.step !== 'wall';
    prevBtn.textContent = say('prev'); nextBtn.textContent = say('next');
    panel.querySelector('.hn-apart-row').hidden = view.step !== 'centre';
    panel.querySelector('.hn-apart-label').textContent = say('apart');
    apartInput.value = String(Math.round(view.apart * 1000));
    panel.querySelector('.hn-note').textContent = say(`note.${view.step}`);
  }
  panel.querySelector('.hn-theorems').addEventListener('click', (e) => {
    const k = e.target.closest('[data-hn-theorem]')?.dataset.hnTheorem;
    if (!k || k === view.theorem) return;
    view.theorem = k; view.step = THEOREMS[k].steps[0]; save(); draw(); fitStart();
  });
  stepsRow.addEventListener('click', (e) => {
    const s = e.target.closest('[data-hn-step]')?.dataset.hnStep;
    if (!s || s === view.step) return;
    view.step = s; save(); draw(); fitStart();
  });
  const stepWall = (d) => { view.wall = (view.wall + d + WALLS.length) % WALLS.length; save(); draw(); fitStart(); };
  prevBtn.addEventListener('click', () => stepWall(-1));
  nextBtn.addEventListener('click', () => stepWall(1));
  apartInput.addEventListener('input', () => { view.apart = Number(apartInput.value) / 1000; save(); draw(); });
  apartInput.addEventListener('change', () => fit());
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  return {
    group,
    meshes: () => [],
    handleTap: () => false,
    /** ?open=heptanet:<theorem> and tool:heptaNetworksWorld:<theorem>: that theorem's view (only sixd so far). */
    setChain(key) {
      if (!THEOREM_KEYS.includes(key) || key === view.theorem) return;
      view.theorem = key; view.step = THEOREMS[key].steps[0]; save();
      if (active) { draw(); fitStart(); }
    },
    setActive(on) {
      if (on === active) return;
      active = on;
      group.visible = on;
      if (!on) { panel.classList.remove('visible'); clear(); return; }
      draw();
      fitStart();
    },
    resetView() { Object.assign(view, DEFAULT); save(); if (active) { draw(); fitStart(); } },
    setSkeleton(on) { if (on !== skeleton) { skeleton = on; if (active) draw(); } },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return true; },
    clear() {},
    /** For the browser tests (?probe): what is shown. */
    probe: () => ({ ...view, drawn: { ...drawn }, radius, phi: PHI, walls: WALLS.length, meshes: group.children.filter((c) => c.isMesh).length,
      glass: group.children.filter((c) => c.isMesh && c.material.transparent).length, lineWidths: lineMats.map((m) => m.linewidth),
      caption: panel.querySelector('.hn-caption').textContent }),
  };
}
