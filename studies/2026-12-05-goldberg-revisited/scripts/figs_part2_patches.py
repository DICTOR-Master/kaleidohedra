# Part II figure: the certificate route. For 6-VI, 6-IX, 6-XVI and 6-XX (Goldberg 1977 §4, §9, §10; 1976 §2, §5), a small patch
# of the exact tiling of Proposition 6 (one period of copies repeated by the lattice): the copies nearest to a chosen centre,
# pulled apart slightly from it.
# Colours: the copies of one period, each with its own colour; copies of the same colour are translates of one another.
# Exact checks: the certificate passes (every copy congruent to the piece, interiors disjoint modulo the lattice, volumes of a
# period add up to the covolume), and the copies drawn are pairwise disjoint. With Claude (Anthropic).
# Usage: figs_part2_patches.py OUT.png
import sys
from figs_part2_common import *
from pentahedra import verify_certificate
OUT = sys.argv[1]
SPEC = [('6-VI', 'double triangular pyramid, ¼ of cube', (0, 0, 0), 8, (0.62, -0.5, 0.6)),
        ('6-IX', 'double triangular pyramid, 1/12 of cube', (0, 0, 0), 12, (0.62, -0.5, 0.6)),
        ('6-XVI', 'the clam: two Sommerville No. 4', (Fr(1, 2), Fr(1, 2), Fr(1, 2)), 12, (0.25, -0.8, 0.55)),
        ('6-XX', 'Sommerville No. 2 + No. 4', (Fr(1, 2), Fr(1, 2), Fr(1, 2)), 12, (0.8, -0.35, 0.5))]
cells = []; ok = True
for key, sub_, cen, NN, vw in SPEC:
    C = cert(key, ())
    v = verify_certificate(C['ref'], C['pieces'], C['lattice'], C['G'], C['containers'])
    L = [tuple(Fr(x) for x in u) for u in C['lattice']]
    patch = []
    for m in itertools.product(range(-2, 3), repeat=3):
        sh = tuple(sum(m[k] * L[k][i] for k in range(3)) for i in range(3))
        for j, q in enumerate(C['pieces']):
            Q = Piece([add(p, sh) for p in q.pts]); g = np.array([float(sum(p[i] for p in Q.pts) / len(Q.pts)) for i in range(3)])
            patch.append((np.linalg.norm(g - np.array([float(x) for x in cen])), Q, j))
    patch.sort(key=lambda t: t[0]); patch = [(Q, j) for _, Q, j in patch[:NN]]
    good = v['ok'] and pairwise_disjoint([Q for Q, _ in patch])
    print(key, 'certificate', v['ok'], 'period', len(C['pieces']), 'patch', len(patch), 'ok' if good else 'FAIL'); ok &= good
    Vs = [npts(Q) for Q, _ in patch]; R = view(vw)
    ex = explode(Vs, 0.5 if key in ('6-VI', '6-IX') else 0.9, np.array([float(x) for x in cen]))
    items = [(V, PAL[j % len(PAL)]) for V, (_, j) in zip(ex, patch)]
    cells.append((panel(items, R, pad=1.04), key, '%s; %d copies per period,\n%d drawn, pulled apart' % (sub_, len(C['pieces']), len(patch))))
sheet(cells, 2, 'The certificate route: small patches of exact tilings, pulled apart', cell=520, out=OUT)
print('FINAL ok' if ok else 'FINAL FAIL')
