// Euclid–Kepler–Pacioli Cell Network: a 3D world of its own on the Euclid–Kepler–Pacioli cell (DISCOVERIES.md F8,
// geometry in krp-core/src/geometry-extensions/roof-fold.js). Sites are a simple cubic
// lattice of period phi^2 (icosahedron edge 1). Seven pieces, one at a time,
// several per site: cube, dodecahedron, icosahedron, great stellated dodecahedron (the star),
// octahedron, stella octangula and Pacioli's golden rectangles. Tap a
// solid to add the chosen one at that site, or across the face when it's
// already there; long-press removes. The View picker redraws the same build
// as alternating patterns (site colourings, each with its own space group),
// in X-ray (inner solids through outer ones) or as the exact merged surface
// of the dodecahedra. Euclid's roofs (DICTO 2026-12-03, the last View) shows one solid instead of the build: the cube with a roof on
// each face, the roof height h on a slider from the cube (0) through Euclid's dodecahedron (1/φ) to Kepler's rhombic dodecahedron (1)
// (euclid-roofs.js). The paper (DICTO 2026-12-08: "views follow paper"), the first group of the View picker: one scene per
// figure of #8, The Euclid–Kepler–Pacioli Cell (Version 3), in paper order, each with its one-line caption; Fig. 10 has its pit
// depth t on a slider that snaps to the five named depths (ekp-paper-views.js). Euclid's roofs · the 20 truncated triangles (DICTO
// 2026-12-09, after Euclid's roofs): the regular dodecahedron's 20 six-corner layers, 10 parallel pairs across its three-fold axes,
// each a truncated triangle; one pair or all 20, the icosahedron heart, the small circles, the pit walls, and the roof height on a
// slider (the six corners are flat only at h = 1/φ) (roof-truncated-triangles.js). Lives outside the shear
// group: shearing would break the icosahedra.
import * as THREE from 'three';
import { ROOF_FOLD_KINDS, ROOF_FOLD_COLOURS, ROOF_FOLD_WORLD_SCALE as WS, roofFoldSolids, mergedDodecaSurface, mergedDodecaEdges, ROOF_FOLD_PATTERNS, siteParity, turnPoint } from '../krp-core/src/geometry-extensions/roof-fold.js';
import { request } from '../krp-core/src/request.js';
import { ROOF_STOPS, ROOF_STOP_U, roofHOfU, roofStopOf, roofsAt, roofCube } from './euclid-roofs.js';
import { TT_H, TT_AXES, TT_AXIS_COLOURS, TT_COLOURS, HEX_KIND_COLOURS, ttPlanes, ttLoops, roofedSolid, cubeEdges as ttCubeEdges, pitWalls, heart, smallCircles, bestFitPlane, centralHexagons, irregularCentralHexagons, ttViewDir, TT_DEFAULTS, TT_GROUPS, ttToggle, CUBE_SET_COLOURS, CUBE_REF_EDGE, fiveCubes, hexagonCube, ttAlign, kaleidoscopeTriangles, KALEIDO_EDGE } from './roof-truncated-triangles.js';
import { PQ_SHOWS, pieceFaces as pqPieceFaces, pqLayout } from './roof-pq.js';
import { PAPER_FIGS, PARTIAL_STOPS, PARTIAL_STOP_U, partialStopOfU, partialTOfU, paperScene, DICE } from './ekp-paper-views.js';
import { objectId } from '../krp-core/src/vocabulary.js';
import { t } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { theme, storageKey } from './site.js';
// The lattice-view rule (audit 2026-10-09): at most 36 open cells shown, nearest the build's middle.
const nearestCap = (list, built, cap = 36) => {
  if (list.length <= cap || !built.length) return list;
  const mid = built[0].map((_, i) => built.reduce((t, c) => t + c[i], 0) / built.length);
  return list.map((c) => ({ c, d: Math.hypot(...c.map((v, i) => v - mid[i])) })).sort((a, b) => a.d - b.d).slice(0, cap).map((x) => x.c);
};

const STORAGE_KEY = storageKey('roof-fold-world');
const VIEWS = ['built', 'starIco', 'dodecaStar', 'dodecaDogstar', 'checker', 'merged', 'roofs', 'roofTT', 'roofPQ'];
// The paper's views, one per figure (mode 'paper-fig1' … 'paper-dice'); listed above the build's views.
const PAPER_MODES = PAPER_FIGS.map((f) => `paper-${f}`);
const ALL_MODES = [...PAPER_MODES, ...VIEWS];
// Euclid's roofs: the roofs over the x, y and z faces of the cube, one colour per axis (neutral tones, none a solid's own colour)
const ROOF_AXIS_COLOR = [0xd9a35c, 0x7d8fb3, 0xc77f9f];
const KIND_COLOR = ROOF_FOLD_COLOURS;
const PARITY_COLOR = [0xffc857, 0x7cc4ff];
const OCTANT_COLOR = [0xffc857, 0x7cc4ff, 0xff7a59, 0x5fd38a, 0xc792ea, 0x4dd0e1, 0xf06292, 0xe8eef7];
const PATTERNS = Object.keys(ROOF_FOLD_PATTERNS);
const VERTICES = ['off', 'cube', 'all'];
const ALTERNATING = ['starIco', 'dodecaStar', 'dodecaDogstar', 'checker'];
// X-ray: inside to outside, the same wrap order as the Piece list. The innermost kind in the
// build stays solid; each one further out fades more.
const NESTING = ROOF_FOLD_KINDS;
// Each piece's record in krp-core (KRP stage 3, DICTO's decision 2026-10-08): requested by its ID,
// shown as the Info panel's Record line.
const RECORD_OF = { rects: 'ekp/pacioli-rectangles', ico: 'ekp/icosahedron', oct: 'ekp/octahedron', dogstar: 'ekp/dogstar', stella: 'ekp/stella-octangula', cube: 'ekp/cube', star: 'ekp/great-stellated-dodecahedron', dodeca: 'ekp/dodecahedron' };
export function recordLine(kind, L) {
  const d = request(objectId(RECORD_OF[kind])).description;
  const n = d.novelty;
  const novelty = n.kind === 'prior-art' ? t('krp.novelty.prior-art', L, { credit: n.short })
    : n.kind === 'not-found' ? t('krp.novelty.not-found', L, { scope: t(`krp.scope.${n.scope}`, L), date: n.date })
    : t(`krp.novelty.${n.kind}`, L);
  return `${d.id} · ${t(`krp.status.${d.status}`, L)} · ${novelty}`;
}
const xrayOpacity = (rank) => (rank === 0 ? 1 : Math.max(0.14, 0.5 - 0.08 * (rank - 1)));
const FIRST_COLOR = () => theme().strongHex; // read when drawing: follows the app whose space you're in
const GHOST_COLOR = () => theme().accentHex; // read when drawing: follows the app whose space you're in
const EDGE_COLOR = 0x0b1220;
const NODE_COLOR = 0xe8eef7;
const ODD_SHADE = 0.62;
const lang = () => getSettings().language;
const siteKey = (s) => s.join();
const solidKey = (s, kind) => `${s.join()},${kind}`;
const DIRECTIONS = [];
for (const x of [-1, 0, 1]) for (const y of [-1, 0, 1]) for (const z of [-1, 0, 1]) if (x || y || z) DIRECTIONS.push([x, y, z]);

