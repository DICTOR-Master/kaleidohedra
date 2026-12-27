// Heptahedra Networks (DICTO 2026-12-15: "can we do apps for the most recent DICTO heptahedra papers that demonstrate the proofs ...
// reason before code"), in Polyhedraverse's DICTO Heptahedra family: paper #136 (DICTO DOI 10.5281/zenodo.25209516), one view per
// theorem, each letting the viewer do the proof's decisive step and see the check that settles it (hepta-networks-geometry.js):
//   Theorem 1, Seams       choose the parent (tetrahedron, octahedron, cube, icosahedron, dodecahedron; cube and dodecahedron coned
//                          from their face centres); The walls: the parent with every wall styled (seam: thick black with a white
//                          halo; the lattice continues: thin dashed white; drawn key) and the counts of Table 1; Across a wall: step
//                          through the walls; the grid points of the two sectors (tan, slate) and sector A's lattice continued into
//                          sector B (cyan glass), with Z′ = iX + jY + kZ: the points meet in one lattice or break;
//   Theorems 2 and 2b      Fuller's movement (t = 1 cuboctahedron → t = φ icosahedron → 2) and the cube's movement (s = 1 cube →
//                          s = 2 rhombic dodecahedron): a slider with snap points; the walls styled by the whole-number test at the
//                          slider's value and the count of walls that continue;
//   Theorem 3, Families    a block of 2 × 2 × 2 cells of one sector's cut cube grid (16 pieces); tap pieces to choose them; the
//                          union's volume beside its hull's, "convex" only when they are equal;
//   Theorem 5, Six dimensions  One cone, A wall, The centre, Volume (the golden rhombohedra round the icosahedron).
// Each step's note names its Lean theorems (CLAIMS.md of the Lean entry). Colours: tan and slate as in the paper's figures; the Platonic
// parents in their agreed colours (fig_seams_v2.py). Drawn to the render standard (docs/RENDER-STANDARD.md): solid faces with polygon
// offset, crisp screen-space edges, no emissive haze. Reached from the DICTO Heptahedra family (dimension-wizard.js) and by
// ?open=heptanet[:seams|twin|families|sixd]. Panel text: English here for now (title and card text in i18n.js, all languages).
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';
import { PHI, CORNERS, FACES, WALLS, frame, mapBy, cellOf, box, wallRows, faceNormal, faceAxes, H0, W0, hullFaces,
  VOL_PROLATE, VOL_OBLATE, VOL_PIECE, PARENT_KEYS, parent, jitterParent, cubeSParent, twinClassification, twinRepresentatives,
  wallTest, sectorPoints, acrossWall, isWhole, FAMILY_PIECES, pieceCorners, pieceName, familyCheck } from './hepta-networks-geometry.js';

const TAN = 0xc9b48a, SLATE = 0x7a8ca0, GUIDE = 0x22c3e6;   // tan rgb(201,180,138), slate rgb(122,140,160): the paper's figures
const EDGE = 0x0b1220, GLASS_EDGE = 0xe8eefc, GLASS = 0.24, FAINT = 0.08;
// the Platonic parents in their agreed colours (fig_seams_v2.py); the movements' parents a warm grey that shows both line styles
const PARENT_COLOUR = { tetra: 0xcd3e28, octa: 0xe8c852, cube: 0x488e48, ico: 0x3a70cd, dodeca: 0x8a5cc4 };
const MOVE_COLOUR = 0x8f8a80;
const PARENT_NAME = { tetra: 'Tetrahedron', octa: 'Octahedron', cube: 'Cube', ico: 'Icosahedron', dodeca: 'Dodecahedron' };
const PARENT_LEAN = { tetra: 'tetra_every_wall, tetra_one_lattice', octa: 'octa_every_wall, octa_one_lattice', cube: 'cube_every_wall, cube_edge_count',
  ico: 'icosahedron_every_wall', dodeca: 'dodecahedron_every_wall' };
