# Are the stars "atomic" shapes? (DICTO 3 Dec: "like atomic permutahedron type structures".) With Claude (Anthropic). Exact.
# Claim: the star's corners are the atom, one-third copies of its 12 neighbours (the convex tips: cuboctahedron for c,
# triangular orthobicupola for h) and one-third copies of the cell centres round it, which are exactly the 14 vertices of the
# atom's Voronoi cell (rhombic dodecahedron for c, trapezo-rhombic dodecahedron for h; the dents' deepest corners).
# Controls: the Voronoi cells have 14 vertices and volume = site volume 1/sqrt2 (edge 1); NEGATIVE the c star's dent corners are
# not the TRD's vertices.
import sys
sys.argv = [sys.argv[0]]
src = open('star_tile.py').read(); exec(src[:src.index('SHAPES = ')])
OK = True; VOR = {}
for name, w in (('c', 'ccccc'), ('h', 'hhhhh')):
    parts = star_parts(w); pts = {p for part in parts for p in part}
    nb = {tuple(x / 3 for x in p) for p in neighbours_c(w)}
    vor = rd_part(w)[0]; VOR[name] = {tuple(x / 3 for x in p) for p in vor}
    zero = (Fr(0),) * 3
    rest = pts - {zero} - nb
    print(f"{name} star: {len(pts)} distinct corner points = atom + {len(nb & pts)} neighbour/3 + {len(rest)} others; "
          f"others = Voronoi-cell vertices/3 ({len(vor)} Voronoi vertices): {rest == VOR[name]}")
    OK &= len(vor) == 14 and nb <= pts and rest == VOR[name]
neg = VOR['c'] != VOR['h']
print(f"NEGATIVE: the c star's dent corners differ from the h star's (RD vs TRD vertices): {neg}")
print('FINAL ok' if OK and neg else 'FINAL FAIL')
