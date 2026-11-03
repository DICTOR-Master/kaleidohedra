// Dual-Pair Cycles (DICTO's question, 2026-11-03: "similar interactions with the other Platonic solids with their duals through the
// dimensions"; paper #91, study studies/2026-11-03-dual-pairs-dimensions; design approved by DICTO 2026-11-03, "yes to all"): a
// Polyhedraverse world in the 3D+ wizard. Three pairs in D·I·C·T·O order (Dodecahedron–Icosahedron, Cube–Octahedron, Tetrahedron)
// and three views:
//   Sweep        one big slider at the bottom with the nine stations evenly spaced (free movement between them, μ piecewise linear),
//                cut S(μ) = P ∩ μP* or wrap H(μ) = conv(P ∪ μP*); the station names follow the toggle (cuboctahedron on cut, RD on wrap);
//                the golden stations' ticks and names gold; the camera framed on P (cut) or on the wrap's largest hull, so the solid
//                is seen changing inside a still frame; the ∞ player plays the sweep station to station.
//   Nested cycle a Dual Vision film: each station inside the next, the current one solid (gold), the ones round it see-through crystal,
//                the film zooming into each turn for ever (Unwrap) or out (Wrap); a station strip shows the whole cycle, which links
//                touch and the closing factor. D·I: DICTO's polar Dharma cycle (φ³) with OG and the Lesser / Greater Golden OG (DICTO's
//                names), and the golden cycle (φ); C·O: cube ⊂ RD ⊂ 2·TO ⊂ 2·cube (2) and the golden cycle (φ); T·T: the golden cycle (φ⁶).
//   4D slice     the slice moving through a 4D honeycomb that switches with the side: C·O, cube side the rectified tesseractic
//                honeycomb (Golden Cut Cubes + octahedra), octahedron side the 24-cell honeycomb (Icosaxes + Unborn Axes at 1/φ²);
//                T·T the tesseractic honeycomb; tiles pulled apart 10 %, a small diagram of where the slice sits. Not for D·I (no
//                periodic version).
// Faces on P's planes green (the app's piece colour), on μP*'s violet; golden stations gold. Drawn to the render standard: solid
// faces with polygon offset, crisp screen-space edges ≥ 1.5 px. Geometry: dual-cycles-geometry.js. Words: i18n dpc.*.
// ?open=dualcycles:<DI|CO|TT>[:<sweep|cycle|slice>] opens it (paper #91's View in app).
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { ROOF_FOLD_WORLD_SCALE as WS } from '../krp-core/src/geometry-extensions/roof-fold.js';
import { t } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';
import { createInfinityPlayer } from './infinity-player.js';
import { mountWireframePreview } from './wireframe-preview.js';
import {
  PAIRS, STATIONS, GOLDEN, PAIR_INFO, pair, stationMu, MU_EXACT, prettyExact, section, hull, ogSolid, OG_AT, OG_EXACT,
  radius, CYCLES, buildCycle, SLICE_PAIRS, TT_SLICE_F, ttMuStar, ttMuP, coSlice, coSliceTiles, ttSliceTiles, sliceDiagram,
} from './dual-cycles-geometry.js';

export const DPC_VIEWS = ['sweep', 'cycle', 'slice'];
const GREEN = 0x5ee233, VIOLET = 0x9a6cf0, GOLD = 0xd9a520, CRYSTAL = 0xbcd7ff, EDGE = 0x0b1220;
const STEP_SECONDS = 1.4, PAUSE_MS = 900, SNAP = 0.08;
const VIEW_DIR = { DI: [1, 0.55, 1.35], CO: [1, 0.62, 1.45], TT: [1.25, 0.5, 0.75] };
const lang = () => getSettings().language;
const PRESET = { view: 'sweep', pair: 'CO', mode: 'cut', s: 3, slice: { CO: 5, TT: 1 }, cycle: { DI: 'dharma', CO: 'rdto', TT: 'golden' }, og: 'og' };