const DOI = 'DICTO DOI 10.5281/zenodo.25209516';
const PAPER = 'Paper #136 · Theorem 5 · ' + DOI;
const paperOf = (th) => `Paper #136 · ${th} · ${DOI}`;
const fmt = (x) => x.toFixed(4);
const num = (x) => (isWhole(x) ? String(Math.round(x)).replace('-', '−') : x.toFixed(4).replace('-', '−'));
const ijk = (w) => `(${num(w.i)}, ${num(w.j)}, ${num(w.k)})`;
const LEVELS = 3;   // Across a wall: grid points up to this level
const MOVES = {
  fuller: { v: 't', lo: 1, hi: 2, snaps: [[1, 't = 1'], [PHI, 't = φ'], [2, 't = 2']], name: (t) => (t === 1 ? 'the cuboctahedron' : t === PHI ? 'the icosahedron' : '') },
  cube: { v: 's', lo: 1, hi: 2, snaps: [[1, 's = 1'], [1.5, 's = 3/2'], [2, 's = 2']], name: (s) => (s === 1 ? 'the cube' : s === 1.5 ? 'the tetrakis hexahedron' : s === 2 ? 'the rhombic dodecahedron' : '') },
};
const SNAP = 0.012;
const valText = (x) => (x === PHI ? 'φ' : x === 1.5 ? '3/2' : Number.isInteger(x) ? String(x) : x.toFixed(3));
// The paper's theorems, one view each, in the paper's order.
const THEOREMS = {
  seams: { label: 'Theorem 1 · Seams', steps: ['walls', 'across'] },
  twin: { label: 'Theorems 2, 2b · Twin pairs', steps: ['fuller', 'cubemove'] },
  families: { label: 'Theorem 3 · Families', steps: ['families'] },
  sixd: { label: 'Theorem 5 · Six dimensions', steps: ['cone', 'wall', 'centre', 'volume'] },
};
const THEOREM_KEYS = Object.keys(THEOREMS);
const FAMILY_EXAMPLES = { piece: [14], box: [6, 7, 14, 15], lone: [6, 14, 15] };
const TEXT = {
  'step.cone': 'One cone', 'step.wall': 'A wall', 'step.centre': 'The centre', 'step.volume': 'Volume',
  'step.walls': 'The walls', 'step.across': 'Across a wall', 'step.fuller': 'Fuller’s movement', 'step.cubemove': 'The cube’s movement', 'step.families': 'Families',
  apart: 'Pull apart', prev: '‹ Previous', next: 'Next ›',
  'ex.piece': 'A single piece', 'ex.box': 'A box of whole cells', 'ex.lone': 'A heptahedron without its window', 'ex.clear': 'Clear',
  'key.seam': 'seam: the lattice of points breaks', 'key.cont': 'the lattice continues',
  'caption.cone': (f) => `Face ${f + 1} of 20 · corners ${FACES[f].map((i) => `${CORNERS[i].sign > 0 ? '+' : '−'}v${CORNERS[i].axis}`).join(', ')} · from the axes ${faceAxes(f)} of six-dimensional space · heptahedron (tan) and window (glass)`,
  'caption.wall': (w) => `Wall ${w + 1} of 30 · cos = 1/√5, 1/√5, −1/√5: oblate · first cubes tan (moved a little apart), the oblate rhombohedron slate between them`,
  'caption.centre': () => 'The twenty first cubes: the rhombic hexecontahedron · 60 central rhombi shared in 30 pairs, 60 outer',
  'caption.volume': () => `Prolate (8/27)(3+√5) = ${fmt(VOL_PROLATE)} · oblate (8/27)(1+√5) = ${fmt(VOL_OBLATE)} · ratio ${fmt(VOL_PROLATE / VOL_OBLATE)} = φ · every piece has half the prolate volume; √5 is irrational, so no solid with an oblate part is made of pieces`,
  'note.cone': `The twelve corners of the icosahedron are ±v1 … ±v6, v1 = (0,1,φ), v2 = (0,−1,φ), v3 = (1,φ,0), v4 = (−1,φ,0), v5 = (φ,0,1), v6 = (φ,0,−1); the corner ±vk comes from the axis ±ek of six-dimensional space. Over a face X, Y, Z the cone's frame map u ↦ (2/3)(u1 X + u2 Y + u3 Z) takes the unit cube to the first cube, a prolate golden rhombohedron (all three cosines 1/√5), and the plane u1 + u2 + u3 = 3/2 cuts it into the heptahedron and the window. Lean: golden_rhombohedron, cell_rhombohedron. ${PAPER}.`,
  'note.wall': `Two neighbouring cones share two corners: a wall (30 in all). On a shared corner a and the two far corners c and d, the vectors (2/3)(a, c, d) at the centre span an oblate golden rhombohedron: cosines 1/√5, 1/√5, −1/√5. Lean: wall_rhombohedron. ${PAPER}.`,
  'note.centre': `The twenty first cubes meet at the centre. Each has three rhombi there, and each of these 60 central rhombi is shared with the neighbouring cone across a wall: 30 pairs, leaving 60 outer rhombi, as in the rhombic hexecontahedron. Pull apart moves each cube out along its face normal. Lean: first_cubes_meet, central_face_nbr. ${PAPER}.`,
  'note.volume': `At this scale the prolate rhombohedron (the first cube, left: heptahedron and window) has volume (8/27)(3+√5) and the oblate one (right) (8/27)(1+√5); their ratio is φ. The heptahedron and the window each have (4/27)(3+√5) = ${fmt(VOL_PIECE)}: every piece has half the prolate volume; √5 is irrational, so no solid with an oblate part is made of pieces. Lean: volume_cell, cells_volume_ne. ${PAPER}.`,
  'note.walls': (k) => `Each cone of the parent runs from the centre O to a triangle X, Y, Z of its surface (a face that is not a triangle is coned from its centre). Its grid points are (2/3)(n1 X + n2 Y + n3 Z). Across the wall OXY the neighbour is (O, X, Y, Z′); write Z′ = iX + jY + kZ. If i, j are whole numbers and k = −1 the two lattices of points are one lattice: the lattice continues. If no whole i, j, k exist the wall is a seam. Every wall here is a mirror plane, so k = −1 and (i, j) decides. Every wall of the parent is decided in Lean, not only one of each kind: ${PARENT_LEAN[k]}. ${paperOf('Theorem 1')}.`,
  'note.across': (k) => `Sector A (tan points) is the cone (O, X, Y, Z), sector B (slate points) its neighbour (O, X, Y, Z′), each to level ${LEVELS}. The cyan glass points are sector A's lattice, (2/3)(aX + bY + cZ) with whole a, b, c, continued across the wall into cone B. Where the lattice continues, every slate point sits in a cyan one; at a seam some do not, the far corner's point (2/3)Z′ first among them, because Z′ is not a whole combination of X, Y, Z (at the cube's edges every second level of sector B still falls on sector A's lattice, the icosahedron's and dodecahedron's only the wall). The wall test is computed here from the corners (tolerance 1e-9); the exact statement for every wall is in Lean: ${PARENT_LEAN[k]}. ${paperOf('Theorem 1')}.`,
  'note.fuller': () => `Fuller's movement: the corners (0, ±1, ±t) and their cyclic shifts; t = 1 the cuboctahedron (each square split on Fuller's diagonal into two triangles), t = φ the icosahedron. The twenty triangles stay faces for every t, so the network is carried piece to piece. At t = 1 all 30 walls continue and the twenty sectors share one lattice, the face-centred cubic; for every t > 1 every wall is a seam: inside a former square Z′ = (1/t)(X + Y) − Z, whole only at t = 1. The walls are styled by the whole-number test computed here at the slider's value; the statement for every t ≥ 1 is proved in Lean: jitterbug_classify, cuboct_every_wall, cuboct_one_lattice, jitterbug_every_wall. ${paperOf('Theorem 2')}.`,
  'note.cubemove': () => `The cube's movement: keep the eight corners (±1, ±1, ±1) and move the six face centres out to (±s, 0, 0), (0, ±s, 0), (0, 0, ±s): 24 triangles, 24 cones, 36 walls for every s, convex for 1 ≤ s ≤ 2 (Lean cubeS_convex). Inside a former face Z′ = (2/s)X − Z: whole at s = 1 and s = 2; across a former edge Z′ = (s/2)(X + Y) − Z: whole only at s = 2. So s = 1: 24 continue, 12 seams; 1 < s < 2: every wall a seam; s = 2, the rhombic dodecahedron: all 36 continue, one lattice, the body-centred cubic. Walls styled by the test at the slider's value; for every 1 ≤ s ≤ 2 proved in Lean: cube_rd_classify, rd_one_lattice, cube_rd_every_wall. ${paperOf('Theorem 2b')}.`,
  'note.families': () => `One sector's cut cube grid in its own frame (every sector is a linear image of it, and linear maps keep convexity): 2 × 2 × 2 cells, each cut by σ = |n| + 3/2 into a heptahedron (tan) and its window (slate). A union of pieces is convex exactly when its volume equals its convex hull's; every piece has volume 1/2 and every corner is a half, so the hull's volume is a multiple of 1/48 and the comparison is exact. The proof: if the union holds a heptahedron without its window (or a window without its heptahedron), the hexagon, triangle and pentagon planes of that piece fence the whole union inside it, so a convex union of two or more pieces is made of whole cells, and then it is a box. No plane σ = c in a sector is made of faces of whole pieces (Proposition 4, no_flat_seam). Lean: convex_iff, pair, union_eq, box, pieces_box. ${paperOf('Theorem 3')}.`,
};
const say = (k, ...a) => (typeof TEXT[k] === 'function' ? TEXT[k](...a) : TEXT[k]);
const lang = () => getSettings().language;
const sub3 = (a, b) => a.map((x, k) => x - b[k]);
const scl = (a, t) => a.map((x) => x * t);
const nrm = (a) => { const l = Math.hypot(...a); return a.map((x) => x / l); };
const crs = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];

