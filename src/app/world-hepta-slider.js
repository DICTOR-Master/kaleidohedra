// The Heptahedron Slider (DICTO 2026-12-03: "you adjust the heptahedra to one of five points, and then you expand, it creates a
// different hull"; "morph between stops, filled skins for expand"; "wide boundary of centre of builds so if you cross over you are in
// next build"). Slider 1, Piece: five wide zones D · I · C · T · O; anywhere in a zone the piece is that solid's DICTO Heptahedron
// (paper #126) and the Hull view shows its build; in the narrow band between two zones the piece morphs alone (no hull: the five
// builds have different numbers of pieces). Slider 2, Expand: the build filled to depth d = 0..3 (#126, Theorem 7), the newest skin a
// lighter shade. Views: Hull, One piece, Fills space (the piece and its point reflection in 2 × 2 × 2 parallelepipeds). Reached from
// Polyhedraverse's DICTO Heptahedra family (dimension-wizard.js), Aristotle's Pyramid's Cut link (fully cut; it links back) and by
// ?open=heptaslider[:<d|i|c|t|o>][:<hull|piece|tiling>][:<0-3>].
// Geometry: hepta-slider-geometry.js. Colours: each solid's element colour in its zone; in a band one neutral grey. Expand goes to
// depth 3, except D on a small screen (the shorter side under 600 CSS px, a phone): depth 2.
import { createLayeredWorld, ROLE } from './world-chains.js';
import { t } from './i18n.js';
import { HEPTA_COLOURS } from '../krp-core/src/polyhedra/hepta.js';
import { HEPTA_SLIDER_KEYS, STOP_U, ZONES, MAX_DEPTH, maxDepthOf, MORPH_GREY, sOfU, stopOf, neighboursOf, colourAt, buildCount, pieceAt, buildAt, tilingAt } from './hepta-slider-geometry.js';

