// The Heptahedron Slider (DICTO 2026-12-03: "an app with a slider that changes the Platonic solids according to changing the
// heptahedron"; working name): one slider changes the DICTO Heptahedra piece (paper #126) continuously; at 3, 4 and 5 pieces round
// an edge its pieces close round a centre into the tetrahedron, octahedron and icosahedron. Between the stops the body view shows
// floor(q) pieces round the edge O–X1 and the gap they leave (see-through); the block view shows the piece and its point reflection
// filling 2 × 2 × 2 parallelepipeds at every value. Reached from Polyhedraverse's DICTO Heptahedra family (dimension-wizard.js) and by
// ?open=heptaslider[:<t|o|i|regular>[:<piece|body|tiling>]]. Geometry: hepta-slider-geometry.js. Colours: T red, O yellow, I blue
// (the element colours, each only at its own solid's stop); in between and the regular piece neutral.
import { createLayeredWorld, ROLE } from './world-chains.js';
import { t } from './i18n.js';
import { HEPTA_COLOURS } from '../krp-core/src/polyhedra/hepta.js';
import { HEPTA_SLIDER_STOPS, STOP_U, qOfU, stopOf, thetaOf, pieceAt, bodyAt, tilingAt } from './hepta-slider-geometry.js';

// the piece's own colour, and its point reflection's (the block's other half) a darker shade of it
Object.assign(ROLE, {
  heptaT: HEPTA_COLOURS.T, heptaO: HEPTA_COLOURS.O, heptaI: HEPTA_COLOURS.I, heptaN: 0xc9ccd3,
  heptaTB: 0x8a2a1b, heptaOB: 0x9c8737, heptaIB: 0x274b8a, heptaNB: 0x868b96, heptaGap: 0xf08fc0,   // the gap a see-through pink: it stands out against every piece colour
});
const roleOf = (q) => { const s = stopOf(q); return s && s.key !== 'regular' ? `hepta${s.key}` : 'heptaN'; };
const fmt = (x, L, d = 2) => x.toLocaleString(L, { minimumFractionDigits: d, maximumFractionDigits: d });
function caption(q, L) {
  const s = stopOf(q), head = t('heptaSlider.readout', L, { q: fmt(q, L), theta: fmt((thetaOf(q) * 180) / Math.PI, L) });
  if (s && s.key !== 'regular') return `${head} · ${t(`heptaSlider.stop.${s.key}`, L)}`;
  const b = bodyAt(q), g = fmt(b.gapDeg, L, 1);
  // the regular piece: its name already says how many round an edge and that it never closes; θ and the gap follow
  if (s) return `${t('heptaSlider.stop.regular', L)} · θ = ${fmt((thetaOf(q) * 180) / Math.PI, L)}° · ${t('heptaSlider.gapOnly', L, { gap: g })}`;
  return `${head} · ${t('heptaSlider.gap', L, { n: b.pieces.length, gap: g })}`;
}
const item = (role, P, extra = {}) => [role, P.vertices, P.faces, null, extra];
// DICTO 2026-12-03 ("image far too small"): the world frames a sphere round the origin, but the piece, the ring round an edge and the
// block sit off to one side of it; centre each view on its own bounding box so it fills the screen.
function centred(items) {
  const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
  for (const it of items) for (const v of it[1]) for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], v[k]); hi[k] = Math.max(hi[k], v[k]); }
  const c = lo.map((x, k) => (x + hi[k]) / 2);
  return items.map(([r, V, F, a, e]) => [r, V.map((v) => [v[0] - c[0], v[1] - c[1], v[2] - c[2]]), F, a, e]);
}
const STOPS = HEPTA_SLIDER_STOPS.map((s) => ({ u: STOP_U[s.key], v: s.q, key: s.key }));
export const HEPTA_SLIDER_VIEWS = {
  hepta: {
    maxSize: 1, viewDir: [1, 0.55, 1.4],
    param: { start: STOP_U.T, stops: STOPS, value: qOfU, caption, pauseAt: STOPS.map((s) => s.u) },
    views: {
      body: (size, o) => {
        const q = o.param, b = bodyAt(q), r = roleOf(q);
        if (b.closed) return b.pieces.map((p) => item(r, p));
        // round the edge: the edge O–X1 stands upright and the gap faces the viewer (the start view looks from +z)
        const Y = b.axis, Z = b.gapMid, X = [Y[1] * Z[2] - Y[2] * Z[1], Y[2] * Z[0] - Y[0] * Z[2], Y[0] * Z[1] - Y[1] * Z[0]];
        const turn = (P) => ({ ...P, vertices: P.vertices.map((v) => [X, Y, Z].map((e) => e[0] * v[0] + e[1] * v[1] + e[2] * v[2])) });
        return centred([...b.pieces.map((p) => item(r, turn(p))), item('heptaGap', turn(b.gap), { edges: b.gap.edges })]);
      },
      piece: (size, o) => centred([item(roleOf(o.param), pieceAt(o.param))]),
      tiling: (size, o) => centred(tilingAt(o.param).map((p) => item(`${roleOf(o.param)}${p.half === 'partner' ? 'B' : ''}`, p))),
    },
  },
};
export function createHeptaSliderWorld({ scene, fitView }) {
  return createLayeredWorld({ scene, fitView, name: 'heptaSlider', data: HEPTA_SLIDER_VIEWS, kinds: ['hepta'], prefix: 'heptaSlider',
    // Crystal: the block's other halves turn see-through, so each piece shows inside its parallelepiped
    glassRoles: { hepta: new Set(['heptaTB', 'heptaOB', 'heptaIB', 'heptaNB']) },
    defaultParts: { hepta: 'body' }, hideRows: ['size', 'shells'], foldNote: true, startApart: 0 });
}