export function createHeptaNetworksWorld({ scene, fitView = () => {}, camera = null, canvas = null }) {
  const STORAGE_KEY = storageKey('hepta-networks-world');
  const group = new THREE.Group();
  group.visible = false;
  scene.add(group);
  const DEFAULT = { theorem: 'seams', step: 'walls', wall: 0, apart: 0, parent: 'tetra', swall: 0, t: 1, s: 1, sel: [], gap: 0 };
  const view = { ...DEFAULT, sel: [] };
  const inMove = (m, x) => Number.isFinite(x) && x >= MOVES[m].lo && x <= MOVES[m].hi;
  try {
    const d = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null');
    if (THEOREM_KEYS.includes(d?.theorem)) view.theorem = d.theorem;
    view.step = THEOREMS[view.theorem].steps.includes(d?.step) ? d.step : THEOREMS[view.theorem].steps[0];
    if (Number.isInteger(d?.wall) && d.wall >= 0 && d.wall < WALLS.length) view.wall = d.wall;
    if (Number.isFinite(d?.apart)) view.apart = Math.max(0, Math.min(1, d.apart));
    if (Number.isFinite(d?.gap)) view.gap = Math.max(0, Math.min(1, d.gap));
    if (PARENT_KEYS.includes(d?.parent)) view.parent = d.parent;
    if (Number.isInteger(d?.swall) && d.swall >= 0) view.swall = d.swall;
    if (inMove('fuller', d?.t)) view.t = d.t;
    if (inMove('cube', d?.s)) view.s = d.s;
    if (Array.isArray(d?.sel)) view.sel = d.sel.filter((i) => Number.isInteger(i) && i >= 0 && i < FAMILY_PIECES.length);
  } catch { /* corrupt or blocked storage: defaults */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(view)); } catch { /* best-effort */ } };
  let active = false, skeleton = false, opacity = 1, radius = 1, centre = [0, 0, 0], viewDir = [0.35, 0.3, 1], drawn = {}, info = {}, styled = {};
  let pickMesh = null, pickOwner = [], pieceShift = [];

  const solid = (color) => new THREE.MeshStandardMaterial({ color, flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05 });
  const glassMat = (color, o) => new THREE.MeshStandardMaterial({ color, flatShading: true, side: THREE.DoubleSide, transparent: true, opacity: o, depthWrite: false, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.25, metalness: 0 });
  const GLASS_OPACITY = { glass: GLASS, faint: FAINT, guide: 0.35, wallglass: 0.16, dotglass: 0.42 };
  const mats = { tan: solid(TAN), slate: solid(SLATE), glass: glassMat(0xdfe8f2, GLASS), faint: glassMat(0xdfe8f2, FAINT), guide: glassMat(GUIDE, 0.35),
    wallglass: glassMat(GUIDE, 0.16), dotglass: glassMat(GUIDE, 0.42) };
  const isGlass = (kind) => kind in GLASS_OPACITY;
  const matOf = (kind) => (mats[kind] ??= solid(Number.parseInt(kind.slice(1), 16)));   // 'c<hex>': a parent in its colour
  const lineMats = [];
  function clear() {
    for (const c of [...group.children]) { group.remove(c); c.geometry.dispose(); }
    lineMats.splice(0).forEach((m) => m.dispose());
    pickMesh = null;
  }
  // solids follow Translucent; glass keeps its own opacity (never more than the solids')
  function look(kind) {
    const m = matOf(kind);
    if (!isGlass(kind)) {
      const see = opacity < 1;
      m.transparent = see; m.opacity = opacity; m.depthWrite = !see; m.userData.hollow = see;
    } else {
      m.opacity = Math.min(GLASS_OPACITY[kind], opacity); m.userData.hollow = true;
    }
    m.needsUpdate = true;
    return m;
  }
  const DOT = new THREE.IcosahedronGeometry(1, 1).toNonIndexed().getAttribute('position').array;
  const colourKind = (hex) => `c${hex.toString(16).padStart(6, '0')}`;

  // ---- what each step draws ----
  // pieces: { P (points), kind, flat?, edges? (false: no edge lines), pick? (piece index for taps) }; dots: { p, r, kind };
  // walls: { a, b, seam } segments on a surface, drawn in the two line styles; extra: { segs, color, width, opacity }
  function stepSeams(pieces, dots, walls, extra) {
    const net = parent(view.parent);
    info = { parent: view.parent, wallsTotal: net.walls.length, seams: net.seams, continues: net.continues, cones: net.cones.length };
    if (view.step === 'walls') {
      pieces.push({ P: net.V, kind: colourKind(PARENT_COLOUR[view.parent]), edges: false });
      for (const w of net.walls) walls.push({ a: w.X, b: w.Y, seam: w.kind === 'seam' });
      viewDir = [0.62, 0.38, 0.69];
      return;
    }
    view.swall = ((view.swall % net.walls.length) + net.walls.length) % net.walls.length;
    const w = net.walls[view.swall], across = acrossWall(w, LEVELS), L = (2 * LEVELS) / 3;
    info = { ...info, swall: view.swall, kind: w.kind, ijk: [w.i, w.j, w.k], own: across.own, on: across.on, onWall: across.onWall };
    // the parent by its edges only (no shell over the points), the chosen wall on its surface in its style
    for (const f of hullFaces(net.V)) for (let e = 0; e < f.length; e++) (extra.parentEdges ??= []).push(...net.V[f[e]], ...net.V[f[(e + 1) % f.length]]);
    walls.push({ a: w.X, b: w.Y, seam: w.kind === 'seam' });
    // the wall (cyan glass) and the two cones' edges out to the last level shown
    const O = [0, 0, 0], X = scl(w.X, L), Y = scl(w.Y, L), Z = scl(w.Z, L), Z2 = scl(w.Z2, L);
    pieces.push({ P: [O, X, Y], kind: 'wallglass', flat: true });
    extra.push({ segs: [O, X, O, Y, O, Z, O, Z2, X, Y, X, Z, Y, Z, X, Z2, Y, Z2].flat(), color: GUIDE, width: 1.5, opacity: 0.55 });
    const r = 0.075 * Math.min(Math.hypot(...w.X), Math.hypot(...w.Y), Math.hypot(...w.Z)) * (2 / 3) * 1.4;
    for (const q of sectorPoints(w.X, w.Y, w.Z, LEVELS)) dots.push({ p: q.p, r, kind: 'tan' });
    for (const q of sectorPoints(w.X, w.Y, w.Z2, LEVELS)) if (q.n[2] > 0) dots.push({ p: q.p, r, kind: 'slate' });
    for (const p of across.inB) if (Math.abs(wallTest(w.X, w.Y, w.Z2, p).k) > 1e-9) dots.push({ p, r: r * 1.9, kind: 'dotglass' });
    // seen along the wall from outside, a little to sector A's side and from above it
    const m = nrm([0, 1, 2].map((k) => w.X[k] + w.Y[k])), n = nrm(crs(w.X, w.Y)), sideA = Math.sign(n.reduce((t, x, k) => t + x * w.Z[k], 0)) || 1;
    viewDir = m.map((x, k) => x + 0.55 * sideA * n[k] + 0.35 * nrm(sub3(w.X, w.Y))[k]);
  }
  function stepTwin(pieces, walls) {
    const move = view.step === 'fuller' ? 'fuller' : 'cube', x = move === 'fuller' ? view.t : view.s;
    const net = move === 'fuller' ? jitterParent(x) : cubeSParent(x), proved = twinClassification(move, x);
    const reps = twinRepresentatives(move, x).map(([label, ...c]) => ({ label, ...wallTest(...c) }));
    info = { move, x, wallsTotal: net.walls.length, continues: net.continues, seams: net.seams, proved, reps: reps.map((r) => ({ label: r.label, kind: r.kind, ijk: [r.i, r.j, r.k] })) };
    pieces.push({ P: net.V, kind: colourKind(MOVE_COLOUR), edges: false });
    for (const w of net.walls) walls.push({ a: w.X, b: w.Y, seam: w.kind === 'seam' });
    viewDir = [0.8, 0.45, 0.4];
  }
  function stepFamilies(pieces, extra) {
    const chk = familyCheck(view.sel);
    info = { sel: [...view.sel].sort((a, b) => a - b), count: chk.count, convex: chk.convex, union: chk.unionText, hull: chk.hullText, lone: chk.lone, box: chk.box };
    const g = view.gap * 0.6;
    pieceShift = FAMILY_PIECES.map((pc) => pc.n.map((x) => (x - 0.5) * 2 * g + (pc.kind === 'H' ? -1 : 1) * g * 0.35 / Math.sqrt(3)));
    FAMILY_PIECES.forEach((pc, i) => {
      const on = view.sel.includes(i), P = pieceCorners(pc).map((p) => p.map((x, k) => x + pieceShift[i][k]));
      pieces.push({ P, kind: on ? (pc.kind === 'H' ? 'tan' : 'slate') : 'faint', pick: i });
      if (on && chk.lone === i) {
        const F = hullFaces(P), segs = [];
        for (const f of F) for (let e = 0; e < f.length; e++) segs.push(...P[f[e]], ...P[f[(e + 1) % f.length]]);
        extra.push({ segs, color: GUIDE, width: 3, opacity: 1 });
      }
    });
    // the convex hull's edges (cyan) when the union is not convex, with the pieces in place
    if (chk.count >= 2 && !chk.convex && view.gap === 0) {
      const segs = [];
      for (const f of chk.hullF) for (let e = 0; e < f.length; e++) segs.push(...chk.hullP[f[e]], ...chk.hullP[f[(e + 1) % f.length]]);
      extra.push({ segs, color: GUIDE, width: 2, opacity: 0.9, dashed: true });
    }
    viewDir = [0.62, 0.38, 0.69];
  }
  function stepSixD(pieces, extra) {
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
    info = {};
  }

  function draw() {
    clear();
    drawn = {};
    if (!active) return;
    const pieces = [], dots = [], walls = [], extra = [];
    if (view.theorem === 'seams') stepSeams(pieces, dots, walls, extra);
    else if (view.theorem === 'twin') stepTwin(pieces, walls);
    else if (view.theorem === 'families') stepFamilies(pieces, extra);
    else stepSixD(pieces, extra);

    const tris = {}, segs = { solid: [], glass: [], faint: [] }, all = [], pickTris = [];
    pickOwner = [];
    for (const pc of pieces) {
      const faces = pc.flat ? [[0, 1, 2]] : hullFaces(pc.P);
      for (const p of pc.P) all.push(p);
      for (const fc of faces) {
        for (let t = 1; t + 1 < fc.length; t++) {
          const tri = [...pc.P[fc[0]], ...pc.P[fc[t]], ...pc.P[fc[t + 1]]];
          (tris[pc.kind] ??= []).push(...tri);
          if (pc.pick !== undefined) { pickTris.push(...tri); pickOwner.push(pc.pick); }
        }
        if (pc.flat || pc.edges === false) continue;
        const bucket = pc.kind === 'faint' ? 'faint' : isGlass(pc.kind) ? 'glass' : 'solid';
        for (let e = 0; e < fc.length; e++) segs[bucket].push(...pc.P[fc[e]], ...pc.P[fc[(e + 1) % fc.length]]);
      }
      drawn[pc.kind] = (drawn[pc.kind] ?? 0) + 1;
    }
    for (const d of dots) {
      all.push(d.p);
      const out = (tris[d.kind] ??= []);
      for (let k = 0; k < DOT.length; k += 3) out.push(d.p[0] + d.r * DOT[k], d.p[1] + d.r * DOT[k + 1], d.p[2] + d.r * DOT[k + 2]);
      drawn[`dot:${d.kind}`] = (drawn[`dot:${d.kind}`] ?? 0) + 1;
    }
    const lo = [0, 1, 2].map((k) => Math.min(...all.map((p) => p[k]))), hi = [0, 1, 2].map((k) => Math.max(...all.map((p) => p[k])));
    centre = lo.map((x, k) => (x + hi[k]) / 2);
    radius = Math.max(...all.map((p) => Math.hypot(...p.map((x, k) => x - centre[k]))));
    if (!skeleton) {
      // solids first, then glass, so the solids show through it
      const order = Object.keys(tris).sort((a, b) => Number(isGlass(a)) - Number(isGlass(b)));
      for (const kind of order) {
        const g = new THREE.BufferGeometry();
        g.setAttribute('position', new THREE.Float32BufferAttribute(tris[kind], 3));
        g.computeVertexNormals();
        const mesh = new THREE.Mesh(g, look(kind));
        mesh.renderOrder = isGlass(kind) ? 1 : 0;
        group.add(mesh);
      }
    }
    if (pickTris.length) {
      // the tap target for Families: every piece, chosen or not, invisible (a tap names the piece by its triangle)
      const g = new THREE.BufferGeometry();
      g.setAttribute('position', new THREE.Float32BufferAttribute(pickTris, 3));
      pickMesh = new THREE.Mesh(g, new THREE.MeshBasicMaterial({ transparent: true, opacity: 0, depthWrite: false, colorWrite: false, side: THREE.DoubleSide }));
      pickMesh.userData.hnPick = true;
      group.add(pickMesh);
    }
    const lines = (pos, color, width, o, dashed = false) => {
      if (!pos.length) return;
      const lg = new LineSegmentsGeometry();
      lg.setPositions(pos);
      const lm = new LineMaterial({ color, linewidth: width, transparent: o < 1, opacity: o, depthWrite: o >= 1, dashed, dashSize: radius * 0.035, gapSize: radius * 0.03 });
      lineMats.push(lm);
      const line = new LineSegments2(lg, lm);
      if (dashed) line.computeLineDistances();
      line.frustumCulled = false;
      group.add(line);
    };
    lines(segs.solid, skeleton ? 0xffffff : EDGE, 2, 1);
    lines(segs.glass, GLASS_EDGE, 1.5, skeleton ? 0.9 : 0.6);
    lines(segs.faint, GLASS_EDGE, 1.5, 0.35);
    if (extra.parentEdges) lines(extra.parentEdges, GLASS_EDGE, 1.5, 0.45);
    // the two wall styles (wallstyle.py): a seam thick black over a white halo; a wall where the lattice continues thin dashed white
    // (lifted 0.4 % off the surface, away from the centre, so the faces do not speckle through them)
    const lift = (w) => [...w.a, ...w.b].map((x) => x * 1.004);
    const seamSegs = walls.filter((w) => w.seam).flatMap(lift), contSegs = walls.filter((w) => !w.seam).flatMap(lift);
    lines(seamSegs, 0xffffff, 10, 1);
    lines(seamSegs, 0x0f0f0f, 6, 1);
    lines(contSegs, 0xffffff, 2.5, 1, true);
    styled = { seam: seamSegs.length / 6, cont: contSegs.length / 6 };
    for (const x of extra) lines(x.segs, x.color, x.width, x.opacity, x.dashed);
    renderPanel();
  }
  // a margin of 1.2 keeps the solids clear of the side buttons on a phone
  const fit = (dir = null) => fitView(centre, radius * 1.2, dir, true);
  const fitStart = () => fit(viewDir);

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldheptaNetworks-panel';
  panel.className = 'qc-panel';
  const keyLine = (seam) => `<svg width="46" height="16" viewBox="0 0 46 16" aria-hidden="true"><rect width="46" height="16" rx="3" fill="#6e6e6e"/>${seam
    ? '<line x1="5" y1="8" x2="41" y2="8" stroke="#fff" stroke-width="8"/><line x1="5" y1="8" x2="41" y2="8" stroke="#0f0f0f" stroke-width="4.5"/>'
    : '<line x1="5" y1="8" x2="41" y2="8" stroke="#fff" stroke-width="2" stroke-dasharray="5 4"/>'}</svg>`;
  panel.innerHTML = `
    <div class="w4d-row w4d-options hn-theorems">${THEOREM_KEYS.map((k) => `<button type="button" data-hn-theorem="${k}"></button>`).join('')}</div>
    <div class="w4d-row w4d-options hn-steps"></div>
    <div class="w4d-row w4d-options hn-parents">${PARENT_KEYS.map((k) => `<button type="button" data-hn-parent="${k}">${PARENT_NAME[k]}</button>`).join('')}</div>
    <div class="w4d-row ch-param-caption hn-caption" aria-live="polite"></div>
    <div class="w4d-row ch-param-caption hn-check" aria-live="polite"></div>
    <div class="w4d-row st-note hn-key" style="display:flex;gap:10px;justify-content:center;align-items:center;flex-wrap:wrap">
      <span style="display:inline-flex;gap:6px;align-items:center">${keyLine(true)}<span class="hn-key-seam"></span></span>
      <span style="display:inline-flex;gap:6px;align-items:center">${keyLine(false)}<span class="hn-key-cont"></span></span></div>
    <div class="w4d-row w4d-options hn-wall-row"><button type="button" data-hn-prev></button><button type="button" data-hn-next></button></div>
    <div class="w4d-row hn-move-row"><label class="hull-pick"><span class="hn-move-label"></span> <input type="range" class="st-slider" data-hn-move min="0" max="1000" step="1"></label></div>
    <div class="w4d-row w4d-options hn-snaps"></div>
    <div class="w4d-row w4d-options hn-examples">${Object.keys(FAMILY_EXAMPLES).concat('clear').map((k) => `<button type="button" data-hn-example="${k}"></button>`).join('')}</div>
    <div class="w4d-row hn-apart-row"><label class="hull-pick"><span class="hn-apart-label"></span> <input type="range" class="st-slider" data-hn-apart min="0" max="1000" step="1"></label></div>
    <div class="w4d-row st-note hn-note fold"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'heptaNetworks');
  const stepsRow = panel.querySelector('.hn-steps'), apartInput = panel.querySelector('[data-hn-apart]'), moveInput = panel.querySelector('[data-hn-move]');
  const prevBtn = panel.querySelector('[data-hn-prev]'), nextBtn = panel.querySelector('[data-hn-next]'), snapsRow = panel.querySelector('.hn-snaps');
  panel.querySelector('.hn-note').addEventListener('click', (e) => e.currentTarget.classList.toggle('open'));
  const press = (b, on) => { b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); };
  const moveKey = () => (view.step === 'fuller' ? 'fuller' : 'cube');
  const moveVal = () => (view.step === 'fuller' ? view.t : view.s);
  function captionText() {
    const th = view.theorem;
    if (th === 'sixd') return say(`caption.${view.step}`, view.step === 'wall' ? view.wall : 0);
    if (th === 'seams') {
      const k = view.parent, cone = k === 'cube' || k === 'dodeca' ? ' (faces coned from their centres)' : '';
      if (view.step === 'walls') return `${PARENT_NAME[k]}${cone}: ${info.cones} cones, ${info.wallsTotal} walls · lattice continues across ${info.continues} · seams ${info.seams}`;
      return `${PARENT_NAME[k]} · wall ${view.swall + 1} of ${info.wallsTotal} · sector A tan, sector B slate, sector A's lattice continued into B as cyan glass`;
    }
    if (th === 'twin') {
      const m = MOVES[moveKey()], x = moveVal(), nm = m.name(x);
      return `${m.v} = ${valText(x)}${nm ? `: ${nm}` : ''} · walls continuing: ${info.continues} of ${info.wallsTotal}`;
    }
    return 'The theorem: the convex unions of pieces are exactly the single pieces and the boxes of whole cells. Tap pieces to choose them.';
  }
  function checkText() {
    const th = view.theorem;
    if (th === 'sixd') return '';
    if (th === 'seams') {
      if (view.step === 'walls') {
        const kinds = new Map();
        for (const w of parent(view.parent).walls) { const key = `(i, j) = (${num(w.i)}, ${num(w.j)}): ${w.kind === 'seam' ? 'seam' : 'continues'}`; kinds.set(key, (kinds.get(key) ?? 0) + 1); }
        return [...kinds].map(([key, n]) => `${n} walls ${key}`).join(' · ');
      }
      const c = info.kind === 'continues';
      return `Z′ = iX + jY + kZ with (i, j, k) = ${ijk({ i: info.ijk[0], j: info.ijk[1], k: info.ijk[2] })}: ${c ? 'whole, k = −1: the lattice continues' : 'not whole: a seam'} · sector B's ${info.own} points: ${info.on} on sector A's lattice${c ? '' : `, ${info.own - info.on} off it (${info.onWall} are on the wall)`}`;
    }
    if (th === 'twin') {
      const reps = info.reps.map((r) => `${r.label}: (i, j, k) = ${ijk({ i: r.ijk[0], j: r.ijk[1], k: r.ijk[2] })}`).join(' · ');
      const all = info.continues === info.wallsTotal, none = info.continues === 0;
      const verdict = all ? `every wall continues: one lattice, the ${info.proved.lattice === 'fcc' ? 'face-centred cubic' : 'body-centred cubic'}`
        : none ? 'every wall a seam' : `${info.continues} continue (inside the faces), ${info.seams} seams (the edges)`;
      return `${verdict} · ${reps}`;
    }
    if (!info.count) return 'Nothing chosen yet · heptahedra tan, windows slate, pieces not chosen as glass';
    const pcs = `${info.count} piece${info.count > 1 ? 's' : ''} · union ${info.union} · hull ${info.hull}`;
    if (info.convex) return `${pcs} · convex: ${info.count === 1 ? 'a single piece' : `whole cells, a ${info.box.join(' × ')} box`}`;
    if (info.lone !== undefined) {
      const p = FAMILY_PIECES[info.lone], q = FAMILY_PIECES[info.lone ^ 1];
      return `${pcs} · not convex: ${pieceName(p)} (outlined) is here without its ${p.kind === 'H' ? 'window' : 'heptahedron'} ${pieceName(q)}, so a convex union would lie inside that one piece`;
    }
    return `${pcs} · not convex: whole cells, but not a box`;
  }
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const th = THEOREMS[view.theorem], T = view.theorem;
    panel.querySelector('.hn-theorems').hidden = THEOREM_KEYS.length < 2;
    panel.querySelectorAll('[data-hn-theorem]').forEach((b) => { b.textContent = THEOREMS[b.dataset.hnTheorem].label; press(b, b.dataset.hnTheorem === view.theorem); });
    if (stepsRow.dataset.theorem !== view.theorem) {
      stepsRow.dataset.theorem = view.theorem;
      stepsRow.innerHTML = th.steps.map((s) => `<button type="button" data-hn-step="${s}"></button>`).join('');
    }
    stepsRow.hidden = th.steps.length < 2;
    stepsRow.querySelectorAll('[data-hn-step]').forEach((b) => { b.textContent = say(`step.${b.dataset.hnStep}`); press(b, b.dataset.hnStep === view.step); });
    panel.querySelector('.hn-parents').hidden = T !== 'seams';
    panel.querySelectorAll('[data-hn-parent]').forEach((b) => press(b, b.dataset.hnParent === view.parent));
    panel.querySelector('.hn-caption').textContent = captionText();
    const chk = checkText(), chkEl = panel.querySelector('.hn-check');
    chkEl.textContent = chk; chkEl.hidden = !chk;
    panel.querySelector('.hn-key').style.display = T === 'seams' || T === 'twin' ? 'flex' : 'none';
    panel.querySelector('.hn-key-seam').textContent = say('key.seam'); panel.querySelector('.hn-key-cont').textContent = say('key.cont');
    panel.querySelector('.hn-wall-row').hidden = !((T === 'sixd' && view.step === 'wall') || (T === 'seams' && view.step === 'across'));
    prevBtn.textContent = say('prev'); nextBtn.textContent = say('next');
    const twin = T === 'twin';
    panel.querySelector('.hn-move-row').hidden = !twin; snapsRow.hidden = !twin;
    if (twin) {
      const m = MOVES[moveKey()], x = moveVal();
      panel.querySelector('.hn-move-label').textContent = `${m.v} = ${valText(x)}`;
      moveInput.value = String(Math.round(((x - m.lo) / (m.hi - m.lo)) * 1000));
      if (snapsRow.dataset.move !== moveKey()) {
        snapsRow.dataset.move = moveKey();
        snapsRow.innerHTML = m.snaps.map(([v, l], i) => `<button type="button" data-hn-snap="${i}">${l}</button>`).join('');
      }
      snapsRow.querySelectorAll('[data-hn-snap]').forEach((b) => press(b, m.snaps[Number(b.dataset.hnSnap)][0] === x));
    }
    panel.querySelector('.hn-examples').hidden = T !== 'families';
    panel.querySelectorAll('[data-hn-example]').forEach((b) => { b.textContent = say(`ex.${b.dataset.hnExample}`); });
    const apart = (T === 'sixd' && view.step === 'centre') || T === 'families';
    panel.querySelector('.hn-apart-row').hidden = !apart;
    panel.querySelector('.hn-apart-label').textContent = say('apart');
    apartInput.value = String(Math.round((T === 'families' ? view.gap : view.apart) * 1000));
    panel.querySelector('.hn-note').textContent = say(`note.${view.step}`, view.parent);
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
  panel.querySelector('.hn-parents').addEventListener('click', (e) => {
    const k = e.target.closest('[data-hn-parent]')?.dataset.hnParent;
    if (!k || k === view.parent) return;
    view.parent = k; view.swall = 0; save(); draw(); fitStart();
  });
  const stepWall = (d) => {
    if (view.theorem === 'seams') view.swall += d;
    else view.wall = (view.wall + d + WALLS.length) % WALLS.length;
    save(); draw(); fitStart();
  };
  prevBtn.addEventListener('click', () => stepWall(-1));
  nextBtn.addEventListener('click', () => stepWall(1));
  // the movement's slider snaps to its special values, so they can be hit exactly
  const setMove = (x) => { if (view.step === 'fuller') view.t = x; else view.s = x; save(); draw(); };
  moveInput.addEventListener('input', () => {
    const m = MOVES[moveKey()], raw = m.lo + (Number(moveInput.value) / 1000) * (m.hi - m.lo);
    const snap = m.snaps.find(([v]) => Math.abs(raw - v) < SNAP);
    setMove(snap ? snap[0] : Math.round(raw * 1000) / 1000);
  });
  moveInput.addEventListener('change', () => fit());
  snapsRow.addEventListener('click', (e) => {
    const i = e.target.closest('[data-hn-snap]')?.dataset.hnSnap;
    if (i === undefined) return;
    setMove(MOVES[moveKey()].snaps[Number(i)][0]); fit();
  });
  panel.querySelector('.hn-examples').addEventListener('click', (e) => {
    const k = e.target.closest('[data-hn-example]')?.dataset.hnExample;
    if (!k) return;
    view.sel = k === 'clear' ? [] : [...FAMILY_EXAMPLES[k]]; save(); draw();
  });
  apartInput.addEventListener('input', () => {
    const v = Number(apartInput.value) / 1000;
    if (view.theorem === 'families') view.gap = v; else view.apart = v;
    save(); draw();
  });
  apartInput.addEventListener('change', () => fit());
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  function toggle(i, mode) {
    const on = view.sel.includes(i);
    if (mode === 'chisel' && !on) return false;
    view.sel = on ? view.sel.filter((j) => j !== i) : [...view.sel, i];
    save(); draw();
    return true;
  }

  return {
    group,
    meshes: () => (pickMesh ? [pickMesh] : []),
    /** Families: a tap chooses or unchooses the piece it lands on (a long press only unchooses). */
    handleTap(hit, mode) {
      if (!active || view.theorem !== 'families' || mode === 'paint' || hit?.object !== pickMesh) return false;
      const i = pickOwner[hit.faceIndex];
      return i === undefined ? false : toggle(i, mode);
    },
    /** ?open=heptanet:<theorem> and tool:heptaNetworksWorld:<theorem>: that theorem's view. */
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
    resetView() { Object.assign(view, DEFAULT, { sel: [] }); save(); if (active) { draw(); fitStart(); } },
    setSkeleton(on) { if (on !== skeleton) { skeleton = on; if (active) draw(); } },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return true; },
    clear() {},
    /** For the browser tests: where piece i of Families is on the screen (CSS px), or null. */
    pieceScreen(i) {
      if (!camera || !canvas || view.theorem !== 'families' || !FAMILY_PIECES[i]) return null;
      const P = pieceCorners(FAMILY_PIECES[i]).map((p) => p.map((x, k) => x + (pieceShift[i]?.[k] ?? 0)));
      // the piece's middle
      const c = P.reduce((s, p) => s.map((x, k) => x + p[k] / P.length), [0, 0, 0]);
      const v = new THREE.Vector3(...c).project(camera), r = canvas.getBoundingClientRect();
      return { x: r.left + ((v.x + 1) / 2) * r.width, y: r.top + ((1 - v.y) / 2) * r.height };
    },
    /** For the browser tests (?probe): what is shown. */
    probe: () => ({ ...view, sel: [...view.sel], info: JSON.parse(JSON.stringify(info)), drawn: { ...drawn }, styled: { ...styled }, radius, phi: PHI, walls: WALLS.length,
      meshes: group.children.filter((c) => c.isMesh && !c.userData.hnPick).length,
      glass: group.children.filter((c) => c.isMesh && !c.userData.hnPick && c.material.transparent).length, lineWidths: lineMats.map((m) => m.linewidth),
      dashed: lineMats.filter((m) => m.dashed).length,
      caption: panel.querySelector('.hn-caption').textContent, check: panel.querySelector('.hn-check').textContent }),
  };
}