const shade = (c, f, to) => [16, 8, 0].reduce((x, sh) => x | (Math.round(((c >> sh) & 255) * (1 - f) + to * f) << sh), 0);
const lighter = (c) => shade(c, 0.4, 255), darker = (c) => shade(c, 0.4, 0);
// each solid's colour, its newest skin lighter, its point reflection (the block's other half) darker
for (const k of HEPTA_SLIDER_KEYS) Object.assign(ROLE, { [`hepta${k}`]: HEPTA_COLOURS[k], [`hepta${k}New`]: lighter(HEPTA_COLOURS[k]), [`hepta${k}B`]: darker(HEPTA_COLOURS[k]) });
// in a morph band: the neutral grey, its point reflection darker
Object.assign(ROLE, { heptaMorph: MORPH_GREY, heptaMorphB: darker(MORPH_GREY) });
const roleOf = (s) => (stopOf(s) ? `hepta${stopOf(s)}` : 'heptaMorph');
const smallScreen = () => typeof window !== 'undefined' && Math.min(window.innerWidth, window.innerHeight) < 600;
const depthOf = (size) => Math.max(0, Math.min(MAX_DEPTH, size - 1));
const name = (k, L) => t(`heptaSlider.solid.${k}`, L);
const capital = (w, L) => w.charAt(0).toLocaleUpperCase(L) + w.slice(1);
// Captions name the solid (DICTO 2026-12-04: "names by solid"): "Dodecahedron · depth 1 · 60 pieces"; one piece: "Dodecahedron's heptahedron".
function caption(s, L, { size = 1, part = 'hull' } = {}) {
  const k = stopOf(s);
  if (!k) {
    const { a, b } = neighboursOf(s), head = t('heptaSlider.between', L, { sa: capital(name(a, L), L), sb: capital(name(b, L), L) });
    return part === 'hull' ? `${head} · ${t('heptaSlider.noHull', L)}` : head;
  }
  if (part !== 'hull') return t(`hepta.name.${k}`, L);
  const head = t('heptaSlider.stop', L, { solid: capital(name(k, L), L) });
  const d = depthOf(size);
  return `${head} · ${t('heptaSlider.depth', L, { d, n: buildCount(k, d).toLocaleString(L) })}`;
}
// DICTO 2026-12-04 ("when models show on slider there should be identification of the solid they pertain to"): the solid's name on
// the stage, in a zone in its colour ("Dodecahedron"), in a band both names in the morph grey ("Dodecahedron → Icosahedron"); the
// first letter capitalised where the language has capitals (the names are lower case for use inside a sentence).
export function stageLabel(s, L) {
  const k = stopOf(s);
  if (k) return { text: capital(name(k, L), L), colour: colourAt(s) };
  const { a, b } = neighboursOf(s);
  return { text: `${capital(name(a, L), L)} → ${capital(name(b, L), L)}`, colour: MORPH_GREY };
}
const item = (role, P) => [role, P.vertices, P.faces, null, {}];
// DICTO 2026-12-03 ("image far too small"): centre each view on its own bounding box so it fills the screen.
function centred(items) {
  const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
  for (const it of items) for (const v of it[1]) for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], v[k]); hi[k] = Math.max(hi[k], v[k]); }
  const c = lo.map((x, k) => (x + hi[k]) / 2);
  return items.map(([r, V, F, a, e]) => [r, V.map((v) => [v[0] - c[0], v[1] - c[1], v[2] - c[2]]), F, a, e]);
}
const STOPS = HEPTA_SLIDER_KEYS.map((k) => ({ u: STOP_U[k], v: HEPTA_SLIDER_KEYS.indexOf(k), key: k }));
export const HEPTA_SLIDER_VIEWS = {
  hepta: {
    maxSize: (s) => maxDepthOf(stopOf(s), smallScreen()) + 1, viewDir: [1, 0.55, 1.4],
    // zones: a move inside one zone changes nothing drawn (world-chains skips the redraw); snap 0: the slider never jumps
    param: { start: STOP_U.D, stops: STOPS, value: sOfU, caption, zones: true, snap: 0, pauseAt: HEPTA_SLIDER_KEYS.slice(1).map((k) => ZONES[k][0]) },
    // Expand applies only to the build: in the Hull view, inside a zone
    sizeShown: (s, part) => part === 'hull' && stopOf(s) !== null,
    views: {
      hull: (size, o) => {
        const s = o.param, k = stopOf(s);
        if (!k) return centred([item(roleOf(s), pieceAt(s))]);   // a morph band: no hull, the piece alone
        const d = depthOf(size);
        return centred(buildAt(k, d).map((p) => item(d > 0 && p.skin === d ? `hepta${k}New` : `hepta${k}`, p)));
      },
      piece: (size, o) => centred([item(roleOf(o.param), pieceAt(o.param))]),
      tiling: (size, o) => centred(tilingAt(o.param).map((p) => item(`${roleOf(o.param)}${p.half === 'partner' ? 'B' : ''}`, p))),
    },
  },
};
// Back to where the pieces come from (DICTO 2026-12-04): Aristotle's Pyramid (Kaleidohedra) with its face pyramids fully cut, whose
// Cut link opens this world (each shape lives in one place, the others link).
export const HEPTA_SLIDER_LINKS = { hepta: [['', 'tool:aristotleWorld:cut', 'heptaSlider.link.aristotle']] };
export function createHeptaSliderWorld({ scene, fitView, openAction = () => {} }) {
  return createLayeredWorld({ scene, fitView, name: 'heptaSlider', data: HEPTA_SLIDER_VIEWS, kinds: ['hepta'], prefix: 'heptaSlider', links: HEPTA_SLIDER_LINKS, openAction,
    // Crystal: the block's other halves turn see-through, so each piece shows inside its parallelepiped
    glassRoles: { hepta: { has: (r) => /^hepta.*B$/.test(r) } },
    defaultParts: { hepta: 'hull' }, hideRows: ['shells'], rowWords: { size: 'heptaSlider.expand' }, foldNote: true, startApart: 0, exactFit: true, stageLabel });
}
