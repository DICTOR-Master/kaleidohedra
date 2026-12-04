// Aristotle's Pyramid (DICTO 2026-10-21; DICTO's question, paper #44, DICTO DOI 10.5281/zenodo.23529497): the "View in app" of the
// paper. Aristotle wrote that among solids only the pyramid and the cube fill space; DICTO asked whether he could have meant the
// Cleo-Icos. Two views:
//   - The five pyramids: a Platonic solid (tappable cards) split into its face pyramids, a big slider drawing them apart, and one line
//     from the paper's theorem on whether its pyramid fills space (the cube's alone; the tetrahedron's and octahedron's only together;
//     the dodecahedron's and the Cleo-Icos never, with face pyramids).
//     With the icosahedron, a link to where twenty Cleo-Icos close perfectly round a vertex: the White Queen 600-cell's Cleo core
//     (its Shells view; DICTO 2026-10-27: each shape lives in one place, the others link).
//     With any of the five, a link to the same solid in Polyhedraverse's DICTO Vacuus lens (DICTO 2026-11-03), whose Pyramids view links back.
//     A second slider, Cut (DICTO 2026-12-04: "a double slider ... to show how the pyramids divide into heptahedra"), working with
//     Draw apart: its first half splits the cube's and dodecahedron's face pyramids into their three-sided pyramids (the other three
//     are three-sided already: no split); its second half cuts each three-sided pyramid's three outer corners a third of the way along
//     the edges, leaving the solid's heptahedron (paper #126), the cut corners see-through. At full cut
//     the line says the piece fills space by itself and a link opens the Heptahedron Slider (Polyhedraverse), which links back.
//   - Fills: three ready-made blocks: cube pyramids filling cubes; the octet cut up; the golden fix (2 Cleo-Icos + 1 Antonius make a
//     prolate golden rhombohedron; rhombohedra fill space), each piece kind its own tone; "Build it yourself" opens the
//     (Colours, DICTO 2026-12-04: every piece that stands for a Platonic solid in that solid's element colour, at every Cut and in
//     the cube and octet fills; the golden fix's Cleo-Icos and Antonius in the app's two tones.)
//     Polyhedraverse kit 'antonius.block'.
// Geometry: aristotle-geometry.js (from krp-core's Platonic solids and the Cleo-Icos & Antonius kit). Words: i18n ar.*.
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { ROOF_FOLD_WORLD_SCALE as WS } from '../krp-core/src/geometry-extensions/roof-fold.js';
import { t } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey, theme } from './site.js';
import { SOLID_KEYS, SOLID_IDS, FILL_KEYS, GOLDEN_KIT, SPLIT_SOLIDS, facePyramids, fillPieces, cutPieces, cutStage, cutDepth } from './aristotle-geometry.js';
import { HEPTA_COLOURS } from '../krp-core/src/polyhedra/hepta.js';

export const ARISTOTLE_KIT_ACTION = `tool:polyKit:${GOLDEN_KIT}`;
export const ARISTOTLE_WHITE_QUEEN_ACTION = 'tool:whiteQueenWorld:shells';   // the White Queen's Cleo core
const LETTER = { dodecahedron: 'D', icosahedron: 'I', cube: 'C', tetrahedron: 'T', octahedron: 'O' };
/** The Heptahedron Slider (Polyhedraverse) in this solid's zone. */
// The kept piece named by its solid (DICTO 2026-12-04: "names by solid"): "Cube's heptahedron" on a tap, "the cube's heptahedron" in a line.
const heptaName = (solid, L) => t(`hepta.name.${LETTER[solid]}`, L);
const lowerFirst = (w, L) => w.charAt(0).toLocaleLowerCase(L) + w.slice(1);
export const heptaSliderAction = (solid) => `tool:heptaSliderWorld:${LETTER[solid].toLowerCase()}::`;
// Cut: how far the three-sided pyramids are drawn off from each other (first half) and the cut corners off their piece (second half)
const SPLIT_GAP = 0.06, CORNER_GAP = 0.08;
const EDGE_COLOR = 0x0b1220;
const PRESET = { mode: 'pyramids', solid: 'cube', fill: 'cube', apart: 30, cut: 0 };
const lang = () => getSettings().language;

