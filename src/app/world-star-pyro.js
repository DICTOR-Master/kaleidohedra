// Star Pyrochlores (DICTO 2026-12-16: "an app page for both together with the new breathing pyrochlores from yesterday"; names his).
// Four corner-sharing networks of tetrahedra, from star-pyro-data.js (exact geometry, generated and checked in k-research
// studies/2026-12-14-to-pyrochlore/scripts/app_data_star_pyro.py):
//   tt   Star Pyrochlore: stars of a truncated tetrahedron core and four DICTO heptahedra (gold) and small tetrahedra (blue), 5 : 1.
//        Fill the grooves: each star's six grooves are small tetrahedra, closing it into a whole tetrahedron. Cages: the large and
//        small cages (see-through) that with the stars and small tetrahedra fill space exactly.
//   to   TO Star Pyrochlore: stars of a truncated octahedron core and four heptahedra, 6 : 1. Fill the grooves: six wedges.
//   hex  the hexagon pyrochlore of the truncated octet (TO and TT through hexagons), 2 : 1;
//   space the TT stars, up (gold) and turned over (amber), fill space with the small tetrahedra (blue): the quarter cubic
//        honeycomb grouped into stars (k-research heptahedron-rings star_pair_exact.py, exact; Föppl 1914).
//   tri  the triangle pyrochlore (CO and TT through triangles), 5 : 4. Each shown half at a time (DICTO: "could show half the
//        network at a time"): the up half, the down half, or both (both: a stella octangula at every truncated octahedron),
//        the cells see-through behind.
// Controls: Pull apart (each piece out from the middle along its own centre), One star (tt, to). Words: i18n starPyro.*.
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import DATA from './star-pyro-data.js';
import { t } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';

export const STAR_PYRO_NETS = ['tt', 'to', 'hex', 'tri', 'space'];
export const STAR_PYRO_HALVES = ['up', 'down', 'both'];
// stars gold, small tetrahedra blue (D3); the grooves' fill a deeper gold; cages and cells see-through
export const STAR_PYRO_COLOURS = { core: 0xf2b632, coreTO: 0xf2b632, limb: 0xffd36e, coreD: 0xc97f1e, limbD: 0xe09a3a, small: 0x3f8fe0, groove: 0xc98a1c, wedge: 0xc98a1c,
  pyroK: 0xffc857, pyroT: 0x3f8fe0, cageL: 0xb8c4d6, cageS: 0x7fd1c4, cellTO: 0xd2b27a, cellCO: 0xeee6d0, cellTTu: 0x8a9bb0, cellTTd: 0x8a9bb0 };
