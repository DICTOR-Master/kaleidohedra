/**
 * Heptahedra families listed by destination shape (DICTO 2026-12-10: "it is confusing listing heptahedra builds by pieces; there
 * should be single entries for destination shapes wherever possible"; "for Catalan one shape but listed as if it is whole family").
 * The family lists show one entry per shape built; that shape's pieces open from its details ("Pieces"). The pieces stay in their
 * families for the face-attach picker, search and counts, so nothing is lost for building. The families built up (DICTO 10 Dec, "build
 * the families up properly"; krp-core family-hepta.js) bring their own map, merged here.
 */
import { FAM_HEPTA_DESTINATIONS } from '../krp-core/src/polyhedra/family-hepta.js';
export const HEPTA_DESTINATIONS = {
  ARCH_HEPTA_TI_TI: ['ARCH_HEPTA_TI_P', 'ARCH_HEPTA_TI_HP', 'ARCH_HEPTA_TI_HH'],
  CAT_HEPTA_PH_PH: ['CAT_HEPTA_PH_S1', 'CAT_HEPTA_PH_S2', 'CAT_HEPTA_PH_S3', 'CAT_HEPTA_PH_L', 'CAT_HEPTA_PH_L_TWIN'],
  RHOMBIC_DODECAHEDRON: ['PENTA_DIE_HEPTA_RD_H', 'PENTA_DIE_HEPTA_RD_H_TWIN'],
  PENTA_DIE_HEPTA_DIE: ['PENTA_DIE_HEPTA_SYM', 'PENTA_DIE_HEPTA_R', 'PENTA_DIE_HEPTA_S', 'PENTA_DIE_HEPTA_A', 'PENTA_DIE_HEPTA_B', 'PENTA_DIE_HEPTA_A_TWIN', 'PENTA_DIE_HEPTA_B_TWIN'],
  FULL_HEPTA_C60_SOLID: ['FULL_HEPTA_C60_K'],
  ...FAM_HEPTA_DESTINATIONS,
};
/** The families listed this way. */
export const HEPTA_DEST_FAMILIES = new Set(['ARCHIMEDEAN_HEPTAHEDRA', 'CATALAN_HEPTAHEDRA', 'PENTA_DIE_HEPTAHEDRA', 'FULLERENE_HEPTAHEDRA']);
const PIECE_OF = new Map(Object.entries(HEPTA_DESTINATIONS).flatMap(([d, ps]) => ps.map((p) => [p, d])));
/** The shape a piece builds, or undefined. */
export const destinationOf = (id) => PIECE_OF.get(id);
/** A family's list for browsing: each piece replaced by its destination shape, in first-seen order, no repeats. */
export function destinationIds(family, ids) {
  if (!HEPTA_DEST_FAMILIES.has(family)) return ids;
  const out = [];
  for (const id of ids) { const d = PIECE_OF.get(id) ?? id; if (!out.includes(d)) out.push(d); }
  return out;
}
/** The pieces that build a shape (empty if none). */
export const piecesOf = (id) => HEPTA_DESTINATIONS[id] ?? [];
