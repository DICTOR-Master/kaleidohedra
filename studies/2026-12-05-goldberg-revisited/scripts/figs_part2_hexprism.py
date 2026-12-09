# Part II figure: the hexagonal-prism route (Goldberg 1977 §3 and §4; Lean: lattice covering). 6-I: the quadrilateral prism and its
# point reflection in the centre of a lateral face make a prism over a centrally symmetric hexagon. 6-XVIII: the two halves
# (exchanged by the half-turn about the axis of the prism) make Goldberg's pentagonal prism; it and its point reflection in the
# centre of its base face make a prism over a centrally symmetric hexagon. Exact checks: the union is that hexagonal prism
# (copies inside its hull, disjoint interiors, volumes add up), its two ends are parallel hexagons, and the section is centrally
# symmetric (the hull is mapped to itself by a point reflection). With Claude (Anthropic).
# Usage: figs_part2_hexprism.py OUT.png
import sys
from figs_part2_common import *
OUT = sys.argv[1]
def pref(c): return Aff([[-1, 0, 0], [0, -1, 0], [0, 0, -1]], scl(2, c))
cells = []; ok = True
# 6-I
rep = (4, 5, 3, 1, 2, 1, 1, 3)
_, _, L = H6.numeric(H6.c_6I, rep); P = piece('6-I', rep)
A, B, E, Fq = [Fv(L[k]) for k in 'ABEF']
c = scl(Fr(1, 4), add(add(A, B), add(E, Fq)))
rows = [('6-I', 'base (0,0), (4,0), (5,3), (1,2); lateral (1,1,3)', [P, mapP(pref(c), P)],
         'and its point reflection in the centre\nof the lateral face over AB', (0.2, -0.6, 0.8))]
# 6-XVIII
w, b, cc, Lh, dx = 1, 1, 1, 3, 0
P = piece('6-XVIII', (w, b, cc, Lh, dx))
Hp = Aff([[-1, 0, 0], [0, 1, 0], [0, 0, -1]], (dx, 0, Lh))
two = [P, mapP(Hp, P)]
c2 = (Fr(dx, 2), Fr(0), Fr(Lh, 2))
rows.append(('6-XVIII', 'w, b, c, L, dx = 1, 1, 1, 3, 0', two + [mapP(pref(c2), q) for q in two],
             'two halves: the pentagonal prism;\nwith its point reflection in its base face', (0.45, -0.35, 0.82)))
for key, ptxt, ps, how, vw in rows:
    hx = hullP([p for q in ps for p in q.pts])
    fsz = sorted(len(f['verts']) for f in hx.faces)
    hexes = [f for f in hx.faces if len(f['verts']) == 6]
    cen = scl(Fr(1, len(hx.pts)), tuple(sum(p[i] for p in hx.pts) for i in range(3)))
    good = fsz == [4] * 6 + [6, 6] and cross(hexes[0]['n'], hexes[1]['n']) == (0, 0, 0) and fills(hx, ps)
    good &= set(mapP(pref(cen), hx).pts) == set(hx.pts)
    print(key, len(ps), 'copies; hexagonal prism faces', fsz, 'volume', hx.vol, 'ok' if good else 'FAIL'); ok &= good
    Vs = [npts(q) for q in ps]; Vh = npts(hx); R = view(vw)
    ex = explode(Vs, 1.0 if key == '6-I' else 0.6); c0 = Vh.mean(0); lim = np.abs(((np.vstack(ex) - c0) @ R.T)[:, :2]).max() * 1.06
    cols = [PAL[i] for i in range(len(Vs))]
    cells += [(render([(Vs[0], PAL[0])], R, lim * 0.85, c0), key, ptxt),
              (render(list(zip(ex, cols)), R, lim, c0), '%d copies, pulled apart' % len(ps), how),
              (render(list(zip(Vs, cols)), R, lim, c0), 'assembled: a hexagonal prism', 'centrally symmetric hexagon; volume %s (exact)' % fr(hx.vol))]
sheet(cells, 3, 'The hexagonal-prism route: copies of the piece make a prism over a centrally symmetric hexagon', cell=400, out=OUT, titlesz=21)
print('FINAL ok' if ok else 'FINAL FAIL')