const GLASS_KINDS = new Set(['cageL', 'cageS', 'cellTO', 'cellCO', 'cellTTu', 'cellTTd']);
const GLASS = 0.22, EDGE = 0x0b1220, GLASS_EDGE = 0xe8eefc;
const SCALE = 0.25;   // scene units per data unit
const VIEW_DIR = [0.55, 0.42, 1];
const lang = () => getSettings().language;
const toScene = (p) => [p[0] * SCALE, p[2] * SCALE, -p[1] * SCALE];
const dist2 = (a, b) => (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2;

/** The pieces of one view: { pieces, mid } (mid: the middle the pieces are pulled from). */
export function starPyroPieces(v) {
  const N = DATA[v.net];
  let pieces;
  if (v.net === 'space') {
    pieces = N.base;
  } else if (v.net === 'tt' || v.net === 'to') {
    pieces = [...N.base, ...(v.fill ? N.fill : []), ...(v.net === 'tt' && v.cages ? N.cages : [])];
    if (v.one) {
      // the middle star, its four small tetrahedra and (filled) its grooves; with cages, the eight cages round it
      const stars = N.base.filter((p) => p.k !== 'small' && p.k !== 'limb');
      const c = stars.reduce((b, p) => (dist2(p.g, [0, 0, 0]) < dist2(b.g, [0, 0, 0]) ? p : b)).g;
      const smalls = N.base.filter((p) => p.k === 'small').sort((a, b) => dist2(a.g, c) - dist2(b.g, c)).slice(0, 4);
      pieces = pieces.filter((p) => (p.k === 'small' ? smalls.includes(p) : GLASS_KINDS.has(p.k) || dist2(p.g, c) < 1e-6));
    }
  } else {
    pieces = [...(v.half !== 'down' ? N.up : []), ...(v.half !== 'up' ? N.down : []), ...(v.cells ? N.cells : [])];
  }
  return { pieces, mid: [0, 0, 0] };
}
/** For the wizard's preview: the middle TT star's corners. */
export function starPyroPreviewPoints() {
  return DATA.tt.base.filter((p) => p.k !== 'small' && dist2(p.g, [0, 0, 0]) < 1e-6).flatMap((p) => p.v.map(toScene));
}

export function createStarPyroWorld({ scene, fitView = () => {} }) {
  const STORAGE_KEY = storageKey('star-pyro-world');
  const group = new THREE.Group();
  group.visible = false;
  scene.add(group);
  const DEFAULT = { net: 'tt', fill: false, cages: false, one: false, half: 'up', cells: true, apart: 0 };
  const view = { ...DEFAULT };
  try {
    const d = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null');
    if (STAR_PYRO_NETS.includes(d?.net)) view.net = d.net;
    if (STAR_PYRO_HALVES.includes(d?.half)) view.half = d.half;
    for (const k of ['fill', 'cages', 'one', 'cells']) if (typeof d?.[k] === 'boolean') view[k] = d[k];
    if (Number.isFinite(d?.apart)) view.apart = Math.max(0, Math.min(1, d.apart));
  } catch { /* corrupt or blocked storage: defaults */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(view)); } catch { /* best-effort */ } };
  let active = false, skeleton = false, opacity = 1, radius = 1, centre = [0, 0, 0], drawn = {};
  const mats = Object.fromEntries(Object.entries(STAR_PYRO_COLOURS).map(([k, c]) => [k, new THREE.MeshStandardMaterial({ color: c, flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05 })]));
  const lineMats = [];
  function clear() {
    for (const c of [...group.children]) { group.remove(c); c.geometry.dispose(); }
    lineMats.splice(0).forEach((m) => m.dispose());
  }
  function setLook(m, glass) {
    const o = glass ? Math.min(GLASS, opacity) : opacity, see = o < 1;
    m.transparent = see; m.opacity = o; m.depthWrite = !see;
    m.userData.hollow = see;
    m.needsUpdate = true;
  }
  const isStar = () => view.net === 'tt' || view.net === 'to';

  function draw() {
    clear();
    drawn = {};
    if (!active) return;
    const { pieces, mid } = starPyroPieces(view);
    const tris = {}, solidSegs = [], glassSegs = [], all = [];
    const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
    for (const p of pieces) {
      const off = p.g.map((x, k) => (x - mid[k]) * view.apart * 0.6);
      const V = p.v.map((q) => toScene(q.map((x, k) => x + off[k])));
      const T = (tris[p.k] ??= []);
      for (const f of p.f) for (let i = 1; i + 1 < f.length; i++) T.push(...V[f[0]], ...V[f[i]], ...V[f[i + 1]]);
      const segs = GLASS_KINDS.has(p.k) ? glassSegs : solidSegs;
      const seen = new Set();
      for (const f of p.f) f.forEach((a, i) => {
        const b = f[(i + 1) % f.length], key = a < b ? `${a},${b}` : `${b},${a}`;
        if (!seen.has(key)) { seen.add(key); segs.push(...V[a], ...V[b]); }
      });
      for (const q of V) { all.push(q); q.forEach((x, k) => { lo[k] = Math.min(lo[k], x); hi[k] = Math.max(hi[k], x); }); }
      drawn[p.k] = (drawn[p.k] ?? 0) + 1;
    }
    centre = lo.map((x, k) => (x + hi[k]) / 2);
    radius = Math.max(...all.map((q) => Math.sqrt(dist2(q, centre))));
    if (!skeleton) {
      // solids first, then glass, so the glass lies over what it holds
      const kinds = Object.keys(tris).sort((a, b) => GLASS_KINDS.has(a) - GLASS_KINDS.has(b));
      for (const k of kinds) {
        const g = new THREE.BufferGeometry();
        g.setAttribute('position', new THREE.Float32BufferAttribute(tris[k], 3));
        g.computeVertexNormals();
        setLook(mats[k], GLASS_KINDS.has(k));
        const m = new THREE.Mesh(g, mats[k]);
        if (GLASS_KINDS.has(k)) m.renderOrder = 1;
        group.add(m);
      }
    }
    for (const [segs, glass] of [[solidSegs, false], [glassSegs, true]]) {
      if (!segs.length) continue;
      const lg = new LineSegmentsGeometry();
      lg.setPositions(segs);
      const see = glass && !skeleton;
      const lm = new LineMaterial({ color: skeleton ? 0xffffff : see ? GLASS_EDGE : EDGE, linewidth: see ? 1 : 1.5, transparent: see, opacity: see ? 0.35 : 1, depthWrite: !see });
      lineMats.push(lm);
      const line = new LineSegments2(lg, lm);
      line.frustumCulled = false;
      group.add(line);
    }
    renderPanel();
  }
  const fit = () => fitView(centre, radius * 1.15, null, true);
  const fitStart = () => fitView(centre, radius * 1.15, VIEW_DIR, true);

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldstarPyro-panel';
  panel.className = 'qc-panel';
  panel.innerHTML = `
    <div class="w4d-row w4d-options sp-nets">${STAR_PYRO_NETS.map((k) => `<button type="button" data-sp-net="${k}"></button>`).join('')}</div>
    <div class="w4d-row ch-param-caption sp-caption" aria-live="polite"></div>
    <div class="w4d-row w4d-options sp-star-row"><button type="button" data-sp-fill></button><button type="button" data-sp-cages></button><button type="button" data-sp-one></button></div>
    <div class="w4d-row w4d-options sp-half-row">${STAR_PYRO_HALVES.map((k) => `<button type="button" data-sp-half="${k}"></button>`).join('')}<button type="button" data-sp-cells></button></div>
    <div class="w4d-row"><label class="hull-pick"><span class="sp-apart-label"></span> <input type="range" class="st-slider" data-sp-apart min="0" max="1000" step="1"></label></div>
    <div class="w4d-row st-note sp-note fold"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'starPyro');
  const apartInput = panel.querySelector('[data-sp-apart]');
  const fillBtn = panel.querySelector('[data-sp-fill]'), cagesBtn = panel.querySelector('[data-sp-cages]'), oneBtn = panel.querySelector('[data-sp-one]'), cellsBtn = panel.querySelector('[data-sp-cells]');
  panel.querySelector('.sp-note').addEventListener('click', (e) => e.currentTarget.classList.toggle('open'));
  const press = (b, on) => { b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); };
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang();
    panel.querySelectorAll('[data-sp-net]').forEach((b) => { b.textContent = t(`starPyro.net.${b.dataset.spNet}`, L); press(b, b.dataset.spNet === view.net); });
    panel.querySelector('.sp-caption').textContent = t(`starPyro.caption.${view.net}`, L);
    panel.querySelector('.sp-star-row').hidden = !isStar();
    panel.querySelector('.sp-half-row').hidden = isStar() || view.net === 'space';
    fillBtn.textContent = t('starPyro.fill', L); press(fillBtn, view.fill);
    cagesBtn.textContent = t('starPyro.cages', L); press(cagesBtn, view.cages); cagesBtn.hidden = view.net !== 'tt';
    oneBtn.textContent = t('starPyro.one', L); press(oneBtn, view.one);
    panel.querySelectorAll('[data-sp-half]').forEach((b) => { b.textContent = t(`starPyro.half.${b.dataset.spHalf}`, L); press(b, b.dataset.spHalf === view.half); });
    cellsBtn.textContent = t('starPyro.cells', L); press(cellsBtn, view.cells);
    panel.querySelector('.sp-apart-label').textContent = t('starPyro.apart', L);
    apartInput.value = String(Math.round(view.apart * 1000));
    panel.querySelector('.sp-note').textContent = t(`starPyro.note.${view.net}`, L);
  }
  panel.querySelector('.sp-nets').addEventListener('click', (e) => {
    const k = e.target.closest('[data-sp-net]')?.dataset.spNet;
    if (!k || k === view.net) return;
    view.net = k; save(); draw(); fitStart();
  });
  panel.querySelector('.sp-half-row').addEventListener('click', (e) => {
    const k = e.target.closest('[data-sp-half]')?.dataset.spHalf;
    if (!k || k === view.half) return;
    view.half = k; save(); draw();
  });
  const toggle = (b, key, refit) => b.addEventListener('click', () => { view[key] = !view[key]; save(); draw(); if (refit) fit(); });
  toggle(fillBtn, 'fill'); toggle(cagesBtn, 'cages'); toggle(oneBtn, 'one', true); toggle(cellsBtn, 'cells');
  apartInput.addEventListener('input', () => { view.apart = Number(apartInput.value) / 1000; save(); draw(); });
  apartInput.addEventListener('change', () => fit());
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  return {
    group,
    meshes: () => [],
    handleTap: () => false,
    /** ?open=starPyro:<tt|to|hex|tri> and tool:starPyroWorld:<the same>: that network. */
    setChain(net) {
      if (!STAR_PYRO_NETS.includes(net) || net === view.net) return;
      view.net = net; save();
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
    probe: () => ({ ...view, drawn: { ...drawn }, radius, meshes: group.children.filter((c) => c.isMesh).length,
      glass: group.children.filter((c) => c.isMesh && c.material.transparent).length }),
  };
}