export function createRoofFoldWorld({ scene, onChange = () => {}, showHudPrompt = () => {}, fitView = () => {}, shear = () => null }) {
  const SOLIDS = roofFoldSolids();
  const storageKey = STORAGE_KEY;
  const group = new THREE.Group();
  group.visible = false;
  scene.add(group);

  // ---- state ----
  const solids = new Map(); // solidKey -> { site: [x, y, z], kind }
  const view = { piece: 'dodeca', mode: 'built', parity: false, vertices: 'off', pattern: 'xyz', xray: false, turnOdd: false, roofU: ROOF_STOP_U.dodeca, partialU: PARTIAL_STOP_U.excavated,
    ...TT_DEFAULTS, ttU: ROOF_STOP_U.dodeca, pqShow: 'pair', pqApart: 400, pqTurn: true };
  // the toggles of the truncated-triangle view: one thing at a time (TT_GROUPS, ttToggle); Combine lets a second of each group join
  const TT_TOGGLES = { tri: 'ttTri', regular: 'ttRegular', mirror: 'ttMirror', diagonal: 'ttDiagonal', combine: 'ttCombine', stack: 'ttStack', heart: 'ttHeart', circles: 'ttCircles', walls: 'ttWalls', cube: 'ttCube', along: 'ttAlong', align: 'ttAlign', kaleido: 'ttKaleido' };
  const ttOnOrder = []; // within a group, the order they were turned on (Combine keeps the last two)
  const roofsOn = () => view.mode === 'roofs';
  const ttOn = () => view.mode === 'roofTT';
  const pqOn = () => view.mode === 'roofPQ';
  const paperFig = () => (view.mode.startsWith('paper-') ? view.mode.slice(6) : null);
  const ownScene = () => roofsOn() || ttOn() || paperFig() !== null; // one scene to look at instead of the build
  let active = false;
  let skeleton = false;
  let opacity = 1;
  let latticeView = false;
  let infoOpen = false;

  function setFromJSON(data) {
    solids.clear();
    for (const s of Array.isArray(data?.solids) ? data.solids : []) {
      if (!Array.isArray(s?.site) || s.site.length !== 3 || !s.site.every(Number.isInteger) || !ROOF_FOLD_KINDS.includes(s.kind)) continue;
      solids.set(solidKey(s.site, s.kind), { site: [...s.site], kind: s.kind });
    }
  }
  const toJSON = () => ({ solids: [...solids.values()] });
  try {
    const data = JSON.parse(localStorage.getItem(storageKey) ?? 'null');
    if (data) {
      setFromJSON(data);
      if (ROOF_FOLD_KINDS.includes(data.view?.piece)) view.piece = data.view.piece;
      if (ALL_MODES.includes(data.view?.mode)) view.mode = data.view.mode;
      view.parity = data.view?.parity === true;
      if (VERTICES.includes(data.view?.vertices)) view.vertices = data.view.vertices;
      if (PATTERNS.includes(data.view?.pattern)) view.pattern = data.view.pattern;
      view.xray = data.view?.xray === true;
      view.turnOdd = data.view?.turnOdd === true;
      if (Number.isFinite(data.view?.roofU)) view.roofU = Math.max(0, Math.min(1000, Math.round(data.view.roofU)));
      if (Number.isFinite(data.view?.partialU)) view.partialU = Math.max(0, Math.min(1000, Math.round(data.view.partialU)));
      if (data.view?.ttPair === 'all' || (Number.isInteger(data.view?.ttPair) && data.view.ttPair >= 0 && data.view.ttPair < 10)) view.ttPair = data.view.ttPair;
      for (const k of Object.values(TT_TOGGLES)) if (typeof data.view?.[k] === 'boolean') view[k] = data.view[k];
      // one at a time unless combined (at most two)
      for (const G of TT_GROUPS) { let n = 0; for (const k of G) if (view[k] && ++n > (view.ttCombine ? 2 : 1)) view[k] = false; }
      if (data.view?.ttCubeSet === 'all' || (Number.isInteger(data.view?.ttCubeSet) && data.view.ttCubeSet >= 0 && data.view.ttCubeSet < 5)) view.ttCubeSet = data.view.ttCubeSet;
      if (Number.isFinite(data.view?.ttU)) view.ttU = Math.max(0, Math.min(1000, Math.round(data.view.ttU)));
      if (PQ_SHOWS.includes(data.view?.pqShow)) view.pqShow = data.view.pqShow;
      if (Number.isFinite(data.view?.pqApart)) view.pqApart = Math.max(0, Math.min(1000, Math.round(data.view.pqApart)));
      if (typeof data.view?.pqTurn === 'boolean') view.pqTurn = data.view.pqTurn;
    }
  } catch { /* corrupt or blocked storage: start empty */ }
  function save() {
    try { localStorage.setItem(storageKey, JSON.stringify({ version: 1, ...toJSON(), view })); } catch { /* best-effort */ }
  }
  const sites = () => { const m = new Map(); for (const s of solids.values()) m.set(siteKey(s.site), s.site); return [...m.values()]; };

  // ---- what to draw ----
  // Octants has 8 colours, so it's only offered in Checkerboard; the two-solid views fall back to x+y+z.
  // Dodecahedron / Dogstar (DICTO, 2026-10-08: "filling gaps in normal way between dodecahedrons in
  // EKP") is the Sunstar Lattice's tiling, which only x+y+z parity gives, so it keeps that pattern.
  const patternName = () => (view.mode === 'dodecaDogstar' || (view.pattern === 'octants' && view.mode !== 'checker') ? 'xyz' : view.pattern);
  const colourIndex = (site) => ROOF_FOLD_PATTERNS[patternName()].of(...site);
  const odd = (site) => colourIndex(site) % 2 === 1;
  const shade = (hex, site) => { const c = new THREE.Color(hex); return view.parity && odd(site) ? c.multiplyScalar(ODD_SHADE) : c; };
  function drawList() {
    const built = [...solids.values()];
    switch (view.mode) {
      case 'starIco': return sites().map((site) => ({ site, kind: odd(site) ? 'ico' : 'star' }));
      case 'dodecaStar': return sites().map((site) => ({ site, kind: odd(site) ? 'star' : 'dodeca' }));
      case 'dodecaDogstar': return sites().map((site) => ({ site, kind: odd(site) ? 'dogstar' : 'dodeca' }));
      default: return built;
    }
  }
  const colourOf = (item) => (view.mode === 'checker'
    ? new THREE.Color((patternName() === 'octants' ? OCTANT_COLOR : PARITY_COLOR)[colourIndex(item.site)])
    : shade(KIND_COLOR[item.kind], item.site));

  // ---- drawing ----
  const pieceMaterial = new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1 });
  const ghostMaterial = new THREE.MeshStandardMaterial({ color: GHOST_COLOR(), transparent: true, opacity: 0.08, depthWrite: false, side: THREE.DoubleSide });
  const firstMaterial = new THREE.MeshStandardMaterial({ color: FIRST_COLOR(), transparent: true, opacity: 0.14, depthWrite: false, side: THREE.DoubleSide });
  const nodeGeometry = new THREE.SphereGeometry(0.07, 12, 8);
  const nodeMaterial = new THREE.MeshStandardMaterial({ color: NODE_COLOR });
  const pickTargets = [];
  function clearGroup() {
    for (const child of [...group.children]) {
      group.remove(child);
      if (child.geometry !== nodeGeometry) child.geometry.dispose();
      if (child.isLineSegments) child.material.dispose();
      if (child.isInstancedMesh) child.dispose();
      if (child.userData.ownMaterial) child.material.dispose();
    }
    pickTargets.length = 0;
  }
  // One mesh for a list of polygons ({ polygon, offset, colour, record }), plus its edge lines.
  function meshOf(polys, edges, material, edgeColor, tag) {
    const pos = [], col = [], line = [];
    const records = [];
    for (const { polygon, offset, colour, record } of polys) {
      const P = polygon.map((p) => p.map((c, a) => c * WS + offset[a]));
      for (let i = 1; i + 1 < P.length; i++) {
        for (const p of [P[0], P[i], P[i + 1]]) { pos.push(...p); col.push(colour.r, colour.g, colour.b); }
        records.push(record);
      }
    }
    for (const { a, b, offset } of edges) line.push(...a.map((c, i) => c * WS + offset[i]), ...b.map((c, i) => c * WS + offset[i]));
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    g.computeVertexNormals();
    const mesh = new THREE.Mesh(g, material);
    mesh.userData.roofFold = tag;
    mesh.userData.records = records;
    const lg = new THREE.BufferGeometry();
    lg.setAttribute('position', new THREE.Float32BufferAttribute(line, 3));
    return [mesh, new THREE.LineSegments(lg, new THREE.LineBasicMaterial({ color: edgeColor }))];
  }
  // The Shear panel moves the lattice, not the pieces: each cell centre goes
  // through the shear (3×3 rows, or null when there is none) and every piece
  // stays a true regular solid.
  const centreCell = (site) => { const A = shear(); const c = site.map((x) => 2 * x); return A ? A.map((row) => row[0] * c[0] + row[1] * c[1] + row[2] * c[2]) : c; };
  const centreOf = (site) => centreCell(site).map((c) => c * WS);
  // Odd sites are turned a quarter about z when the view asks for it, the merged outer surface included.
  const turnedSite = (site) => view.turnOdd && siteParity(...site) === 1;
  const turnFor = (site) => (turnedSite(site) ? turnPoint : (p) => p);
  // Faces of one kind lying in a face plane of another (same outward side): 8 icosahedron faces lie
  // in the octahedron's planes, and the octahedron's in the tetrahedra's. In the opaque view such an
  // inner face is hidden by the outer piece in the same cell, so it isn't drawn (it would flicker).
  const planeKey = (f) => {
    const n = [0, 1, 2].map((k) => { const a = f[0], b = f[1], c = f[2]; const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], v = [c[0] - a[0], c[1] - a[1], c[2] - a[2]]; return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]][k]; });
    const l = Math.hypot(...n);
    return [...n.map((x) => x / l), (n[0] * f[0][0] + n[1] * f[0][1] + n[2] * f[0][2]) / l].map((x) => (Math.round(x * 1e6) / 1e6 + 0).toFixed(6)).join();
  };
  const PLANES = Object.fromEntries(ROOF_FOLD_KINDS.map((k) => [k, SOLIDS[k].faces.map(planeKey)]));
  const PLANE_SETS = Object.fromEntries(ROOF_FOLD_KINDS.map((k) => [k, new Set(PLANES[k])]));
  function solidPolys(items, colourFn, cullCoplanar = false) {
    const polys = [], edges = [];
    const kindsAt = new Map();
    if (cullCoplanar) for (const s of solids.values()) { const k = siteKey(s.site); if (!kindsAt.has(k)) kindsAt.set(k, []); kindsAt.get(k).push(s.kind); }
    for (const item of items) {
      const offset = centreOf(item.site);
      const colour = colourFn(item);
      const turn = turnFor(item.site);
      const outer = cullCoplanar ? (kindsAt.get(siteKey(item.site)) ?? []).filter((k) => NESTING.indexOf(k) > NESTING.indexOf(item.kind)) : [];
      SOLIDS[item.kind].faces.forEach((polygon, i) => {
        if (outer.some((k) => PLANE_SETS[k].has(PLANES[item.kind][i]))) return;
        polys.push({ polygon: polygon.map(turn), offset, colour, record: item });
      });
      for (const [a, b] of SOLIDS[item.kind].edges) edges.push({ a: turn(a), b: turn(b), offset });
    }
    return { polys, edges };
  }
  function mergedPolys() {
    const polys = [], edges = [];
    const sheared = Boolean(shear());
    const surface = mergedDodecaSurface(sites(), turnedSite, centreCell, sheared ? 2 : 1);
    for (const { site, polygon } of surface) {
      const colour = view.mode === 'merged' && view.parity ? shade(KIND_COLOR.dodeca, site) : new THREE.Color(KIND_COLOR.dodeca);
      // Surface pieces are already in cell units, each around its own cell centre.
      polys.push({ polygon, offset: [0, 0, 0], colour, record: { site, kind: 'dodeca' } });
    }
    for (const [a, b] of mergedDodecaEdges(surface, sites(), turnedSite, sheared ? centreCell : null)) edges.push({ a, b, offset: [0, 0, 0] });
    return { polys, edges };
  }
  // Cube vertices of every occupied cell, or every vertex of every drawn solid.
  function nodeMarkers(items) {
    const corners = new Map();
    const put = (p) => corners.set(p.map((c) => c.toFixed(4)).join(), p);
    if (view.vertices === 'cube') {
      for (const s of sites()) for (const dx of [-1, 1]) for (const dy of [-1, 1]) for (const dz of [-1, 1]) { const o = centreOf(s); put([o[0] + dx * WS, o[1] + dy * WS, o[2] + dz * WS]); }
    } else {
      for (const { site, kind } of items) { const turn = turnFor(site); for (const f of SOLIDS[kind].faces) for (const v of f) put(turn(v).map((c, a) => c * WS + centreOf(site)[a])); }
    }
    const mesh = new THREE.InstancedMesh(nodeGeometry, nodeMaterial, Math.max(1, corners.size));
    const m = new THREE.Matrix4();
    [...corners.values()].forEach((p, i) => mesh.setMatrixAt(i, m.makeTranslation(...p)));
    mesh.count = corners.size;
    return mesh;
  }
  function emptyNeighbourSites() {
    const occupied = new Set(sites().map(siteKey));
    const out = new Map();
    for (const s of sites()) for (const d of DIRECTIONS) {
      if (Math.abs(d[0]) + Math.abs(d[1]) + Math.abs(d[2]) !== 1) continue;
      const n = s.map((c, i) => c + d[i]);
      if (!occupied.has(siteKey(n))) out.set(siteKey(n), n);
    }
    return [...out.values()];
  }
  // Euclid's roofs: the cube see-through inside, the six roofs on it (a little see-through, so the cube shows), crisp edges.
  const roofMaterial = new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, transparent: true, opacity: 0.88, depthWrite: false, flatShading: true });
  const roofCubeMaterial = new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, transparent: true, opacity: 0.3, depthWrite: false, polygonOffset: true, polygonOffsetFactor: 2, polygonOffsetUnits: 2 });
  let roofsDrawn = null; // the browser tests' probe
  function drawRoofs() {
    const h = roofHOfU(view.roofU), R = roofsAt(h), O = [0, 0, 0];
    const cube = roofCube().map((polygon) => ({ polygon, offset: O, colour: new THREE.Color(KIND_COLOR.cube), record: null }));
    const cubeEdges = roofCube().flatMap((f) => f.map((a, i) => ({ a, b: f[(i + 1) % 4], offset: O })));
    const polys = [], edges = [];
    for (const r of R) for (const f of r.faces) {
      polys.push({ polygon: f, offset: O, colour: new THREE.Color(ROOF_AXIS_COLOR[r.axis]), record: null });
      f.forEach((a, i) => { const b = f[(i + 1) % f.length]; if (Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]) > 1e-9) edges.push({ a, b, offset: O }); });
    }
    const [cm, cl] = meshOf(cube, cubeEdges, roofCubeMaterial, 0x5a6b80, 'roofCube');
    const [rm, rl] = meshOf(polys, edges, roofMaterial, EDGE_COLOR, 'roofs');
    roofMaterial.opacity = 0.88 * opacity; cm.renderOrder = 0; rm.renderOrder = 1;
    cm.visible = rm.visible = !skeleton;
    if (skeleton) { rl.material.color.setHex(GHOST_COLOR()); cl.material.color.setHex(GHOST_COLOR()); }
    group.add(cm, cl, rm, rl);
    roofsDrawn = { h, stop: roofStopOf(h)?.key ?? null, roofs: R.length, roofFaces: polys.length, cubeFaces: cube.length };
  }
  const fitRoofs = () => fitView([0, 0, 0], 2.15 * WS);
  // DICTO's roof pieces (2026-12-10): P (roofs out on four faces, two folded in) violet with gold hollows, Q (out on two, in on four)
  // teal with pale hollows; one piece, the pair, or a 2×2×2 block (a 3-D checkerboard), pulled apart on the slider (roof-pq.js).
  let pqDrawn = null; // the browser tests' probe
  const PQ_COLOUR = { P: { out: 0x7a5cc8, in: 0xe0b850 }, Q: { out: 0x3f9a8a, in: 0xd8d0b8 } };
  function drawRoofPQ() {
    const items = pqLayout(view.pqShow, view.pqApart / 1000), polys = [], edges = [];
    const faces = { P: pqPieceFaces('P', { turn: view.pqTurn }), Q: pqPieceFaces('Q', { turn: view.pqTurn }) };
    for (const it of items) for (const f of faces[it.kind]) {
      polys.push({ polygon: f.polygon, offset: it.offset, colour: new THREE.Color(PQ_COLOUR[it.kind][f.part]), record: null });
      f.polygon.forEach((a, i) => { const b = f.polygon[(i + 1) % f.polygon.length]; edges.push({ a, b, offset: it.offset }); });
    }
    const mat = new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, transparent: opacity < 1, opacity, depthWrite: opacity >= 1, flatShading: true });
    const [m, l] = meshOf(polys, edges, mat, EDGE_COLOR, 'roofPQ');
    m.userData.ownMaterial = true; m.visible = !skeleton;
    if (skeleton) l.material.color.setHex(GHOST_COLOR());
    group.add(m, l);
    pqDrawn = { show: view.pqShow, pieces: items.map((it) => it.kind).join(''), faces: polys.length, turn: view.pqTurn, apart: view.pqApart };
  }
  const fitPQ = () => fitView([0, 0, 0], (view.pqShow === 'block' ? 4.2 : view.pqShow === 'pair' ? 3.2 : 2.2) * (1 + 0.35 * view.pqApart / 1000) * WS);
  // Euclid's roofs · the 20 truncated triangles: the roofed cube at h (violet, see-through; true edges only), the cube's edges (green),
  // the six-corner loops coloured by their axis (one pair filled), and at h = 1/φ the heart (blue), the small circles, the pit walls.
  let ttDrawn = null; // the browser tests' probe
  // bold lines: one thin cylinder per segment (WebGL lines are one pixel wide)
  const tubeGeometry = new THREE.CylinderGeometry(1, 1, 1, 8, 1);
  function tubes(segs, hex, r = 0.024) {
    const mesh = new THREE.InstancedMesh(tubeGeometry, new THREE.MeshStandardMaterial({ color: skeleton ? GHOST_COLOR() : hex }), segs.length);
    const up = new THREE.Vector3(0, 1, 0), m = new THREE.Matrix4(), q = new THREE.Quaternion();
    segs.forEach(([a, b], i) => {
      const A = new THREE.Vector3(...a).multiplyScalar(WS), B = new THREE.Vector3(...b).multiplyScalar(WS), d = B.clone().sub(A), L = d.length();
      if (L < 1e-9) { mesh.setMatrixAt(i, m.makeScale(0, 0, 0)); return; }
      q.setFromUnitVectors(up, d.normalize());
      mesh.setMatrixAt(i, m.compose(A.clone().add(B).multiplyScalar(0.5), q, new THREE.Vector3(r, L, r)));
    });
    mesh.userData.ownMaterial = true;
    group.add(mesh);
    return mesh;
  }
  function drawTriangles() {
    const h = roofHOfU(view.ttU), flat = h === TT_H, O = [0, 0, 0], stack = view.ttStack;
    // the stack shows one axis (the chosen pair's, or the first): truncated triangle, regular hexagon, truncated triangle
    const pair = stack && view.ttPair === 'all' ? 0 : view.ttPair, one = pair !== 'all';
    const loops = stack || view.ttTri ? ttLoops(h).filter((l, i) => !one || ttPlanes()[i].axis === pair) : [];
    // the stack: only the three layers of one axis and the faint frame
    const walls = flat && !stack && view.ttWalls, heartOn = flat && !stack && view.ttHeart, circles = flat && !stack && view.ttCircles;
    // the stack is turned so its axis stands upright (the whole drawing; every other view keeps the world's frame)
    if (stack) group.quaternion.setFromUnitVectors(new THREE.Vector3(...TT_AXES[pair]), new THREE.Vector3(0, 1, 0));
    const mat = (o, extra = {}) => new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, transparent: o < 1, opacity: o, depthWrite: o >= 1, ...extra });
    const lineMat = (hex, lo = 1) => new THREE.LineBasicMaterial({ color: skeleton ? GHOST_COLOR() : hex, transparent: lo < 1, opacity: lo, depthWrite: lo >= 1 });
    const put = (polys, edges, o, edgeHex, order, extra, lineO = 1) => {
      const [m, l] = meshOf(polys, edges, mat(o * opacity, extra), edgeHex, 'roofTT');
      l.material.dispose(); l.material = lineMat(edgeHex, lineO);
      m.userData.ownMaterial = true; m.renderOrder = order; m.visible = !skeleton && polys.length > 0;
      group.add(m, l);
    };
    const col = (hex) => new THREE.Color(hex);
    // the quiet frame (at h = 1/φ with a hexagon kind on, or the stack): the solid very faint (its faces at 0.06, its edges at 0.3),
    // drawn 0.8% small (as the cards) so the loops on its faces stay in view; walls replace its faces. Otherwise (the roof slider off
    // 1/φ, DICTO 2026-12-09: "the slider view is nearly invisible") the solid reads as a solid: faces at 0.42, firm edges, and the
    // cube's edges in green. The cube's edges at 1/φ only on their toggle.
    const quiet = flat && (stack || TT_GROUPS[0].some((x) => view[x]));
    const S = roofedSolid(h), k = 0.992, sm = (p) => p.map((c) => c * k);
    put(walls ? [] : S.faces.map((f) => ({ polygon: f.map(sm), offset: O, colour: col(TT_COLOURS.dodeca), record: null })),
      S.edges.map(([a, b]) => ({ a: sm(a), b: sm(b), offset: O })), quiet ? 0.06 : 0.42, quiet ? TT_COLOURS.dodeca : TT_COLOURS.dodecaFirm, 2, { polygonOffset: true, polygonOffsetFactor: 2, polygonOffsetUnits: 2 }, quiet ? 0.3 : 1);
    const cubeOn = (view.ttCube || !flat) && !stack;
    if (cubeOn) put([], ttCubeEdges().map(([a, b]) => ({ a, b, offset: O })), 1, TT_COLOURS.cube, 0);
    // the loops: their sides in the axis colour (one LineSegments per axis colour); one pair filled (0.42), all 20 filled faintly with the heart
    const byAxis = new Map();
    for (const l of loops) { if (!byAxis.has(l.axis)) byAxis.set(l.axis, []); byAxis.get(l.axis).push(l); }
    const fill = one ? 0.42 : heartOn ? 0.13 : 0;
    if (!flat) {
      // off 1/φ the loops fold out of their plane: each a bold line (tubes), its best-fit plane faint, and a drop from each corner to it
      const segs = [], drops = [];
      for (const l of loops) {
        const { feet } = bestFitPlane(l.points);
        l.points.forEach((a, i) => { segs.push([a, l.points[(i + 1) % 6], l.axis]); drops.push({ a, b: feet[i], offset: O, axis: l.axis }); });
        put([{ polygon: feet, offset: O, colour: col(TT_AXIS_COLOURS[l.axis]), record: null }], drops.filter((d) => d.axis === l.axis), 0.2, TT_AXIS_COLOURS[l.axis], 3);
        drops.length = 0;
      }
      for (const axis of new Set(segs.map((x) => x[2]))) tubes(segs.filter((x) => x[2] === axis), TT_AXIS_COLOURS[axis]);
    }
    for (const [axis, L] of (flat ? byAxis : [])) {
      const polys = fill ? L.map((l) => ({ polygon: l.points, offset: O, colour: col(TT_AXIS_COLOURS[axis]), record: null })) : [];
      // a skew hexagon (off 1/φ) is filled as a fan from its centre, so its folds show
      const fan = polys.flatMap((q) => { const c = q.polygon.reduce((s, p) => s.map((x, i) => x + p[i] / 6), [0, 0, 0]); return q.polygon.map((p, i) => ({ ...q, polygon: [c, p, q.polygon[(i + 1) % 6]] })); });
      put(fan, L.flatMap((l) => l.points.map((a, i) => ({ a, b: l.points[(i + 1) % 6], offset: O }))), fill || 1, TT_AXIS_COLOURS[axis], 3);
    }
    // the central hexagons (h = 1/φ): regular (the stack's middle), mirror-plane and diagonal ones, one label colour per kind
    const hexes = [];
    if (flat && (stack || view.ttRegular)) for (const x of centralHexagons()) if (!one || x.axis === pair) hexes.push({ kind: 'regular', points: x.points });
    // the mirror and diagonal hexagons by cube (DICTO 2026-12-09: "less noisy"): one cube's set (light fill, thin outlines in the
    // kind's colour, the cube's edges faint and grey for reference) or all five (outlines only, each cube's set in its own muted colour)
    const byCube = shownByCube(), oneCube = view.ttCubeSet !== 'all';
    hexes.push(...byCube);
    for (const kind of ['regular', 'mirror', 'diagonal']) {
      const H = hexes.filter((x) => x.kind === kind);
      if (!H.length) continue;
      const sides = (X) => X.flatMap((x) => x.points.map((a, i) => ({ a, b: x.points[(i + 1) % 6], offset: O })));
      if (kind === 'regular') { put(H.map((x) => ({ polygon: x.points, offset: O, colour: col(HEX_KIND_COLOURS[kind]), record: null })), sides(H), one ? 0.55 : 0.2, HEX_KIND_COLOURS[kind], 3); continue; }
      if (oneCube) put(H.map((x) => ({ polygon: x.points, offset: O, colour: col(HEX_KIND_COLOURS[kind]), record: null })), sides(H), 0.16, HEX_KIND_COLOURS[kind], 3, undefined, 0.9);
      else for (let c = 0; c < 5; c++) { const Hc = H.filter((x) => x.cube === c); if (Hc.length) put([], sides(Hc), 1, CUBE_SET_COLOURS[c], 3); }
    }
    // the kaleidoscope: the 120 triangles the 15 mirror planes cut on the surface (thin neutral lines), with the mirror hexagons
    const kaleido = kaleidoOn() ? kaleidoscopeTriangles() : [];
    if (kaleido.length) put([], kaleido.flatMap((x) => x.polygon.map((a, i) => ({ a, b: x.polygon[(i + 1) % 3], offset: O }))), 1, KALEIDO_EDGE, 4, undefined, 0.75);
    const refCube = byCube.length > 0 && oneCube;
    // the reference cube: light grey thin rods (its edges are the diagonal hexagons' long sides, so a line would hide under theirs)
    if (refCube) tubes(fiveCubes()[view.ttCubeSet].edges, CUBE_REF_EDGE, 0.011);
    // corner dots only with a single pair (not in the stack)
    if (one && !stack && loops.length) {
      const mesh = new THREE.InstancedMesh(nodeGeometry, new THREE.MeshStandardMaterial({ color: TT_AXIS_COLOURS[pair] }), 12);
      const mx = new THREE.Matrix4(), s = new THREE.Matrix4().makeScale(0.6, 0.6, 0.6);
      loops.flatMap((l) => l.points).forEach((p, i) => mesh.setMatrixAt(i, mx.makeTranslation(...p.map((c) => c * WS)).multiply(s)));
      mesh.userData.ownMaterial = true;
      group.add(mesh);
    }
    if (heartOn) { const H = heart(); put(H.faces.map((f) => ({ polygon: f.polygon, offset: O, colour: col(TT_COLOURS.ico), record: null })), H.edges.map(([a, b]) => ({ a, b, offset: O })), 1, TT_COLOURS.icoEdge, 0, { polygonOffset: true, polygonOffsetFactor: 2, polygonOffsetUnits: 2 }); } // its faces lie in the 20 planes: pushed back so a filled pair shows over them
    if (walls) { const { walls: W } = pitWalls(); put(W.map((w) => ({ polygon: w.polygon, offset: O, colour: col(TT_AXIS_COLOURS[ttPlanes()[w.plane].axis]), record: null })), W.flatMap((w) => w.polygon.map((a, i) => ({ a, b: w.polygon[(i + 1) % 3], offset: O }))), 1, TT_COLOURS.wallEdge, 0); }
    if (circles) {
      const C = smallCircles().filter((c) => !one || c.axis === pair);
      for (const c of C) put([], c.points.map((a, i) => ({ a, b: c.points[(i + 1) % c.points.length], offset: O })), 1, TT_AXIS_COLOURS[c.axis], 4);
      const m = new THREE.Mesh(new THREE.SphereGeometry(Math.sqrt(3) * WS, 48, 32), new THREE.MeshStandardMaterial({ color: 0x2b261e, transparent: true, opacity: 0.22 * opacity, depthWrite: false }));
      m.userData.ownMaterial = true; m.renderOrder = 1; m.visible = !skeleton;
      group.add(m);
    }
    const count = (k) => hexes.filter((x) => x.kind === k).length;
    ttDrawn = { h, flat, pair, stack, loops: loops.length, defect: loops.length ? Math.max(...loops.map((l) => l.defect)) : 0, heart: heartOn, circles, walls, cube: cubeOn, dots: one && !stack && loops.length > 0,
      quiet, tubes: flat ? 0 : loops.length * 6,
      upright: stack ? new THREE.Vector3(...TT_AXES[pair]).applyQuaternion(group.quaternion).y : null,
      regular: count('regular'), mirror: count('mirror'), diagonal: count('diagonal'),
      cubeSet: view.ttCubeSet, cubesShown: [...new Set(byCube.map((x) => x.cube))].sort(), refCube, align: alignNow(), kaleido: kaleido.length };
  }
  // the mirror and diagonal hexagons shown (h = 1/φ, not the stack), each with its cube; Align: the direction seeing most of them edge-on
  function shownByCube() {
    if (roofHOfU(view.ttU) !== TT_H || view.ttStack || !(view.ttMirror || view.ttDiagonal)) return [];
    return irregularCentralHexagons().filter((x) => (x.kind === 'mirror' && view.ttMirror) || (x.kind === 'diagonal' && view.ttDiagonal))
      .map((x) => ({ ...x, cube: hexagonCube(x) })).filter((x) => view.ttCubeSet === 'all' || x.cube === view.ttCubeSet);
  }
  function kaleidoOn() { return view.ttKaleido && view.ttMirror && roofHOfU(view.ttU) === TT_H && !view.ttStack; }
  function alignNow() { const H = view.ttAlign ? shownByCube() : []; return H.length ? ttAlign(H, view.ttCubeSet) : null; }
  // a hair off the direction, so the camera's up (y) is never along it
  const alignDir = (d) => { const e = Math.abs(d[1]) > 0.99 ? [1e-3, 0, 0] : [0, 1e-3, 0], v = d.map((x, i) => x + e[i]), n = Math.hypot(...v); return v.map((x) => x / n); };
  const ttAxis = () => (view.ttPair === 'all' ? 0 : view.ttPair);
  const ttDir = () => (view.ttStack ? ttViewDir('stack') : alignNow() ? alignDir(alignNow().dir) : view.ttAlong ? ttViewDir('along', ttAxis()) : view.ttPair === 'all' ? ttViewDir('all') : ttViewDir('pair', view.ttPair));
  // at h = 1/φ the dodecahedron (circumradius √3); off it one radius for the whole slider, the largest solid's (the rhombic
  // dodecahedron at h = 1, corners (±2, 0, 0): radius 2) with the same margin, so the solid grows on screen and never leaves the view
  const fitTriangles = () => fitView([0, 0, 0], (roofHOfU(view.ttU) !== TT_H ? 2.08 : view.ttCircles ? 1.85 : 1.8) * WS, ttDir(), true);
  // The paper's views: each figure's scene (cell units, scaled here), one material per layer, the insphere where the figure has it.
  let paperDrawn = null; // the browser tests' probe
  function drawPaper() {
    const fig = paperFig(), sc = paperScene(fig, paperOpts());
    const W = (p) => p.map((c) => c * WS);
    let faces = 0;
    sc.layers.forEach((L, i) => {
      const polys = L.polys.map((q) => ({ polygon: q.polygon, offset: W(q.offset), colour: new THREE.Color(q.colour), record: null }));
      const edges = L.edges.map((e) => ({ a: e.a, b: e.b, offset: W(e.offset) }));
      const o = L.opacity * opacity;
      const material = new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, transparent: o < 1, opacity: o, depthWrite: o >= 1, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1 });
      const [mesh, lines] = meshOf(polys, edges, material, skeleton ? GHOST_COLOR() : L.edgeColor, 'paper');
      mesh.userData.ownMaterial = true;
      mesh.renderOrder = o < 1 ? 1 + i : 0;
      // drawn over the solids around it, as the paper's Figs. 1–2 show the icosahedron
      if (L.onTop) { material.depthTest = false; material.depthWrite = false; mesh.renderOrder = 50; }
      mesh.visible = !skeleton && polys.length > 0;
      faces += polys.length;
      group.add(mesh, lines);
    });
    for (const s of sc.spheres) {
      const m = new THREE.Mesh(new THREE.SphereGeometry(s.r * WS, 48, 32), new THREE.MeshStandardMaterial({ color: s.colour, transparent: true, opacity: s.opacity * opacity, depthWrite: false }));
      m.position.set(...W(s.centre));
      m.userData.ownMaterial = true;
      m.renderOrder = 10;
      m.visible = !skeleton;
      group.add(m);
    }
    if (sc.nodes.length) {
      const mesh = new THREE.InstancedMesh(nodeGeometry, nodeMaterial, sc.nodes.length);
      const mx = new THREE.Matrix4();
      sc.nodes.forEach((p, i) => mesh.setMatrixAt(i, mx.makeTranslation(...W(p))));
      group.add(mesh);
    }
    paperDrawn = { fig, layers: sc.layers.length, faces, spheres: sc.spheres.length, nodes: sc.nodes.length, t: sc.t ?? null, stop: fig === 'fig10' ? partialStopOfU(view.partialU)?.key ?? null : null };
  }
  const paperOpts = () => ({ u: view.partialU, aspect: window.innerWidth / Math.max(1, window.innerHeight) });
  const fitPaper = () => { const f = paperScene(paperFig(), paperOpts()).fit; fitView(f.centre.map((c) => c * WS), f.r * WS, f.dir ?? [0.6, 0.45, 1], true); };
  const fitOwn = () => (pqOn() ? fitPQ() : roofsOn() ? fitRoofs() : ttOn() ? fitTriangles() : paperFig() ? fitPaper() : fitBuild());
  function rebuild() {
    renderInfo();
    clearGroup();
    group.quaternion.identity(); // the truncated triangles' stack turns the drawing; every other view keeps the world's frame
    if (!active) return;
    if (roofsOn()) { drawRoofs(); renderPanel(); return; }
    if (pqOn()) { drawRoofPQ(); renderPanel(); return; }
    if (ttOn()) { drawTriangles(); renderInfo(); renderPanel(); return; }
    if (paperFig()) { drawPaper(); renderPanel(); return; }
    pieceMaterial.transparent = opacity < 1;
    pieceMaterial.opacity = opacity;
    pieceMaterial.depthWrite = opacity >= 1;
    if (solids.size) {
      const items = view.mode === 'merged' ? sites().map((site) => ({ site, kind: 'dodeca' })) : drawList();
      // X-ray: one mesh per solid kind, each with its own see-through level.
      const layers = view.mode === 'merged' ? [{ ...mergedPolys(), material: pieceMaterial }]
        : view.xray ? NESTING.filter((kind) => items.some((it) => it.kind === kind)).map((kind, rank) => {
          const own = items.filter((it) => it.kind === kind);
          const o = xrayOpacity(rank) * opacity;
          const material = pieceMaterial.clone();
          Object.assign(material, { transparent: o < 1, opacity: o, depthWrite: o >= 1 });
          material.polygonOffsetUnits = 1 + 16 * (NESTING.length - 1 - NESTING.indexOf(kind));
          return { ...solidPolys(own, colourOf), material, order: rank };
        })
        // One mesh per kind, inner kinds pushed back in depth: some share faces exactly (8 icosahedron
        // faces lie in the octahedron's planes), and the outer one should win there.
        : NESTING.filter((kind) => items.some((it) => it.kind === kind)).map((kind) => {
          const material = pieceMaterial.clone();
          material.polygonOffsetUnits = 1 + 16 * (NESTING.length - 1 - NESTING.indexOf(kind));
          return { ...solidPolys(items.filter((it) => it.kind === kind), colourOf, opacity >= 1 && (view.mode === 'built' || view.mode === 'checker')), material };
        });
      for (const { polys, edges, material, order = 0 } of layers) {
        const [mesh, lines] = meshOf(polys, edges, material, EDGE_COLOR, 'piece');
        if (material !== pieceMaterial) mesh.userData.ownMaterial = true;
        mesh.renderOrder = order;
        mesh.visible = !skeleton;
        if (skeleton) lines.material.color.setHex(GHOST_COLOR());
        group.add(mesh, lines);
        pickTargets.push(mesh);
      }
      if (view.vertices !== 'off') group.add(nodeMarkers(items));
      if (latticeView) {
        const ghosts = nearestCap(emptyNeighbourSites(), sites()).map((site) => ({ site, kind: view.piece }));
        if (ghosts.length) {
          const g = solidPolys(ghosts, () => new THREE.Color(GHOST_COLOR()));
          const [gm, gl] = meshOf(g.polys, g.edges, ghostMaterial, GHOST_COLOR(), 'ghost');
          group.add(gm, gl);
          pickTargets.push(gm);
        }
      }
    } else {
      const f = solidPolys([{ site: [0, 0, 0], kind: view.piece }], () => new THREE.Color(FIRST_COLOR()));
      const [mesh, lines] = meshOf(f.polys, f.edges, firstMaterial, FIRST_COLOR(), 'first');
      group.add(mesh, lines);
      pickTargets.push(mesh);
    }
    renderPanel();
  }

  // ---- building ----
  function commit() { save(); rebuild(); onChange(); }
  // Keep the whole build in view (fitView only ever zooms out).
  function fitBuild() {
    const S = sites();
    if (!S.length) { fitView([0, 0, 0], 2.2 * WS); return; }
    const C = S.map(centreOf);
    const c = [0, 1, 2].map((a) => C.reduce((t, o) => t + o[a], 0) / C.length);
    const r = Math.max(...C.map((o) => Math.hypot(...o.map((v, a) => v - c[a])))) + 1.8 * WS;
    fitView(c, r);
  }
  const pieceName = (kind) => t(`roofFold.${kind}`, lang());
  function add(site, kind) {
    const k = solidKey(site, kind);
    if (solids.has(k)) return false;
    solids.set(k, { site: [...site], kind });
    commit();
    fitBuild();
    return true;
  }
  // The neighbouring site whose direction best matches the face's outward normal.
  function siteAcross(site, normal) {
    let best = null, bestDot = -Infinity;
    for (const d of DIRECTIONS) {
      const dd = (d[0] * normal.x + d[1] * normal.y + d[2] * normal.z) / Math.hypot(...d);
      if (dd > bestDot) { bestDot = dd; best = d; }
    }
    return site.map((c, i) => c + best[i]);
  }
  function handleTap(hit, mode) {
    if (ownScene()) return false; // Euclid's roofs and the paper's views: a scene to look at, nothing to build
    const tag = hit.object.userData.roofFold;
    const record = hit.object.userData.records?.[hit.faceIndex];
    if (!tag || !record) return false;
    const chisel = mode === 'chisel';
    if (tag === 'first' || tag === 'ghost') return chisel ? false : add(record.site, view.piece);
    if (chisel) {
      // As built, the tapped solid goes; in a redrawn view, everything at that site.
      const asBuilt = view.mode === 'built' || view.mode === 'checker';
      const gone = asBuilt ? [solidKey(record.site, record.kind)] : ROOF_FOLD_KINDS.map((k) => solidKey(record.site, k));
      if (!gone.some((k) => solids.delete(k))) return false;
      commit();
      return true;
    }
    if (!solids.has(solidKey(record.site, view.piece))) {
      add(record.site, view.piece);
      showHudPrompt(t('roofFold.prompt.inside', lang(), { piece: pieceName(view.piece) }), 3000);
      return true;
    }
    const across = siteAcross(record.site, hit.face.normal);
    if (add(across, view.piece)) return true;
    showHudPrompt(t('roofFold.prompt.taken', lang(), { piece: pieceName(view.piece) }), 2500);
    return false;
  }

  // ---- info ----
  const info = document.createElement('div');
  info.id = 'worldrooffold-info';
  info.className = 'qc-info';
  info.setAttribute('aria-live', 'polite');
  document.body.appendChild(info);
  function renderInfo() {
    const show = active && infoOpen && (!ownScene() || ttOn());
    info.classList.toggle('visible', show);
    if (!show) return;
    const L = lang();
    // the truncated triangles: the details the one-line caption leaves out
    if (ttOn()) {
      const h = roofHOfU(view.ttU), flat = h === TT_H, num = (x) => x.toLocaleString(L, { minimumFractionDigits: 3, maximumFractionDigits: 3 });
      const lines = [t('roofFold.tt.cap', L), `h = ${flat ? `1/φ ≈ ${num(h)}` : num(h)} · ${flat ? t('roofFold.tt.flat', L) : t('roofFold.tt.skew', L, { d: num(ttDrawn?.defect ?? 0) })}`];
      if (view.ttStack) lines.push(t('roofFold.tt.capStack', L));
      else {
        if (view.ttPair !== 'all') lines.push(t('roofFold.tt.capPair', L));
        for (const [k, c] of [['ttTri', 'capTri'], ['ttRegular', 'capRegular'], ['ttMirror', 'capMirror'], ['ttDiagonal', 'capDiagonal'], ['ttHeart', 'capHeart'], ['ttCircles', 'capCircles'], ['ttWalls', 'capWalls']]) if (flat && view[k]) lines.push(t(`roofFold.tt.${c}`, L));
        if (shownByCube().length) lines.push(t('roofFold.tt.capCubes', L));
        if (kaleidoOn()) lines.push(t('roofFold.tt.capKaleido', L));
      }
      if (!flat && TT_GROUPS.flat().concat('ttStack').some((k) => k !== 'ttTri' && view[k])) lines.push(t('roofFold.tt.onlyFlat', L));
      info.replaceChildren(...lines.map((text) => { const d = document.createElement('div'); d.textContent = text; return d; }));
      return;
    }
    const all = [...solids.values()];
    const count = (k) => all.filter((s) => s.kind === k).length;
    const S = sites();
    const even = S.filter((s) => !odd(s)).length;
    const alternating = ALTERNATING.includes(view.mode);
    const row = (k, v) => `<div><span class="w4d-info-k">${k}</span> ${v}</div>`;
    info.innerHTML = [
      row(t('roofFold.info.solids', L), all.length ? ROOF_FOLD_KINDS.filter((k) => count(k)).map((k) => `${t(`roofFold.${k}`, L)} ${count(k)}`).join(', ') : t('hull.info.none', L)),
      all.length ? row(t('roofFold.info.sites', L), t('roofFold.info.siteCounts', L, { n: S.length, even, odd: S.length - even })) : '',
      row(t('roofFold.info.group', L), alternating ? ROOF_FOLD_PATTERNS[patternName()].group : 'Pm-3 (No. 200)'),
      row(t('krp.record', L), `${t(`roofFold.${view.piece}`, L)}: ${recordLine(view.piece, L)}`),
    ].join('');
  }

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldrooffold-panel';
  panel.className = 'qc-panel';
  panel.innerHTML = `
    <div class="w4d-row"><label class="hull-pick"><span class="rf-piece-label"></span> <select class="hull-select" data-select="piece"></select></label></div>
    <div class="w4d-row"><label class="hull-pick"><span class="rf-view-label"></span> <select class="hull-select" data-select="mode"></select></label></div>
    <div class="w4d-row rf-roof-row"><label class="hull-pick"><span class="rf-roof-label"></span> <input type="range" class="st-slider" min="0" max="1000" step="1"></label></div>
    <div class="w4d-row ch-param-caption rf-roof-caption" aria-live="polite"></div>
    <div class="w4d-row rf-partial-row"><label class="hull-pick"><span class="rf-partial-label"></span> <input type="range" class="st-slider" min="0" max="1000" step="1"></label></div>
    <div class="w4d-row ch-param-caption rf-paper-caption" aria-live="polite"></div>
    <div class="w4d-row rf-tt-row"><label class="hull-pick"><span class="rf-tt-pair-label"></span> <select class="hull-select" data-select="ttPair"></select></label></div>
    <div class="w4d-row w4d-options rf-tt-options"></div>
    <div class="w4d-row rf-tt-cube-row"><label class="hull-pick"><span class="rf-tt-cube-label"></span> <select class="hull-select" data-select="ttCubeSet"></select></label></div>
    <div class="w4d-row rf-tt-h-row"><label class="hull-pick"><span class="rf-tt-h-label"></span> <input type="range" class="st-slider" min="0" max="1000" step="1"></label></div>
    <div class="rf-tt-stops"></div>
    <div class="w4d-row ch-param-caption rf-tt-caption" aria-live="polite"></div>
    <div class="w4d-row rf-pq-row"><label class="hull-pick"><span class="rf-pq-show-label"></span> <select class="hull-select" data-select="pqShow"></select></label></div>
    <div class="w4d-row rf-pq-apart-row"><label class="hull-pick"><span class="rf-pq-apart-label"></span> <input type="range" class="st-slider" min="0" max="1000" step="1"></label></div>
    <div class="w4d-row w4d-options rf-pq-options"></div>
    <div class="w4d-row ch-param-caption rf-pq-caption" aria-live="polite"></div>
    <div class="w4d-row rf-pattern-row"><label class="hull-pick"><span class="rf-pattern-label"></span> <select class="hull-select" data-select="pattern"></select></label></div>
    <div class="w4d-row w4d-options"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'roof-fold');
  const pieceSelect = panel.querySelector('[data-select="piece"]');
  const modeSelect = panel.querySelector('[data-select="mode"]');
  const optionsRow = panel.querySelector('.w4d-options:not(.rf-tt-options):not(.rf-pq-options)');
  const patternRow = panel.querySelector('.rf-pattern-row');
  const patternSelect = panel.querySelector('[data-select="pattern"]');
  const roofRow = panel.querySelector('.rf-roof-row'), roofInput = roofRow.querySelector('input'), roofCaption = panel.querySelector('.rf-roof-caption');
  const partialRow = panel.querySelector('.rf-partial-row'), partialInput = partialRow.querySelector('input'), paperCaption = panel.querySelector('.rf-paper-caption');
  const ttRow = panel.querySelector('.rf-tt-row'), ttPairSelect = ttRow.querySelector('select'), ttOptions = panel.querySelector('.rf-tt-options');
  const ttCubeRow = panel.querySelector('.rf-tt-cube-row'), ttCubeSelect = ttCubeRow.querySelector('select');
  // the roof slider's stops (DICTO 2026-12-09: "stops might be useful on slider"): a tick under the track at h = 0, 1/φ, 1 and a
  // tappable label (44 px targets; short labels on narrow screens); the current stop's label highlighted
  const ttStops = panel.querySelector('.rf-tt-stops');
  if (!document.getElementById('rf-tt-stops-style')) {
    const st = document.createElement('style');
    st.id = 'rf-tt-stops-style';
    st.textContent = `#worldrooffold-panel .rf-tt-stops { order: 10; position: relative; height: 48px; margin-top: -8px; align-self: flex-start; } /* order 10: with the slider row (index.html) */
