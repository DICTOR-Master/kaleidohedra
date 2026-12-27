"""Part VI (23 Dec 2026): Figure 2, the parents of the rebuilt decahedra, drawn from the same exact solids as p6_final.py
(the ten-of-diamonds, the pencil cube 12-I, 12-II, 12-V, the double bee-cell 12-VI, 12-VI-0, the truncated octahedron and
the cluster 74-74 of four 7-XXVII), each with its faces, edges and face-vertex formula computed exactly. "FINAL ok" only if
every parent has the formula stated in the paper. Usage: fig_parents6.py OUT.png. With Claude (Anthropic)."""
import sys, os
OUTPNG = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
src = open(os.path.join(HERE, 'p6_final.py')).read()
exec(src[:src.index('# symbol: (parent name')])
V74, G74 = cluster74()
PAR = [('ten-of-diamonds (10-II)', TOD, '28-404'), ('pencil cube 12-I', PEN, None), ('12-II (one member)', C12, None),
       ('12-V (one member)', TRAP, None), ('double bee-cell 12-VI', BEE, None), ('12-VI-0', RBEE, '66-92'),
       ('truncated octahedron', TO, '8060-(24)'), ('74-74 (four 7-XXVII)', hullH(V74), '74-74')]
rows = []; ok = True
for nm, H, want in PAR:
    V, F = piece(H); sg = signature(V, F)
    rows.append((nm, V, f'{sg[0]} faces, {sg[1]} edges, {sg[2]}', nm.startswith('74-74')))
    if want and sg[2] != want: ok = False
    print(nm, sg)
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts'))
import figs_part2_common as FC
import numpy as np
cells = []; M74 = FC.Mof(G74)
for nm, V, lab, inframe in rows:
    Vf = np.array([[float(x) for x in p] for p in V])
    if inframe: Vf = Vf @ M74.T
    im = FC.panel([(Vf, np.array([176, 176, 170]) / 255)], FC.best_view(Vf), size=700, pad=1.08)
    cells.append((im, nm, lab))
FC.sheet(cells, 4, "The parents of Goldberg's decahedra, rebuilt exactly", cell=340, lab=62, out=OUTPNG,
         note='One member of each parent family, as in Section 4.')
print('FINAL ok' if ok else 'FINAL FAIL (a parent formula differs)')