// ---- names ----
/** The name of a sweep station on the cut side (the section S(μ)). */
export function cutName(key, st, L) {
  const { P, Pstar } = PAIR_INFO[key];
  const polar = (s) => (key === 'TT' ? t('dpc.polar', L, { name: s }) : s);
  switch (st) {
    case 'Pstar': return polar(t(`ar.solid.${Pstar}`, L));
    case 'P': return t(`ar.solid.${P}`, L);
    case 'As': return polar(t(`poly.gcut.arch.${Pstar}`, L));
    case 'A': return t(`poly.gcut.arch.${P}`, L);
    case 'rect': return key === 'TT' ? t('ar.solid.octahedron', L) : t(`dpc.n.${key === 'CO' ? 'cuboctahedron' : 'icosidodecahedron'}`, L);
    case 'Ls': case 'Gs': {
      const g = st === 'Ls' ? 'lesser' : 'greater';
      if (key === 'CO') return t(`poly.gcut.oct.${g}`, L);
      return polar(t(`poly.gcut.name.${g}`, L, { solid: t(`ar.solid.${Pstar}`, L) }));
    }
    default: return t(`poly.gcut.name.${st === 'L' ? 'lesser' : 'greater'}`, L, { solid: t(`ar.solid.${P}`, L) });
  }
}
/** The name of a sweep station on the wrap side (the hull H(μ), μ times the polar of the section). */
export function wrapName(key, st, L) {
  const { P, Pstar } = PAIR_INFO[key];
  const CAT = { CO: { As: 'tetrakisHexahedron', A: 'triakisOctahedron', rect: 'rhombicDodecahedron' },
    DI: { As: 'pentakisDodecahedron', A: 'triakisIcosahedron', rect: 'rhombicTriacontahedron' },
    TT: { As: 'triakisTetrahedron', A: 'triakisTetrahedron' } };
  if (st === 'Pstar') return t(`ar.solid.${P}`, L);
  if (st === 'P') return key === 'TT' ? t('dpc.polar', L, { name: t('ar.solid.tetrahedron', L) }) : t(`ar.solid.${Pstar}`, L);
  if (key === 'TT' && st === 'rect') return t('ar.solid.cube', L);
  if (CAT[key][st]) return t(`dpc.n.${CAT[key][st]}`, L);
  return t('dpc.dualOf', L, { name: cutName(key, st, L) });
}
const tickName = (key, st, mode, L) => (mode === 'wrap' ? wrapName(key, st, L) : cutName(key, st, L));
/** A cycle station's name ('S:rect', 'H:As', 'Q:og' …). */
function stationName(key, id, L) {
  const [kind, st] = id.split(':');
  if (kind === 'Q') return t(`dpc.og.${st}`, L);
  return kind === 'S' ? cutName(key, st, L) : wrapName(key, st, L);
}
const fmt = (x, n = 4) => (Math.abs(x - Math.round(x)) < 1e-12 ? String(Math.round(x)) : x.toFixed(n));