#worldrooffold-panel .rf-tt-stops .tick { position: absolute; top: 0; width: 2px; height: 9px; margin-left: -1px; background: var(--accent); opacity: 0.8; }
#worldrooffold-panel .rf-tt-stops button { position: absolute; top: 4px; min-width: 44px; min-height: 44px; padding: 8px 2px 4px; background: none; border: none;
  color: var(--accent); font: var(--text-xs) var(--font-ui); opacity: 0.75; cursor: pointer; touch-action: manipulation; white-space: nowrap; }
#worldrooffold-panel .rf-tt-stops button.active { opacity: 1; font-weight: 700; color: var(--accent-strong); }
#worldrooffold-panel .rf-tt-stops .short { display: none; }
@media (max-width: 600px) { #worldrooffold-panel .rf-tt-stops .long { display: none; } #worldrooffold-panel .rf-tt-stops .short { display: inline; } }`;
    document.head.appendChild(st);
  }
  const TT_STOP_KEYS = ['cube', 'dodeca', 'rhombic'];
  // lay the ticks under the thumb's centre at each stop (the track runs from one thumb radius, 20 px, to the other end less one)
  function placeTtStops() {
    if (!ttStops.isConnected || ttStops.style.display === 'none') return;
    const ir = ttInput.getBoundingClientRect(), pr = ttStops.parentElement.getBoundingClientRect();
    if (!ir.width) return;
    ttStops.style.width = `${ir.width}px`; ttStops.style.marginLeft = `${ir.left - pr.left - (parseFloat(getComputedStyle(ttStops.parentElement).paddingLeft) || 0)}px`;
    const R0 = 20, W = ir.width;
    TT_STOP_KEYS.forEach((k, i) => {
      const x = R0 + (ROOF_STOP_U[k] / 1000) * (W - 2 * R0);
      ttStops.querySelector(`.tick[data-stop="${k}"]`).style.left = `${x}px`;
      const b = ttStops.querySelector(`button[data-stop="${k}"]`);
      b.style.left = `${x}px`;
      b.style.transform = i === 0 ? 'translateX(-22px)' : i === 2 ? 'translateX(calc(-100% + 22px))' : 'translateX(-50%)';
    });
  }
  window.addEventListener('resize', () => requestAnimationFrame(placeTtStops));
  const pqRow = panel.querySelector('.rf-pq-row'), pqSelect = pqRow.querySelector('select'), pqApartRow = panel.querySelector('.rf-pq-apart-row'), pqApartInput = pqApartRow.querySelector('input');
  const pqOptions = panel.querySelector('.rf-pq-options'), pqCaption = panel.querySelector('.rf-pq-caption');
  const ttHRow = panel.querySelector('.rf-tt-h-row'), ttInput = ttHRow.querySelector('input'), ttCaption = panel.querySelector('.rf-tt-caption');
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang();
    panel.querySelector('.rf-piece-label').textContent = t('hull.piece', L);
    panel.querySelector('.rf-view-label').textContent = t('roofFold.view', L);
    pieceSelect.innerHTML = ROOF_FOLD_KINDS.map((k) => `<option value="${k}"${k === view.piece ? ' selected' : ''}>${t(`roofFold.${k}`, L)}</option>`).join('');
    const opt = (v, label) => `<option value="${v}"${v === view.mode ? ' selected' : ''}>${label}</option>`;
    modeSelect.innerHTML = `<optgroup label="${t('roofFold.paper.group', L)}">${PAPER_FIGS.map((f) => opt(`paper-${f}`, t(`roofFold.paper.${f}`, L))).join('')}</optgroup>`
      + `<optgroup label="${t('roofFold.paper.buildGroup', L)}">${VIEWS.map((v) => opt(v, t(`roofFold.view.${v}`, L))).join('')}</optgroup>`;
    patternRow.style.display = ALTERNATING.includes(view.mode) && view.mode !== 'dodecaDogstar' ? '' : 'none';
    // The paper's views: the figure's one-line caption; Fig. 10 its t slider with t's exact value at the named depths
    const fig = paperFig();
    paperCaption.style.display = fig ? '' : 'none';
    partialRow.style.display = fig === 'fig10' ? '' : 'none';
    if (fig) {
      const num = (x, d) => x.toLocaleString(L, { minimumFractionDigits: d, maximumFractionDigits: d });
      const line = t(`roofFold.paper.cap.${fig}`, L, { mu18: num(DICE.d18.mu, 12), mu20: `${DICE.d20.exact} ≈ ${num(DICE.d20.mu, 12)}` });
      const lines = [t(`roofFold.paper.${fig}`, L), line];
      if (fig === 'fig10') {
        const st = partialStopOfU(view.partialU), tv = partialTOfU(view.partialU);
        panel.querySelector('.rf-partial-label').textContent = t('roofFold.paper.t', L);
        partialInput.value = String(view.partialU);
        lines.push(`t = ${st ? (st.exact.length > 1 ? `${st.exact} ≈ ${num(tv, 4)}` : st.exact) + ` · ${t(`roofFold.paper.stop.${st.key}`, L)}` : num(tv, 3)}`);
      }
      // one line each (the row is a wrapping flex row): the figure's name, its caption, Fig. 10's t
      paperCaption.replaceChildren(...lines.map((text, i) => { const d = document.createElement(i ? 'div' : 'strong'); d.textContent = text; d.style.flexBasis = '100%'; return d; }));
    }
    // Euclid's roofs: its slider and readout; the build's controls (piece, pattern, options) do not apply there and hide
    const roofs = roofsOn();
    roofRow.style.display = roofCaption.style.display = roofs ? '' : 'none';
    pieceSelect.closest('.w4d-row').style.display = optionsRow.style.display = roofs || fig || ttOn() || pqOn() ? 'none' : '';
    const pq = pqOn();
    pqRow.style.display = pqApartRow.style.display = pqOptions.style.display = pqCaption.style.display = pq ? '' : 'none';
    if (pq) {
      panel.querySelector('.rf-pq-show-label').textContent = t('roofFold.pq.show', L);
      pqSelect.innerHTML = PQ_SHOWS.map((k) => `<option value="${k}"${k === view.pqShow ? ' selected' : ''}>${t(`roofFold.pq.${k}`, L)}</option>`).join('');
      panel.querySelector('.rf-pq-apart-label').textContent = t('roofFold.pq.apart', L);
      pqApartInput.value = String(view.pqApart);
      pqOptions.innerHTML = `<button type="button" data-pq="turn" class="${view.pqTurn ? 'active' : ''}">${t('roofFold.pq.turn', L)}</button>`;
      pqCaption.textContent = t(`roofFold.pq.cap.${view.pqShow}`, L);
    }
    // Euclid's roofs · the 20 truncated triangles: which pair, the toggles, the roof height, the caption (one line each)
    const tt = ttOn();
    ttRow.style.display = ttOptions.style.display = ttHRow.style.display = ttCaption.style.display = ttStops.style.display = tt ? '' : 'none';
    // the Cube picker and Align: only with the mirror or diagonal hexagons shown
    const cubesOn = tt && shownByCube().length > 0;
    ttCubeRow.style.display = cubesOn ? '' : 'none';
    if (tt) {
      const h = roofHOfU(view.ttU), flat = h === TT_H, num = (x, d) => x.toLocaleString(L, { minimumFractionDigits: d, maximumFractionDigits: d });
      panel.querySelector('.rf-tt-pair-label').textContent = t('roofFold.tt.show', L);
      ttPairSelect.innerHTML = [`<option value="all"${view.ttPair === 'all' ? ' selected' : ''}>${t('roofFold.tt.all', L)}</option>`,
        ...Array.from({ length: 10 }, (_, k) => `<option value="${k}"${view.ttPair === k ? ' selected' : ''}>${t(ttPlanes()[2 * k].cubeCorners === 2 ? 'roofFold.tt.pairEdge' : 'roofFold.tt.pairDiag', L, { n: k + 1 })}</option>`)].join('');
      // the hexagon kinds' buttons carry their colour (the truncated triangles': the first axis colour) as a swatch
      const hex6 = (c) => `#${c.toString(16).padStart(6, '0')}`;
      const SW = { tri: TT_AXIS_COLOURS[0], regular: HEX_KIND_COLOURS.regular, mirror: HEX_KIND_COLOURS.mirror, diagonal: HEX_KIND_COLOURS.diagonal };
      const btn = (key) => `<button type="button" data-tt="${key}" class="${view[TT_TOGGLES[key]] ? 'active' : ''}">${SW[key] !== undefined ? `<span aria-hidden="true" style="display:inline-block;width:0.8em;height:0.8em;border-radius:2px;margin-right:0.35em;vertical-align:-0.05em;background:${hex6(SW[key])}"></span>` : ''}${t(`roofFold.tt.${key}`, L)}</button>`;
      // two rows: the hexagon kinds (and Combine), then the stack, the heart, circles, walls, the cube, the axis, Info
      const brk = '<div style="flex-basis:100%;height:0"></div>';
      panel.querySelector('.rf-tt-cube-label').textContent = t('roofFold.tt.cubePick', L);
      ttCubeSelect.innerHTML = [...Array.from({ length: 5 }, (_, k) => `<option value="${k}"${view.ttCubeSet === k ? ' selected' : ''}>${t('roofFold.tt.cubeN', L, { n: k + 1 })}</option>`),
        `<option value="all"${view.ttCubeSet === 'all' ? ' selected' : ''}>${t('roofFold.tt.cubeAll', L)}</option>`].join('');
      ttOptions.innerHTML = ['tri', 'regular', 'mirror', 'diagonal', 'combine'].map(btn).join('') + (cubesOn ? btn('align') : '') + (cubesOn && view.ttMirror ? btn('kaleido') : '') + brk
        + ['stack', 'heart', 'circles', 'walls', 'cube', 'along'].map(btn).join('')
        + `<button type="button" data-tt="info" class="${infoOpen ? 'active' : ''}">${t('hyper.info', L)}</button>`;
      // the slider's label carries h, and whether the six corners are flat
      panel.querySelector('.rf-tt-h-label').textContent = `${t('roofFold.roofs.h', L)} = ${flat ? '1/φ' : num(h, 3)}${flat ? '' : ` · ${t('roofFold.tt.notFlat', L)}`}`;
      ttInput.value = String(view.ttU);
      ttStops.innerHTML = TT_STOP_KEYS.map((k) => `<span class="tick" data-stop="${k}"></span><button type="button" data-stop="${k}" class="${view.ttU === ROOF_STOP_U[k] ? 'active' : ''}"><span class="long">${t(`roofFold.tt.stop.${k}`, L)}</span><span class="short">${t(`roofFold.tt.stopShort.${k}`, L)}</span></button>`).join('');
      requestAnimationFrame(placeTtStops);
      // one line: the name and the long/short pattern of what is shown (details in the Info panel)
      const shown = view.ttStack ? [t('roofFold.tt.lineStack', L)]
        : [['ttTri', 'lineTri'], ['ttRegular', 'lineRegular'], ['ttMirror', 'lineMirror'], ['ttDiagonal', 'lineDiagonal']].filter(([k]) => view[k] && (flat || k === 'ttTri'))
          .map(([k, c]) => (k === 'ttMirror' || k === 'ttDiagonal' ? t(`roofFold.tt.${c}${view.ttCubeSet === 'all' ? 'All' : 'Cube'}`, L, { n: view.ttCubeSet === 'all' ? '' : view.ttCubeSet + 1 }) : t(`roofFold.tt.${c}`, L)));
      if (kaleidoOn()) shown.push(t('roofFold.tt.lineKaleido', L));
      const al = alignNow();
      if (al) shown.push(t('roofFold.tt.aligned', L, { what: t(`roofFold.tt.alignOn.${al.family}`, L), k: al.count, n: al.of }));
      const line = document.createElement('strong');
      line.textContent = shown.length ? (al ? `${shown.slice(0, -1).join(' | ')} · ${shown.at(-1)}` : shown.join(' | ')) : t('roofFold.view.roofTT', L);
      line.style.flexBasis = '100%';
      // off 1/φ: how far the corners are from their best-fit planes
      if (!flat && view.ttTri) { const d = document.createElement('div'); d.textContent = t('roofFold.tt.skew', L, { d: num(ttDrawn?.defect ?? 0, 3) }); d.style.flexBasis = '100%'; ttCaption.replaceChildren(line, d); }
      else ttCaption.replaceChildren(line);
    }
    if (roofs) {
      const h = roofHOfU(view.roofU), st = roofStopOf(h);
      panel.querySelector('.rf-roof-label').textContent = t('roofFold.roofs.h', L);
      roofInput.value = String(view.roofU);
      roofCaption.textContent = `h = ${h.toLocaleString(L, { minimumFractionDigits: 3, maximumFractionDigits: 3 })}${st ? ` · ${t(`roofFold.roofs.${st.key}`, L)}` : ''}`;
    }
    panel.querySelector('.rf-pattern-label').textContent = t('roofFold.pattern', L);
    patternSelect.innerHTML = PATTERNS.filter((p) => p !== 'octants' || view.mode === 'checker')
      .map((p) => `<option value="${p}"${p === patternName() ? ' selected' : ''}>${t(`roofFold.pattern.${p}`, L)}</option>`).join('');
    // Checkerboard colours by the pattern itself; X-ray doesn't apply to the merged surface.
    optionsRow.innerHTML = [
      view.mode === 'checker' ? '' : `<button type="button" data-opt="parity" class="${view.parity ? 'active' : ''}">${t('roofFold.parity', L)}</button>`,
      view.mode === 'merged' ? '' : `<button type="button" data-opt="xray" class="${view.xray ? 'active' : ''}">${t('roofFold.xray', L)}</button>`,
      `<button type="button" data-opt="turnOdd" class="${view.turnOdd ? 'active' : ''}">${t('roofFold.turnOdd', L)}</button>`,
      `<button type="button" data-opt="vertices" class="${view.vertices !== 'off' ? 'active' : ''}">${t('roofFold.vertices', L)}: ${t(`roofFold.vertices.${view.vertices}`, L)}</button>`,
      `<button type="button" data-opt="info" class="${infoOpen ? 'active' : ''}">${t('hyper.info', L)}</button>`,
    ].join('');
  }
  pqSelect.addEventListener('change', () => {
    if (!PQ_SHOWS.includes(pqSelect.value)) return;
    view.pqShow = pqSelect.value; save(); rebuild(); fitPQ();
  });
  pqApartInput.addEventListener('input', () => {
    const u = Math.max(0, Math.min(1000, Number(pqApartInput.value)));
    if (u === view.pqApart) return;
    view.pqApart = u; save(); rebuild();
  });
  pqOptions.addEventListener('click', (ev) => {
    if (!ev.target.closest('button[data-pq="turn"]')) return;
    view.pqTurn = !view.pqTurn; save(); rebuild();
  });
  pieceSelect.addEventListener('change', () => {
    if (!ROOF_FOLD_KINDS.includes(pieceSelect.value)) return;
    view.piece = pieceSelect.value;
    save();
    rebuild();
  });
  // the roof slider snaps to a stop within 20 of it
  roofInput.addEventListener('input', () => {
    let u = Number(roofInput.value);
    const st = ROOF_STOPS.find((x) => Math.abs(ROOF_STOP_U[x.key] - u) <= 20);
    if (st) { u = ROOF_STOP_U[st.key]; roofInput.value = String(u); }
    if (u === view.roofU) return;
    view.roofU = u; save(); rebuild();
  });
  // the truncated triangles: the pair, the toggles, the roof height (snaps to the stops within 20, as Euclid's roofs)
  ttPairSelect.addEventListener('change', () => {
    const v = ttPairSelect.value === 'all' ? 'all' : Number(ttPairSelect.value);
    if (v !== 'all' && !(Number.isInteger(v) && v >= 0 && v < 10)) return;
    view.ttPair = v; save(); rebuild(); fitTriangles();
  });
  ttCubeSelect.addEventListener('change', () => {
    const v = ttCubeSelect.value === 'all' ? 'all' : Number(ttCubeSelect.value);
    if (v !== 'all' && !(Number.isInteger(v) && v >= 0 && v < 5)) return;
    view.ttCubeSet = v; save(); rebuild();
    if (view.ttAlign) fitTriangles();
  });
  ttOptions.addEventListener('click', (ev) => {
    const b = ev.target.closest('button[data-tt]');
    if (!b) return;
    if (b.dataset.tt === 'info') { infoOpen = !infoOpen; rebuild(); return; }
    const k = TT_TOGGLES[b.dataset.tt];
    if (!k) return;
    ttToggle(view, k, ttOnOrder);
    save(); rebuild();
    if (['ttAlong', 'ttCircles', 'ttStack', 'ttAlign'].includes(k) || view.ttAlign) fitTriangles();
  });
  ttInput.addEventListener('input', () => {
    let u = Number(ttInput.value);
    const st = ROOF_STOPS.find((x) => Math.abs(ROOF_STOP_U[x.key] - u) <= 20);
    if (st) { u = ROOF_STOP_U[st.key]; ttInput.value = String(u); }
    if (u === view.ttU) return;
    const wasFlat = roofHOfU(view.ttU) === TT_H;
    view.ttU = u; save(); rebuild();
    if (wasFlat !== (roofHOfU(u) === TT_H)) fitTriangles(); // leaving or reaching 1/φ: the frame for the slider, or back
  });
  ttStops.addEventListener('click', (ev) => {
    const b = ev.target.closest('button[data-stop]');
    if (!b || !TT_STOP_KEYS.includes(b.dataset.stop)) return;
    const u = ROOF_STOP_U[b.dataset.stop];
    if (u === view.ttU) return;
    const wasFlat = roofHOfU(view.ttU) === TT_H;
    view.ttU = u; save(); rebuild();
    if (wasFlat !== (roofHOfU(u) === TT_H)) fitTriangles();
  });
  // the t slider snaps to a named depth within 20 of it
  partialInput.addEventListener('input', () => {
    let u = Number(partialInput.value);
    const st = PARTIAL_STOPS.find((x) => Math.abs(PARTIAL_STOP_U[x.key] - u) <= 20);
    if (st) { u = PARTIAL_STOP_U[st.key]; partialInput.value = String(u); }
    if (u === view.partialU) return;
    view.partialU = u; save(); rebuild();
  });
  modeSelect.addEventListener('change', () => {
    if (!ALL_MODES.includes(modeSelect.value)) return;
    const was = view.mode, wasOwn = ownScene();
    view.mode = modeSelect.value;
    if (view.mode !== was && (ownScene() || wasOwn)) setTimeout(fitOwn, 0);
    if (view.mode === 'checker' && view.vertices === 'off') view.vertices = 'cube';
    save();
    if (ALTERNATING.includes(view.mode)) showHudPrompt(t('roofFold.prompt.alt', lang()), 4000);
    rebuild();
  });
  patternSelect.addEventListener('change', () => {
    if (!PATTERNS.includes(patternSelect.value)) return;
    view.pattern = patternSelect.value;
    save();
    rebuild();
  });
  optionsRow.addEventListener('click', (ev) => {
    const b = ev.target.closest('button[data-opt]');
    if (!b) return;
    if (b.dataset.opt === 'parity') { view.parity = !view.parity; save(); }
    else if (b.dataset.opt === 'xray') { view.xray = !view.xray; save(); }
    else if (b.dataset.opt === 'turnOdd') { view.turnOdd = !view.turnOdd; save(); }
    else if (b.dataset.opt === 'vertices') { view.vertices = VERTICES[(VERTICES.indexOf(view.vertices) + 1) % VERTICES.length]; save(); }
    else if (b.dataset.opt === 'info') infoOpen = !infoOpen;
    rebuild();
  });
  // the paper's panels sit side by side on a wide screen and one under another on a tall one: re-laid when the window changes
  let resizeTimer = null;
  window.addEventListener('resize', () => {
    clearTimeout(resizeTimer);
    resizeTimer = setTimeout(() => { if (active && ['fig4', 'fig8', 'fig9', 'dice'].includes(paperFig())) { rebuild(); fitPaper(); } }, 250);
  });
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) rebuild(); } });

  return {
    group,
    meshes: () => pickTargets,
    handleTap,
    setActive(on) {
      if (on === active) return;
      active = on;
      group.visible = on;
      if (!on) { panel.classList.remove('visible'); info.classList.remove('visible'); }
      rebuild();
      if (on) fitOwn();
    },
    /** Euclid's roofs at a stop (cube, dodeca, rhombic), or as left (a link). */
    openRoofs(stop) {
      view.mode = 'roofs';
      if (ROOF_STOP_U[stop] !== undefined) view.roofU = ROOF_STOP_U[stop];
      save();
      if (active) { rebuild(); fitRoofs(); }
    },
    /** The paper's view of one figure (fig1 … fig10, dice), Fig. 10 at a named depth (solid, deltoidal, excavated, triakis, vacuus). */
    openPaper(fig, stop) {
      view.mode = PAPER_FIGS.includes(fig) ? `paper-${fig}` : 'paper-fig1';
      if (PARTIAL_STOP_U[stop] !== undefined) view.partialU = PARTIAL_STOP_U[stop];
      save();
      if (active) { rebuild(); fitPaper(); }
    },
    /** For the browser tests (?probe): Euclid's roofs or the paper's view as drawn (null in the build views). */
    probe: () => ({ mode: view.mode, pq: pqOn() ? pqDrawn : null, roofs: roofsOn() ? roofsDrawn : null, paper: paperFig() ? paperDrawn : null, triangles: ttOn() ? ttDrawn : null }),
    setSkeleton(on) { skeleton = on; if (active) rebuild(); },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) rebuild(); } },
    setLatticeView(on) { latticeView = on; if (active) rebuild(); },
    shearChanged() { if (active) rebuild(); },
    get isEmpty() { return solids.size === 0; },
    clear() { solids.clear(); commit(); },
    snapshot: toJSON,
    restore(json) { setFromJSON(json); save(); rebuild(); onChange(); },
    toJSON,
  };
}