/** One piece as a mesh (its polygons fanned into triangles) and its edges as lines. */
function pieceGeometry(p) {
  const tri = [], lines = [];
  for (const F of p.faces) {
    for (let i = 1; i + 1 < F.length; i++) tri.push(...F[0], ...F[i], ...F[i + 1]);
    F.forEach((v, i) => lines.push(...v, ...F[(i + 1) % F.length]));
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(tri, 3)); g.computeVertexNormals();
  const l = new LineSegmentsGeometry(); l.setPositions(lines);
  return { g, l };
}
const reach = (pieces) => Math.max(...pieces.flatMap((p) => p.faces.flat().map((v) => Math.hypot(...v))));

export function createAristotleWorld({ scene, fitView = () => {}, showHudPrompt = () => {}, openAction = () => {}, openVacuus = () => {}, openHeptaSlider = () => {} }) {
  const STORAGE_KEY = storageKey('aristotle');
  const group = new THREE.Group(); group.visible = false; scene.add(group);
  const view = { ...PRESET };
  function read(d) {
    if (!d) return;
    if (['pyramids', 'fills'].includes(d.view?.mode)) view.mode = d.view.mode;
    if (SOLID_KEYS.includes(d.view?.solid)) view.solid = d.view.solid;
    if (FILL_KEYS.includes(d.view?.fill)) view.fill = d.view.fill;
    if (Number.isFinite(d.view?.apart)) view.apart = Math.max(0, Math.min(100, d.view.apart));
    if (Number.isFinite(d.view?.cut)) view.cut = Math.max(0, Math.min(100, d.view.cut));
  }
  try { read(JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null')); } catch { /* corrupt or blocked storage: the preset */ }
  const snapshot = () => ({ version: 1, view: { ...view } });
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(snapshot())); } catch { /* best-effort */ } };

  let active = false, skeleton = false, opacity = 1, pickTargets = [], drawn = []; // drawn: [{ piece, mesh, line }]
  // the app's piece look; a second tone of the app colour for the second kind of piece (as in the Reuleaux build, DICTO)
  const pieceMat = new THREE.MeshStandardMaterial({ color: theme().pieceHex, flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1 });
  const pieceMat2 = pieceMat.clone(); const toneOf = (hex) => new THREE.Color(hex).offsetHSL(0.03, -0.1, -0.3);
  // the render standard (docs/RENDER-STANDARD.md, DICTO 2026-12-04 "edges"): antialiased screen-space edges, 2 px, the see-through
  // corners' 1.5 px, as the other worlds draw them (not 1-px hairlines)
  const edgeMat = new LineMaterial({ color: EDGE_COLOR, linewidth: 2 });
  // Cut: the pieces in the solid's element colour (DICTO's square), the cut corners the same colour as see-through glass
  const heptaMat = pieceMat.clone();
  // Element colours everywhere a piece stands for a Platonic solid (DICTO 2026-12-04: "aristotles pyramids should be in element
  // colors"): the five pyramids at every Cut, the Fills' cube pyramids (the second tone for alternate cubes) and the octet's
  // tetrahedron and octahedron pyramids. The golden fix's Cleo-Icos and Antonius keep the app's tones (app colours only for the solid
  // a piece stands for).
  const elementMats = new Map(); // `${kind}:${tone}` → material
  const elementMat = (kind, tone) => {
    const key = `${kind}:${tone ? 1 : 0}`;
    if (!elementMats.has(key)) elementMats.set(key, pieceMat.clone());
    const m = elementMats.get(key), c = new THREE.Color(HEPTA_COLOURS[LETTER[kind]]);
    m.color.copy(tone ? c.offsetHSL(0, -0.05, -0.12) : c); m.transparent = opacity < 1; m.opacity = opacity; m.depthWrite = opacity >= 1; m.needsUpdate = true;
    return m;
  };
  const materialOf = (p) => {
    if (p.role === 'corner') return cornerMat;
    if (view.mode === 'pyramids') return heptaMat;
    if (LETTER[p.kind] && view.fill !== 'golden') return elementMat(p.kind, view.fill === 'cube' && p.tone);
    return p.tone ? pieceMat2 : pieceMat;
  };
  const cornerMat = new THREE.MeshStandardMaterial({ flatShading: true, side: THREE.DoubleSide, transparent: true, opacity: 0.3, depthWrite: false, roughness: 0.25 });
  const cornerEdgeMat = new LineMaterial({ linewidth: 1.5, transparent: true, opacity: 0.75, depthWrite: false });
  function styleMaterials() {
    for (const [m, c] of [[pieceMat, new THREE.Color(theme().pieceHex)], [pieceMat2, toneOf(theme().pieceHex)], [heptaMat, new THREE.Color(HEPTA_COLOURS[LETTER[view.solid]])]]) {
      m.color.copy(c); m.transparent = opacity < 1; m.opacity = opacity; m.depthWrite = opacity >= 1; m.needsUpdate = true;
    }
    const el = new THREE.Color(HEPTA_COLOURS[LETTER[view.solid]]);
    cornerMat.color.copy(el).lerp(new THREE.Color(0xffffff), 0.25); cornerMat.opacity = 0.3 * opacity; cornerMat.needsUpdate = true;
    cornerEdgeMat.color.copy(el).lerp(new THREE.Color(0x000000), 0.35);
    edgeMat.color.setHex(skeleton ? theme().accentHex : EDGE_COLOR);
  }
  function clearGroup() {
    for (const c of [...group.children]) { group.remove(c); c.geometry?.dispose(); }
    pickTargets = []; drawn = [];
  }
  const pieces = () => (view.mode === 'pyramids' ? cutPieces(view.solid, view.cut / 100) : fillPieces(view.fill));
  // what the drawn pieces depend on, besides the solid: the Cut stage and, while the corners are being cut, the depth of the cut
  const cutShape = () => (view.mode === 'pyramids' ? `${cutStage(view.cut / 100)}:${cutDepth(view.cut / 100)}` : '');
  let drawnShape = null;
  // every solid and block about the same size on screen
  const sizeOf = () => (view.mode === 'pyramids' ? 1.1 * WS / reach(facePyramids(view.solid)) : 1.6 * WS / reach(pieces()));
  function draw() {
    clearGroup();
    if (!active) return;
    styleMaterials();
    const s = sizeOf();
    drawnShape = cutShape();
    pieces().forEach((p, i) => {
      const { g, l } = pieceGeometry(p);
      const glass = p.role === 'corner';
      const mesh = new THREE.Mesh(g, materialOf(p)); mesh.userData = { kind: 'ar', piece: i };
      if (glass) mesh.renderOrder = 1;   // see-through after the solid pieces
      const line = new LineSegments2(l, glass && !skeleton ? cornerEdgeMat : edgeMat); line.frustumCulled = false;
      for (const o of [mesh, line]) { o.scale.setScalar(s); group.add(o); }
      mesh.visible = !skeleton;
      pickTargets.push(mesh); drawn.push({ piece: p, mesh, line });
    });
    applyApart();
  }
  function applyApart() {
    const pyr = view.mode === 'pyramids', d = pyr ? (view.apart / 100) * 0.9 * WS : 0, c = view.cut / 100;
    // Cut: the three-sided pyramids drawn a little off each other over the first half, the cut corners off their piece over the second
    const sp = pyr ? Math.min(1, c * 2) * SPLIT_GAP * WS : 0, cp = pyr ? Math.max(0, c * 2 - 1) * CORNER_GAP * WS : 0;
    for (const { piece, mesh, line } of drawn) {
      const v = piece.axis.map((x, k) => x * d + (piece.split?.[k] ?? 0) * sp + (piece.out?.[k] ?? 0) * cp);
      for (const o of [mesh, line]) o.position.set(...v);
    }
  }
  const fit = () => fitView([0, 0, 0], view.mode === 'pyramids' ? 1.1 * WS + 0.9 * WS : 1.6 * WS, null, true);

  const pieceName = (p, L = lang()) => {
    if (p.role === 'kept') return view.cut === 100 ? t('ar.piece.hepta', L, { name: heptaName(p.kind, L) }) : t('ar.piece.slim', L);
    if (p.role === 'corner') return t('ar.piece.corner', L);
    if (p.role === 'slim' && SPLIT_SOLIDS.includes(p.kind)) return t('ar.piece.slim', L);
    return t(`ar.piece.${p.kind}`, L);
  };
  function handleTap(hit, mode) {
    const ud = hit.object?.userData;
    if (!ud || ud.kind !== 'ar' || mode === 'paint' || mode === 'chisel') return false;
    const p = drawn[ud.piece]?.piece;
    if (p) showHudPrompt(pieceName(p), 2200);
    return true;
  }

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldaristotle-panel'; panel.className = 'qc-panel';
  const style = document.createElement('style');
  style.textContent = `#worldaristotle-panel .ar-cards{display:flex;flex-wrap:wrap;gap:6px;justify-content:center}
#worldaristotle-panel .ar-cards button{display:flex;flex-direction:column;align-items:center;min-width:96px;min-height:52px;padding:6px 8px;line-height:1.15}
#worldaristotle-panel .ar-cards button small{opacity:.7;font-size:11px}
#worldaristotle-panel .ar-cards button.active{border-color:var(--accent,#ff9a52);color:var(--accent,#ff9a52)}
#worldaristotle-panel .ar-apart-row input,#worldaristotle-panel .ar-cut-row input{width:100%}
#worldaristotle-panel .ar-apart-row label,#worldaristotle-panel .ar-cut-row label{flex:1}
/* a phone (DICTO 2026-12-04, "fix phone"): the line under the view stands left of the tools column, not under its buttons */
@media (max-width:599px){#worldaristotle-panel .ar-note{padding-right:calc(var(--touch,44px) + 14px)}}`;
  document.head.appendChild(style);
  panel.innerHTML = `
    <div class="w4d-row st-note ar-note"></div>
    <div class="w4d-row w4d-options ar-modes"><button type="button" data-ar-mode="pyramids"></button><button type="button" data-ar-mode="fills"></button></div>
    <div class="w4d-row ar-cards"></div>
    <div class="w4d-row ar-apart-row"><label class="hull-pick"><span class="ar-apart-label"></span> <input type="range" class="st-slider" min="0" max="100" step="1"></label></div>
    <div class="w4d-row ar-cut-row"><label class="hull-pick"><span class="ar-cut-label"></span> <input type="range" class="st-slider" min="0" max="100" step="1"></label></div>
    <div class="w4d-row w4d-options"><button type="button" data-ar="hepta"></button><button type="button" data-ar="build"></button><button type="button" data-ar="whiteQueen"></button><button type="button" data-ar="vacuus"></button></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'aristotle');
  const slider = panel.querySelector('.ar-apart-row input'), cutSlider = panel.querySelector('.ar-cut-row input');
  /** The line under the view: the paper's line on the face pyramid until the Cut slider moves, then what the cut shows. */
  function noteText(L = lang()) {
    if (view.mode !== 'pyramids') return t(`ar.fill.${view.fill}.note`, L);
    const stage = cutStage(view.cut / 100);
    if (stage === 0) return t(`ar.fills.${view.solid}`, L);
    if (stage === 1) return SPLIT_SOLIDS.includes(view.solid) ? t('ar.cut.split', L, { n: view.solid === 'cube' ? 4 : 5 }) : t('ar.cut.noSplit', L);
    return view.cut === 100 ? t('ar.cut.fills', L, { name: lowerFirst(heptaName(view.solid, L), L) }) : t('ar.cut.cutting', L);
  }
  function renderCut() {
    const L = lang(), pyr = view.mode === 'pyramids';
    panel.querySelector('.ar-note').textContent = noteText(L);
    const hb = panel.querySelector('[data-ar="hepta"]');
    hb.hidden = !pyr || view.cut !== 100;   // fully cut: grow them in the Heptahedron Slider
    hb.textContent = t('ar.link.hepta', L);
  }
  const cardHtml = (attr, k, on, label, small) => `<button type="button" ${attr}="${k}" class="${on ? 'active' : ''}" aria-pressed="${on}">${label}<small>${small}</small></button>`;
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang(), pyr = view.mode === 'pyramids';
    panel.querySelectorAll('[data-ar-mode]').forEach((b) => { const on = b.dataset.arMode === view.mode; b.textContent = t(`ar.mode.${b.dataset.arMode}`, L); b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); });
    panel.querySelector('.ar-cards').innerHTML = pyr
      ? SOLID_KEYS.map((k) => cardHtml('data-ar-solid', k, k === view.solid, t(`ar.solid.${k}`, L), k === 'icosahedron' ? t('ar.count.cleo', L) : t('ar.count', L, { n: facePyramids(k).length }))).join('')
      : FILL_KEYS.map((k) => cardHtml('data-ar-fill', k, k === view.fill, t(`ar.fill.${k}`, L), t('ar.pieces', L, { n: fillPieces(k).length }))).join('');
    panel.querySelector('.ar-apart-row').hidden = !pyr;
    panel.querySelector('.ar-apart-label').textContent = t('ar.apart', L);
    slider.value = String(view.apart);
    panel.querySelector('.ar-cut-row').hidden = !pyr;
    panel.querySelector('.ar-cut-label').textContent = t('ar.cut', L);
    cutSlider.value = String(view.cut);
    renderCut();
    const build = panel.querySelector('[data-ar="build"]');
    build.hidden = pyr || view.fill !== 'golden'; // the kit is the golden fix's
    build.textContent = t('ar.build', L);
    const wq = panel.querySelector('[data-ar="whiteQueen"]');
    wq.hidden = !pyr || view.solid !== 'icosahedron';   // only where the Cleo-Icos is shown
    wq.textContent = t('ar.link.whiteQueen', L);
    const vac = panel.querySelector('[data-ar="vacuus"]');
    vac.hidden = !pyr;   // the solid on show, in Polyhedraverse's DICTO Vacuus lens
    vac.textContent = t('ar.link.vacuus', L);
  }
  panel.addEventListener('click', (e) => {
    const b = e.target.closest('button');
    if (!b || !panel.contains(b)) return;
    if (b.dataset.arMode) {
      if (b.dataset.arMode === view.mode) return;
      view.mode = b.dataset.arMode; save(); draw(); renderPanel(); fit();
      showHudPrompt(t(view.mode === 'pyramids' ? 'ar.prompt.start' : 'ar.prompt.fills', lang()), 3500);
      return;
    }
    if (b.dataset.arSolid) { if (b.dataset.arSolid === view.solid) return; view.solid = b.dataset.arSolid; save(); draw(); renderPanel(); return; }
    if (b.dataset.arFill) { if (b.dataset.arFill === view.fill) return; view.fill = b.dataset.arFill; save(); draw(); renderPanel(); return; }
    if (b.dataset.ar === 'build') openAction(ARISTOTLE_KIT_ACTION);
    if (b.dataset.ar === 'whiteQueen') openAction(ARISTOTLE_WHITE_QUEEN_ACTION);
    if (b.dataset.ar === 'vacuus') openVacuus(SOLID_IDS[view.solid]);
    if (b.dataset.ar === 'hepta') openHeptaSlider(heptaSliderAction(view.solid));
  });
  slider.addEventListener('input', () => { view.apart = Number(slider.value); applyApart(); });
  slider.addEventListener('change', save);
  cutSlider.addEventListener('input', () => {
    view.cut = Number(cutSlider.value);
    if (cutShape() !== drawnShape) draw(); else applyApart();
    renderCut();
  });
  cutSlider.addEventListener('change', save);
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  return {
    group,
    meshes: () => pickTargets.filter((m) => m.visible),
    handleTap,
    /** ?open=aristotle:<pyramids|fills|cut|dodecahedron|icosahedron|cube|tetrahedron|octahedron|octet|golden>; cut: the pyramids fully cut. */
    open(arg) {
      if (arg === 'pyramids' || arg === 'fills') view.mode = arg;
      else if (arg === 'cut') { view.mode = 'pyramids'; view.cut = 100; }
      else if (SOLID_KEYS.includes(arg)) { view.mode = 'pyramids'; view.solid = arg; }
      else if (FILL_KEYS.includes(arg)) { view.mode = 'fills'; view.fill = arg; }
      save(); if (active) { draw(); renderPanel(); fit(); }
    },
    setActive(on) {
      if (on === active) return;
      active = on; group.visible = on;
      if (!on) { clearGroup(); renderPanel(); return; }
      draw(); renderPanel(); fit();
      showHudPrompt(t(view.mode === 'pyramids' ? 'ar.prompt.start' : 'ar.prompt.fills', lang()), 5000);
    },
    setSkeleton(on) { skeleton = on; if (active) draw(); },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return true; },
    clear() { Object.assign(view, PRESET); save(); if (active) { draw(); renderPanel(); fit(); } },
    resetView() {},
    snapshot,
    restore(json) { read(json); save(); if (active) { draw(); renderPanel(); } },
    /** For the browser tests (?probe). */
    probe() {
      const roles = {}; for (const d of drawn) roles[d.piece.role ?? 'fill'] = (roles[d.piece.role ?? 'fill'] ?? 0) + 1;
      return { mode: view.mode, solid: view.solid, fill: view.fill, apart: view.apart, cut: view.cut, pieces: drawn.length, roles, kinds: [...new Set(drawn.map((d) => d.piece.kind))], offset: drawn[0]?.mesh.position.length() ?? 0,
        colours: [...new Set(drawn.filter((d) => d.piece.role !== 'corner').map((d) => d.mesh.material.color.getHexString()))].sort(),
        note: panel.querySelector('.ar-note').textContent, heptaLink: !panel.querySelector('[data-ar="hepta"]').hidden };
    },
  };
}

/** Points whose convex hull previews the world in the DICTO menu: the Cleo-Icos, tip at the centre. */
export function aristotlePreviewPoints() { return facePyramids('icosahedron')[0].faces[0].concat([[0, 0, 0]]); }
