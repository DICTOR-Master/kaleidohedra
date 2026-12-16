"""DICTO 16 Dec 2026 ("looks like an interesting fill could go in connected voids / cages"): the cages of the Star Pyrochlore.
In a pyrochlore the space left by the corner-sharing tetrahedra splits into truncated-tetrahedron cages around the empty sites of the
diamond net, each cage the convex hull of the 12 shared corners nearest to its centre. Here (breathing 5 : 1): find the cage around
each kind of empty site, its corners, faces and edge lengths, its volume; check that full tetrahedra (stars with grooves filled) +
small tetrahedra + cages fill each repeat exactly (volumes) without overlap; then the grooves (6 small tetrahedra per star) join the
cages as connected voids. Exact (Fractions); overlaps by LP. With Claude (Anthropic)."""
import itertools, numpy as np
from fractions import Fraction as Fr
from collections import Counter
from scipy.optimize import linprog
exec(open('render_breathing.py').read().split('A, stars, smalls = patch(1)')[0])
# all shared corners in a big patch: stars at fcc points 6(bi - bj) combos up to 2 steps
gen = [tuple(6 * (bi[k] - bj[k]) for k in range(3)) for bi, bj in itertools.permutations(B4, 2)]
A = {(0, 0, 0)}
for _ in range(3): A |= {tuple(a[k] + g[k] for k in range(3)) for a in A for g in gen}
corners = {tuple(Fr(a[k] - 5 * b[k]) for k in range(3)) for a in A for b in B4}
def cage(cen):
    cen = tuple(Fr(x) for x in cen)
    ds = sorted(corners, key=lambda p: sum((p[k] - cen[k]) ** 2 for k in range(3)))
    d12 = [sum((p[k] - cen[k]) ** 2 for k in range(3)) for p in ds[:14]]
    return ds[:12], d12
out = []
cands = {'empty site A + 6b': tuple(6 * x for x in B4[0]), 'empty site A - 12b (= B - 6b)': tuple(-12 * x for x in B4[0])}
for name, cen in cands.items():
    P, d = cage(cen)
    F = facets(P); fs = Counter(len(Q) for Q in F.values())
    E = sorted({dot(sub(a, b), sub(a, b)) for Q in F.values() for a, b in zip(Q, Q[1:] + Q[:1])})
    out.append((name, cen, P, vol(P)))
    print(f'{name} {cen}: distances^2 of the nearest corners {sorted(set(d[:12]))} (next {d[12]}); faces {dict(fs)}; edge lengths^2 {E}; volume {vol(P)}')
# repeat: one star site per fcc cell of the A lattice (conventional cube 24^3 holds 4) -> volume per star 24^3 / 4
per = Fr(24 ** 3, 4)
vt_big, vt_small = Fr(1000, 3), Fr(8, 3)
print(f'per star: repeat volume {per}; big tetrahedron (grooves filled) {vt_big} + small {vt_small} + cages {out[0][3]} + {out[1][3]} = {vt_big + vt_small + out[0][3] + out[1][3]}')
ok = vt_big + vt_small + out[0][3] + out[1][3] == per
print('FINAL ok (fill by tetrahedra + two cages per star exact by volume)' if ok else 'FINAL: the two cages do not account for the volume (see numbers)')
# overlap check on a patch: big tetrahedra (hull of a star) at A, small at B, cages at A + 6b and A - 12b, for A near 0
big0 = sorted({tuple(Fr(-5 * x) for x in b) for b in B4})
Apatch = [a for a in A if sum(abs(x) for x in a) <= 24 and max(abs(x) for x in a) <= 12]
pieces = []
for a in Apatch:
    pieces.append(('big', [tuple(p[k] + a[k] for k in range(3)) for p in big0]))
    for b in B4:
        c = tuple(a[k] - 6 * b[k] for k in range(3)); pieces.append(('small', [tuple(Fr(c[k] + bb[k]) for k in range(3)) for bb in B4]))
    for nm, cen in (('cage1', tuple(6 * x for x in B4[0])), ('cage2', tuple(-12 * x for x in B4[0]))):
        for s in B4:
            cc = tuple(a[k] + (6 if nm == 'cage1' else -12) * s[k] for k in range(3)); P_, d_ = cage(cc)
            assert len(set(d_[:12])) == 1 and d_[12] > d_[11], ('cage corners not found', nm, cc, [float(x) for x in d_[:14]])
            pieces.append((nm, P_))
uniq = {}
for nm, P in pieces: uniq[frozenset(P)] = (nm, P)
pieces = list(uniq.values())
Hs = [[(np.array(n, float), float(d)) for (n, d) in facets(P)] for nm, P in pieces]; over = 0
for i, j in itertools.combinations(range(len(Hs)), 2):
    A_ = np.array([list(n) + [np.linalg.norm(n)] for n, d in Hs[i] + Hs[j]]); b_ = np.array([d for n, d in Hs[i] + Hs[j]])
    r = linprog([0, 0, 0, -1], A_ub=A_, b_ub=b_, bounds=[(None, None)] * 3 + [(0, None)])
    if r.success and r.x[3] > 1e-9: over += 1
print(f'patch: {len(pieces)} pieces ({Counter(nm for nm, P in pieces)}), overlapping pairs: {over}')
print('FINAL ok (no overlaps; with the exact volume balance the pieces tile space)' if over == 0 and ok else 'FINAL FAIL (overlaps)')