export function createDualCyclesWorld({ scene, fitView = () => {}, showHudPrompt = () => {}, onChange = () => {} }) {
  const STORAGE_KEY = storageKey('dualcycles');
  const group = new THREE.Group(); group.visible = false; scene.add(group);
  const view = structuredClone(PRESET);
  function read(d) {
    if (!d) return;
    if (DPC_VIEWS.includes(d.view)) view.view = d.view;
    if (PAIRS.includes(d.pair)) view.pair = d.pair;
    if (d.mode === 'cut' || d.mode === 'wrap') view.mode = d.mode;
    if (Number.isFinite(d.s)) view.s = Math.min(8, Math.max(0, d.s));
    for (const k of SLICE_PAIRS) if (Number.isFinite(d.slice?.[k])) view.slice[k] = d.slice[k];
    for (const k of PAIRS) if (CYCLES[k].some((c) => c.id === d.cycle?.[k])) view.cycle[k] = d.cycle[k];
    if (OG_AT[d.og]) view.og = d.og;
  }
  try { read(JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null')); } catch { /* the preset */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify({ version: 1, ...view })); } catch { /* best-effort */ } };

  let active = false, skeleton = false, opacity = 1, pickTargets = [];
  const lineMats = [];
  const solidMat = () => new THREE.MeshStandardMaterial({ vertexColors: true, flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.5, metalness: 0.08 });
  function disposeTree(o) {
    o.traverse((c) => { c.geometry?.dispose(); if (c.material && !lineMats.includes(c.material)) c.material.dispose(); });
  }
  function clear() {
    for (const c of [...group.children]) { group.remove(c); disposeTree(c); }
    lineMats.splice(0).forEach((m) => m.dispose());
    pickTargets = [];
    group.scale.setScalar(1);
  }
  const col = new THREE.Color();
  const famColour = (fam, current) => (fam === 'P' ? (current ? GOLD : GREEN) : fam === 'S' ? VIOLET : current ? GOLD : GREEN);
  /** A solid as a mesh (+ edges) under `parent`. colours: 'sweep' (by plane family; a wrap face's corners by where they come from),
   *  'current' (the cycle's current station: μP*'s planes violet, the rest gold), 'crystal' (see-through glass). */
  function solidObject(sol, look, { offset = [0, 0, 0], k = 1, label = '' } = {}) {
    const obj = new THREE.Group();
    const pos = [], cols = [], edges = [], seen = new Set();
    const P = (v) => [(v[0] * k + offset[0]) * WS, (v[1] * k + offset[1]) * WS, (v[2] * k + offset[2]) * WS];
    for (const f of sol.faces) {
      const L = f.loop.map(P);
      const vc = L.map((_, i) => {
        if (look === 'crystal') return CRYSTAL;
        if (look === 'current') return f.fam === 'S' ? VIOLET : GOLD;
        if (f.tags && f.fam === 'H') return f.tags[i] === 'P' ? GREEN : VIOLET;
        return famColour(f.fam, false);
      });
      for (let i = 1; i + 1 < L.length; i++) for (const q of [0, i, i + 1]) { pos.push(...L[q]); col.setHex(vc[q]); cols.push(col.r, col.g, col.b); }
      L.forEach((a, i) => {
        const b = L[(i + 1) % L.length], kk = [a, b].map((v) => v.map((x) => x.toFixed(5)).join(',')).sort().join('|');
        if (!seen.has(kk)) { seen.add(kk); edges.push(...a, ...b); }
      });
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    g.setAttribute('color', new THREE.Float32BufferAttribute(cols, 3));
    g.computeVertexNormals();
    const glass = look === 'crystal';
    const m = solidMat();
    if (glass) { m.transparent = true; m.opacity = 0.1; m.depthWrite = false; m.polygonOffset = false; m.userData.hollow = true; }
    else if (opacity < 1) { m.transparent = true; m.opacity = opacity; m.depthWrite = false; }
    m.userData.baseOpacity = m.opacity;
    const mesh = new THREE.Mesh(g, m);
    mesh.visible = !skeleton;
    mesh.userData = { kind: 'dpc', label };
    if (glass) mesh.renderOrder = 2;
    obj.add(mesh);
    if (!glass || !skeleton) pickTargets.push(mesh);
    const lg = new LineSegmentsGeometry(); lg.setPositions(edges);
    const lm = new LineMaterial({ color: skeleton ? 0xe8f0ff : glass ? 0xc3d9fa : EDGE, linewidth: glass ? 1.5 : 2, transparent: glass, opacity: glass ? 0.8 : 1, depthWrite: !glass });
    lm.userData.baseOpacity = lm.opacity;
    lineMats.push(lm);
    const ln = new LineSegments2(lg, lm); ln.frustumCulled = false; if (glass) ln.renderOrder = 3;
    obj.add(ln);
    obj.userData = { mesh, line: ln };
    return obj;
  }

  // ---- the sweep ----
  // s in [0, 8]: the nine stations evenly spaced; μ piecewise linear between neighbouring stations.
  const muAt = (key, s) => { const i = Math.min(7, Math.floor(s)), f = s - i; return stationMu(key, STATIONS[i]) * (1 - f) + stationMu(key, STATIONS[i + 1]) * f; };
  const stationAt = (s) => (Math.abs(s - Math.round(s)) < 1e-9 ? STATIONS[Math.round(s)] : null);
  let sweepSolid = null;
  function drawSweep() {
    const key = view.pair, mu = muAt(key, view.s), S = section(key, mu);
    sweepSolid = view.mode === 'cut' ? S : hull(key, mu, S);
    group.add(solidObject(sweepSolid, 'sweep', { label: '' }));
  }
  const sweepReach = (key, mode) => { const p = pair(key); return mode === 'cut' ? Math.sqrt(p.R2) : p.R2 * Math.sqrt(p.Rs2); };

  // ---- the nested cycle: a Dual Vision film ----
  // g: the film's place, a real number; station i = g mod n, turn ⌊g/n⌋ (each turn the closing factor F smaller inwards). At g = k
  // station k is solid, the stations outside it (one full turn out) crystal; between k and k + 1 station k + 1 turns from crystal to
  // solid. The scene is scaled so the current station keeps one size: the film zooms into each turn. Unwrap ▶ runs inwards.
  let cyc = null, copies = [];
  const film = { on: false, dir: 0, g: 0, pauseUntil: 0, last: 0, raf: 0, lastDir: 1, fresh: true };   // fresh: start the cycle at its opening station
  const cycleNow = () => CYCLES[view.pair].find((c) => c.id === view.cycle[view.pair]) ?? CYCLES[view.pair][0];
  function drawCycle() {
    cyc = buildCycle(view.pair, cycleNow().id, view.og);
    if (film.fresh) { film.g = cycleNow().start ?? 0; film.fresh = false; }
    const L = lang(), n = cyc.stations.length;
    copies = [];
    for (let c = 0; c < 3; c++) for (let i = 0; i < n; i++) {
      const st = cyc.stations[i], name = stationName(view.pair, st.id, L);
      const holder = new THREE.Group();
      const solid = solidObject(st.solid, 'current', { label: name }), glass = solidObject(st.solid, 'crystal', { label: name });
      holder.add(solid, glass); group.add(holder);
      copies.push({ i, c, holder, solid, glass });
    }
    applyFilm();
  }
  const mod = (x, n) => ((x % n) + n) % n;
  const radiusAtIndex = (j) => { const n = cyc.stations.length, i = mod(j, n), turn = Math.floor(j / n); return radius(cyc.stations[i].solid) * cyc.closure ** turn; };
  function applyFilm() {
    if (!cyc) return;
    const n = cyc.stations.length, k = Math.floor(film.g + 1e-9), f = film.g - k, T = Math.floor(k / n);
    const rNow = Math.exp(Math.log(radiusAtIndex(k)) * (1 - f) + Math.log(radiusAtIndex(k + 1)) * f);
    const zoom = 1 / rNow;
    group.scale.setScalar(zoom);
    for (const cp of copies) {
      const turn = T + cp.c - 1, j = cp.i + n * turn, sc = cyc.closure ** turn;
      cp.holder.scale.setScalar(sc);
      const rr = radius(cyc.stations[cp.i].solid) * sc * zoom;   // its size on screen, the current station's being 1
      const far = Math.min(1, Math.max(0, (2.6 - rr) / 0.6));     // shells far outside the frame fade away
      const showSolid = j === k || (j === k + 1 && f > 1e-6), showGlass = j > k && j <= k + n;
      let so = j === k ? 1 : j === k + 1 ? f : 0, go = j === k + 1 ? (1 - f) : 1;
      setLook(cp.solid, showSolid && !skeleton ? so : 0, showSolid);
      setLook(cp.glass, go * far, showGlass && far > 0.01);
    }
  }
  function setLook(obj, o, visible) {
    const { mesh, line } = obj.userData;
    obj.visible = visible;
    if (!visible) return;
    const m = mesh.material, lm = line.material;
    const solidLook = !m.userData.hollow;
    if (solidLook) {
      const op = Math.min(o, opacity);
      m.transparent = op < 1; m.opacity = op; m.depthWrite = op >= 1;
      lm.transparent = o < 1; lm.opacity = skeleton ? 1 : Math.max(0.15, o);
    } else { m.opacity = m.userData.baseOpacity * o; lm.opacity = lm.userData.baseOpacity * o; }
    mesh.visible = !skeleton;
  }
  function tick(now) {
    film.raf = 0;
    if (!active || !film.on) return;
    const dt = film.last ? Math.min(0.1, (now - film.last) / 1000) : 0; film.last = now;
    if (film.dir && now >= film.pauseUntil) {
      if (view.view === 'cycle') {
        const before = film.g; film.g -= film.dir * dt / STEP_SECONDS;
        const crossed = film.dir < 0 ? Math.floor(film.g) > Math.floor(before) : Math.ceil(film.g) < Math.ceil(before);
        if (crossed) { film.g = film.dir < 0 ? Math.floor(film.g) : Math.ceil(film.g); film.pauseUntil = now + PAUSE_MS; }
        applyFilm(); readouts();
      } else {
        const max = trackMax(), before = trackPos(); let s = before + film.dir * dt / STEP_SECONDS;
        const crossed = film.dir > 0 ? Math.floor(s) > Math.floor(before) : Math.ceil(s) < Math.ceil(before);
        if (crossed) { s = film.dir > 0 ? Math.floor(s) : Math.ceil(s); film.pauseUntil = now + PAUSE_MS; }
        if (s > max + 1e-9) s = 0; else if (s < -1e-9) s = max;   // the sweep runs on round: from P back to the dual end
        setTrackPos(s, false);
      }
    }
    film.raf = requestAnimationFrame(tick);
  }
  function setFilm(dir) {
    if (film.dir) film.lastDir = film.dir;
    if (dir === film.dir && film.on) dir = 0;
    film.dir = dir; film.on = film.on || dir !== 0; film.last = 0;
    if (!film.raf && film.on) film.raf = requestAnimationFrame(tick);
    renderPanel();
  }
  function stopFilm() { film.on = false; film.dir = 0; if (film.raf) cancelAnimationFrame(film.raf); film.raf = 0; }

  // ---- the 4D slice ----
  const sliceMax = () => (view.pair === 'TT' ? TT_SLICE_F.length - 1 : 8);
  const ttF = (s) => { const i = Math.min(TT_SLICE_F.length - 2, Math.floor(s)), f = s - i; return TT_SLICE_F[i] * (1 - f) + TT_SLICE_F[i + 1] * f; };
  let sliceInfo = null, sliceReach = 4;
  function drawSlice() {
    const key = view.pair, s = view.slice[key], APART = 1.1;
    if (key === 'CO') {
      const mu = muAt('CO', s), tiles = coSliceTiles(mu, 1);
      sliceInfo = { ...coSlice(mu), mu, tiles: tiles.length };
      for (const tl of tiles) group.add(solidObject(tl.solid, 'sweep', { offset: tl.centre.map((x) => x * APART) }));
      sliceReach = Math.max(...tiles.map((tl) => Math.hypot(...tl.centre) * APART + radius(tl.solid)));
    } else {
      const f = ttF(s), tiles = ttSliceTiles(f, 1);
      sliceInfo = { honeycomb: 'tess', f, muStar: ttMuStar(f), muP: ttMuP(f), tiles: tiles.length };
      for (const tl of tiles) group.add(solidObject(tl.solid, 'sweep', { offset: tl.centre.map((x) => x * APART) }));
      sliceReach = Math.max(...tiles.map((tl) => Math.hypot(...tl.centre) * APART + radius(tl.solid)));
    }
  }

  function draw() {
    clear();
    if (!active) return;
    if (view.view === 'slice' && !SLICE_PAIRS.includes(view.pair)) view.view = 'sweep';
    if (view.view === 'sweep') drawSweep();
    else if (view.view === 'cycle') drawCycle();
    else drawSlice();
    renderInset();
  }
  function fit() {
    const key = view.pair, dir = VIEW_DIR[key];
    if (view.view === 'sweep') fitView([0, 0, 0], sweepReach(key, view.mode) * WS * 1.02, dir, true);
    else if (view.view === 'cycle') fitView([0, 0, 0], 1.25 * WS, dir, true);
    else fitView([0, 0, 0], sliceReach * 0.92 * WS, dir, true);
  }

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worlddualcycles-panel'; panel.className = 'qc-panel dpc-panel';
  const player = createInfinityPlayer({
    onDir: (d) => setFilm(d),
    onPause: () => { if (!film.on) return; if (film.dir) setFilm(film.dir); else setFilm(film.lastDir || 1); },
    words: (L) => ({ wrap: t('dv.film.wrap', L), unwrap: t('dv.film.unwrap', L), pause: t('dv.film.pause', L) }),
  });
  panel.innerHTML = `
    <div class="dpc-name" data-dpc-name></div>
    <div class="dpc-cap" data-dpc-cap></div>
    <div class="w4d-row dpc-row"><span class="dpc-seg" data-dpc-views>${DPC_VIEWS.map((v) => `<button type="button" data-dpc-view="${v}"></button>`).join('')}</span><span class="dpc-seg" data-dpc-modes><button type="button" data-dpc-mode="cut"></button><button type="button" data-dpc-mode="wrap"></button></span></div>
    <div class="w4d-row dpc-row dpc-pairs">${PAIRS.map((k) => `<button type="button" class="dpc-pair" data-dpc-pair="${k}"><span class="dpc-long"></span><span class="dpc-short"></span></button>`).join('')}</div>
    <div class="w4d-row dpc-row dpc-chips" data-dpc-chips></div>
    <div class="w4d-row dpc-row dpc-ogs" data-dpc-ogs>${Object.keys(OG_AT).map((k) => `<button type="button" data-dpc-og="${k}"></button>`).join('')}</div>
    <div class="dpc-play"><div class="dpc-player"></div><div class="dpc-track-wrap"><div class="dpc-strip" data-dpc-strip></div><div class="dpc-track" data-dpc-track><div class="dpc-labels" data-dpc-labels></div><span class="dpc-rail"><input type="range" min="0" max="8" step="any" data-dpc-s><span class="dpc-ticks" data-dpc-ticks></span></span></div></div></div>`;
  panel.querySelector('.dpc-player').append(player.el);
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'dualcycles', () => fit());
  const $ = (sel) => panel.querySelector(sel);
  const slider = $('[data-dpc-s]');

  // the inset (top left): the cycle view's other OG, a turning outline, a tap swaps it in; the 4D slice's diagram of where the slice sits
  const inset = document.createElement('div');
  inset.className = 'dpc-inset';
  inset.innerHTML = '<button type="button" class="dpc-inset-og" data-dpc-inset><canvas></canvas><span class="dpc-inset-name"></span><span class="dpc-inset-note"></span></button><div class="dpc-diagram" data-dpc-diagram></div>';
  document.body.appendChild(inset);
  let insetDispose = null, insetKey = '';
  function renderInset() {
    const L = lang();
    const ogOn = active && view.view === 'cycle' && view.pair === 'DI' && cycleNow().id === 'dharma';
    const sliceOn = active && view.view === 'slice' && SLICE_PAIRS.includes(view.pair);
    inset.classList.toggle('visible', ogOn || sliceOn);
    const ogBtn = inset.querySelector('[data-dpc-inset]'), dia = inset.querySelector('[data-dpc-diagram]');
    ogBtn.hidden = !ogOn; dia.hidden = !sliceOn;
    if (ogOn) {
      const other = view.og === 'og' ? 'lesser' : 'og';
      ogBtn.dataset.og = other;
      inset.querySelector('.dpc-inset-name').textContent = t(`dpc.og.${other}`, L);
      inset.querySelector('.dpc-inset-note').textContent = `μ = ${prettyExact(OG_EXACT[other])} · ${t('dpc.og.sameFaces', L)}`;
      if (insetKey !== other) {
        insetDispose?.(); insetKey = other;
        const S = ogSolid(stationMu('DI', OG_AT[other])), edges = [], seen = new Set();
        for (const f of S.faces) f.loop.forEach((a, i) => { const b = f.loop[(i + 1) % f.loop.length], k = [a, b].map((v) => v.map((x) => x.toFixed(5)).join()).sort().join('|'); if (!seen.has(k)) { seen.add(k); edges.push([a, b]); } });
        insetDispose = mountWireframePreview(inset.querySelector('canvas'), edges, 120);
      }
    } else if (insetKey) { insetDispose?.(); insetDispose = null; insetKey = ''; }
    if (sliceOn) dia.innerHTML = diagramSvg(L);
  }
  inset.querySelector('[data-dpc-inset]').addEventListener('click', (e) => { const og = e.currentTarget.dataset.og; if (OG_AT[og]) { view.og = og; commit(); } });
  // the 2D diagram: the plane through the 4D honeycomb (sliceDiagram), its cells' cross-sections, the slice a gold line
  function diagramSvg(L) {
    const d = sliceDiagram(view.pair, view.pair === 'CO' ? muAt('CO', view.slice.CO) : ttF(view.slice.TT));
    const [x0, x1, y0, y1] = d.box, W = 220, H = Math.round(W * (y1 - y0) / (x1 - x0));
    const X = (x) => ((x - x0) / (x1 - x0) * W).toFixed(1), Y = (y) => ((y1 - y) / (y1 - y0) * H).toFixed(1);
    const poly = (c) => `<polygon points="${c.pts.map(([x, y]) => `${X(x)},${Y(y)}`).join(' ')}" class="dpc-cell-${c.kind}"/>`;
    return `<div class="dpc-dia-title">${t('dpc.slice.where', L)}</div><svg viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" aria-hidden="true">${d.cells.map(poly).join('')}`
      + `<line x1="0" x2="${W}" y1="${Y(d.h)}" y2="${Y(d.h)}" class="dpc-dia-slice"/><text x="4" y="${Number(Y(d.h)) - 4}" class="dpc-dia-h">${d.hLabel}</text>`
      + `<text x="${W - 4}" y="14" text-anchor="end" class="dpc-dia-ax">${d.up}</text><text x="${W - 4}" y="${H - 4}" text-anchor="end" class="dpc-dia-ax">${d.across}</text></svg>`
      + `<div class="dpc-dia-note">${t(`dpc.slice.dia.${d.honeycomb}`, L)}</div>`;
  }

  // the track: stations evenly spaced, a tick each (gold for the golden ones), names above on wider screens, staggered in rows
  const THUMB = 40;
  const trackMax = () => (view.view === 'slice' ? sliceMax() : 8);
  const trackPos = () => (view.view === 'slice' ? view.slice[view.pair] : view.s);
  function trackStations(L) {
    const key = view.pair;
    if (view.view === 'slice' && key === 'TT') return TT_SLICE_F.map((f, i) => ({ i, golden: i === 1 || i === 3, label: sliceTileName(key, i, L, true) }));
    if (view.view === 'slice') return STATIONS.map((st, i) => ({ i, golden: GOLDEN.has(st), label: tickName(key, st, 'cut', L) }));
    return STATIONS.map((st, i) => ({ i, golden: GOLDEN.has(st), label: tickName(key, st, view.mode, L) }));
  }
  function renderTrack(L) {
    const st = trackStations(L), max = st.length - 1;
    slider.max = String(max); slider.value = String(trackPos());
    slider.setAttribute('aria-label', t(view.view === 'slice' ? 'dpc.slice.aria' : 'dpc.sweep.aria', L));
    const at = (i) => `calc(${THUMB / 2}px + ${(i / max).toFixed(5)} * (100% - ${THUMB}px))`;
    $('[data-dpc-ticks]').innerHTML = st.map((s) => `<i class="dpc-tick${s.golden ? ' gold' : ''}" style="left:${at(s.i)}"></i>`).join('');
    const labels = $('[data-dpc-labels]');
    labels.innerHTML = st.map((s) => `<button type="button" class="dpc-label${s.golden ? ' gold' : ''}" data-dpc-goto="${s.i}" style="left:${at(s.i)}">${s.label}</button>`).join('');
    layoutLabels();
    markLabel();
  }
  // names in rows: each in the first row where it does not touch the one before it
  function layoutLabels() {
    const labels = [...panel.querySelectorAll('.dpc-label')];
    if (!labels.length || !panel.classList.contains('visible')) return;
    const rows = [];
    for (const el of labels) {
      el.style.top = '0px';
      const r = el.getBoundingClientRect();
      let row = rows.findIndex((right) => r.left > right + 6);
      if (row < 0) { row = rows.length; rows.push(-Infinity); }
      rows[row] = r.right;
      el.dataset.row = String(row);
    }
    const n = rows.length, lh = 18;
    for (const el of labels) el.style.top = `${(n - 1 - Number(el.dataset.row)) * lh}px`;
    $('[data-dpc-labels]').style.height = `${n * lh}px`;
  }
  function markLabel() {
    const now = Math.abs(trackPos() - Math.round(trackPos())) < 1e-9 ? Math.round(trackPos()) : -1;
    panel.querySelectorAll('.dpc-label').forEach((b) => b.classList.toggle('now', Number(b.dataset.dpcGoto) === now));
  }
  function setTrackPos(s, snap = true) {
    const max = trackMax();
    s = Math.min(max, Math.max(0, Number(s) || 0));
    if (snap && Math.abs(s - Math.round(s)) <= SNAP) s = Math.round(s);
    if (view.view === 'slice') view.slice[view.pair] = s; else view.s = s;
    draw(); slider.value = String(s); readouts(); markLabel();
  }

  // the station strip (the nested cycle): a dot per station and the closing one, the links' touch / gap, the current station gold
  function renderStrip(L) {
    if (!cyc) return;
    const n = cyc.stations.length, cur = mod(Math.round(film.g), n);
    const names = cyc.stations.map((s) => stationName(view.pair, s.id, L));
    const closing = `${cyc.closureLabel}·${names[0]}`;
    let html = '';
    for (let i = 0; i <= n; i++) {
      const isClose = i === n, st = cyc.stations[i % n];
      html += `<button type="button" class="dpc-dot${!isClose && i === cur ? ' now' : ''}${isClose ? ' closing' : ''}" data-dpc-station="${i}"><i></i><span>${isClose ? closing : names[i]}</span>${isClose ? `<b>${t('dpc.closes', L, { f: cyc.closureLabel })}</b>` : ''}</button>`;
      if (!isClose) html += `<span class="dpc-link${st.touch ? ' touch' : ''}"><em>${t(st.touch ? 'dpc.touch' : 'dpc.gap', L)}</em></span>`;
    }
    $('[data-dpc-strip]').innerHTML = html;
  }

  function sliceTileName(key, i, L, short = false) {
    if (key === 'TT') {
      const f = TT_SLICE_F[i];
      const near = (mu, side) => STATIONS.find((st) => Math.abs(stationMu('TT', st) - mu) < 1e-9 && (side === 'S' ? ['Pstar', 'Ls', 'As', 'Gs', 'rect'] : ['rect', 'G', 'A', 'L', 'P']).includes(st));
      const a = near(ttMuStar(f), 'S'), b = near(ttMuP(f), 'P');
      return short ? cutName('TT', b, L) : t('dpc.slice.pairTiles', L, { a: cutName('TT', a, L), b: cutName('TT', b, L) });
    }
    return cutName('CO', STATIONS[i], L);
  }
  // the heading and the numbers line
  function heading(L) {
    const key = view.pair;
    if (view.view === 'sweep') {
      const st = stationAt(view.s);
      const mu = muAt(key, view.s), p = pair(key);
      const name = st ? tickName(key, st, view.mode, L) : t('dpc.between', L, { a: tickName(key, STATIONS[Math.floor(view.s)], view.mode, L), b: tickName(key, STATIONS[Math.ceil(view.s)], view.mode, L) });
      const muText = st ? `μ = ${prettyExact(MU_EXACT[key][STATIONS.indexOf(st)])} ≈ ${mu.toFixed(4)}` : `μ ≈ ${mu.toFixed(4)}`;
      const nu = mu / p.r2;
      const nuText = st === 'Gs' && key === 'CO' ? `ν = φ (${t('dpc.icosaxesNote', L)})` : `ν = μ/r² ≈ ${nu.toFixed(4)}`;
      const P = t(`ar.solid.${PAIR_INFO[key].P}`, L), Ps = key === 'TT' ? t('dpc.polar', L, { name: P }) : t(`ar.solid.${PAIR_INFO[key].Pstar}`, L);
      const form = view.mode === 'cut' ? `${P} ∩ μ·${Ps}` : `conv(${P} ∪ μ·${Ps})`;
      return { name, golden: !!st && GOLDEN.has(st), cap: `${muText} · ${nuText} · ${form} · ${t('dpc.corners', L, { n: sweepSolid?.verts.length ?? 0 })}` };
    }
    if (view.view === 'cycle') {
      const n = cyc.stations.length, cur = mod(Math.round(film.g), n), st = cyc.stations[cur];
      const name = stationName(key, st.id, L);
      const [kind, sk] = st.id.split(':'), mu = kind === 'Q' ? OG_EXACT[sk] : MU_EXACT[key][STATIONS.indexOf(sk)];
      const form = kind === 'Q' ? `${name} = H(${prettyExact(mu)}) ∩ φ²·${t('ar.solid.icosahedron', L)}` : `${kind}(${prettyExact(mu).split(' = ')[0]})`;
      const scale = cyc.given ? ['3/φ³', '1', '1', '1', '1', '3/φ²'][cur] : fmt(st.scale);
      const link = t(st.touch ? 'dpc.link.touch' : 'dpc.link.gap', L, { f: fmt(st.factor) });
      return { name: `${name} · ${t(`dpc.cycle.${cyc.id}.${key}`, L)}`, golden: true, cap: `${form} · ${t('dpc.scale', L, { k: scale })} · ${link} · ${t('dpc.closes', L, { f: cyc.closureLabel })}` };
    }
    if (key === 'CO') {
      const s = view.slice.CO, mu = muAt('CO', s), st = stationAt(s), { honeycomb, h } = coSlice(mu);
      const a = st ? cutName('CO', st, L) : `μ ≈ ${mu.toFixed(4)}`;
      const other = honeycomb === 'rectTess' ? (h > 1e-9 ? t('dpc.slice.octahedra', L) : '') : (() => { const s2 = STATIONS.find((x) => Math.abs(stationMu('CO', x) - (3 - mu)) < 1e-9); return s2 ? cutName('CO', s2, L) : ''; })();
      const name = other ? `${a} + ${other}` : a;
      return { name, golden: !!st && GOLDEN.has(st), cap: `${t(`dpc.slice.${honeycomb}`, L)} · ${t(`dpc.slice.cap.${honeycomb}`, L, { h: fmt(h), mu: mu.toFixed(4), m2: (3 - mu).toFixed(4) })}` };
    }
    const s = view.slice.TT, f = ttF(s), i = Math.abs(s - Math.round(s)) < 1e-9 ? Math.round(s) : -1;
    return { name: i >= 0 ? sliceTileName('TT', i, L) : `f ≈ ${f.toFixed(4)}`, golden: i === 1 || i === 3,
      cap: `${t('dpc.slice.tess', L)} · ${t('dpc.slice.cap.tess', L, { f: fmt(f), a: ttMuStar(f).toFixed(4), b: ttMuP(f).toFixed(4) })}` };
  }
  function readouts() {
    if (!active) return;
    const L = lang(), h = heading(L);
    const nm = $('[data-dpc-name]'); nm.textContent = h.name; nm.classList.toggle('gold', h.golden);
    $('[data-dpc-cap]').textContent = h.cap;
    if (view.view === 'cycle') { renderStrip(L); player.render(film, L); }
  }
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang(), key = view.pair;
    panel.dataset.view = view.view;
    panel.querySelectorAll('[data-dpc-view]').forEach((b) => {
      const v = b.dataset.dpcView; b.textContent = t(`dpc.view.${v}`, L);
      b.hidden = v === 'slice' && !SLICE_PAIRS.includes(key);
      b.setAttribute('aria-pressed', String(v === view.view));
    });
    const modes = $('[data-dpc-modes]'); modes.hidden = view.view !== 'sweep';
    panel.querySelectorAll('[data-dpc-mode]').forEach((b) => { b.textContent = t(`dpc.${b.dataset.dpcMode}`, L); b.setAttribute('aria-pressed', String(b.dataset.dpcMode === view.mode)); });
    panel.querySelectorAll('[data-dpc-pair]').forEach((b) => {
      const k = b.dataset.dpcPair; b.querySelector('.dpc-long').textContent = t(`dpc.pair.${k}`, L); b.querySelector('.dpc-short').textContent = t(`dpc.pairShort.${k}`, L);
      b.setAttribute('aria-pressed', String(k === key));
    });
    const chips = $('[data-dpc-chips]');
    chips.hidden = view.view !== 'cycle';
    chips.innerHTML = CYCLES[key].map((c) => `<button type="button" class="dpc-chip${c.id === 'golden' || c.id === 'dharma' ? ' gold' : ''}" data-dpc-cycle="${c.id}" aria-pressed="${c.id === cycleNow().id}">${t(`dpc.cycle.${c.id}.${key}`, L)} · ${c.closureLabel}</button>`).join('');
    const ogs = $('[data-dpc-ogs]');
    ogs.hidden = !(view.view === 'cycle' && key === 'DI' && cycleNow().id === 'dharma');
    panel.querySelectorAll('[data-dpc-og]').forEach((b) => { b.textContent = t(`dpc.og.${b.dataset.dpcOg}`, L); b.setAttribute('aria-pressed', String(b.dataset.dpcOg === view.og)); });
    $('[data-dpc-strip]').hidden = view.view !== 'cycle';
    $('[data-dpc-track]').hidden = view.view === 'cycle';
    player.render(film, L);
    if (view.view !== 'cycle') renderTrack(L);
    readouts();
    renderInset();
  }
  const commit = () => { save(); draw(); renderPanel(); onChange(); };
  panel.addEventListener('click', (e) => {
    const b = e.target.closest('button');
    if (!b) return;
    if (b.dataset.dpcView) { if (b.dataset.dpcView === view.view) return; stopFilm(); view.view = b.dataset.dpcView; film.fresh = true; commit(); fit(); return; }
    if (b.dataset.dpcMode) { if (b.dataset.dpcMode === view.mode) return; view.mode = b.dataset.dpcMode; commit(); fit(); return; }
    if (b.dataset.dpcPair) { if (b.dataset.dpcPair === view.pair) return; stopFilm(); view.pair = b.dataset.dpcPair; film.fresh = true; commit(); fit(); return; }
    if (b.dataset.dpcCycle) { stopFilm(); view.cycle[view.pair] = b.dataset.dpcCycle; film.fresh = true; commit(); return; }
    if (b.dataset.dpcOg) { view.og = b.dataset.dpcOg; commit(); return; }
    if (b.dataset.dpcGoto != null) { if (film.on) setFilm(0); setTrackPos(Number(b.dataset.dpcGoto)); save(); return; }
    if (b.dataset.dpcStation != null && cyc) {
      if (film.on) setFilm(0);
      const n = cyc.stations.length, i = Number(b.dataset.dpcStation), base = Math.floor(Math.round(film.g) / n) * n;
      film.g = base + i; applyFilm(); readouts();
    }
  });
  slider.addEventListener('input', () => { if (film.on && film.dir) setFilm(0); setTrackPos(slider.value, true); });
  slider.addEventListener('change', () => { slider.value = String(trackPos()); save(); onChange(); });
  window.addEventListener('resize', () => { if (active) layoutLabels(); });
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) { draw(); renderPanel(); } } });

  function handleTap(hit, mode) {
    const ud = hit.object?.userData;
    if (!ud || ud.kind !== 'dpc' || mode === 'paint') return false;
    const L = lang(), h = heading(L);
    showHudPrompt(ud.label || h.name, 2600);
    return true;
  }

  return {
    group,
    meshes: () => pickTargets,
    handleTap,
    /** tool:dualCycles:<DI|CO|TT>[:<sweep|cycle|slice>]: the pair and the view. */
    setChain(chain) {
      const [k, v] = String(chain).split(':');
      const key = PAIRS.find((x) => x.toLowerCase() === String(k).toLowerCase());
      if (!key) return;
      view.pair = key;
      const vv = DPC_VIEWS.find((x) => x === String(v ?? '').toLowerCase());
      if (vv && (vv !== 'slice' || SLICE_PAIRS.includes(key))) view.view = vv;
      stopFilm(); film.fresh = true; save();
      if (active) { draw(); renderPanel(); fit(); }
    },
    setActive(on) {
      if (on === active) return;
      active = on; group.visible = on;
      if (!on) { stopFilm(); clear(); cyc = null; renderPanel(); renderInset(); return; }
      draw(); renderPanel(); fit();
      requestAnimationFrame(() => layoutLabels());
      showHudPrompt(t('dpc.prompt.start', lang()), 4500);
    },
    setSkeleton(on) { if (on !== skeleton) { skeleton = on; if (active) draw(); } },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return false; },
    clear() { Object.assign(view, structuredClone(PRESET)); stopFilm(); film.fresh = true; save(); if (active) { draw(); renderPanel(); fit(); } },
    resetView() {},
    snapshot: () => ({ version: 1, ...structuredClone(view) }),
    restore(json) { read(json); save(); if (active) { draw(); renderPanel(); } },
    /** For the browser tests (?probe): the state in numbers. */
    probe() {
      if (!active) return null;
      const out = { pair: view.pair, view: view.view, mode: view.mode, drawn: group.children.length };
      if (view.view === 'sweep') Object.assign(out, { s: view.s, station: stationAt(view.s), mu: muAt(view.pair, view.s), corners: sweepSolid?.verts.length, faces: sweepSolid?.faces.length });
      if (view.view === 'cycle' && cyc) Object.assign(out, { cycle: cyc.id, og: view.og, g: film.g, n: cyc.stations.length, current: cyc.stations[mod(Math.round(film.g), cyc.stations.length)].id, closure: cyc.closure, touches: cyc.stations.map((s) => s.touch), zoom: group.scale.x });
      if (view.view === 'slice') Object.assign(out, { s: view.slice[view.pair], ...sliceInfo });
      out.film = { on: film.on, dir: film.dir };
      return out;
    },
  };
}
