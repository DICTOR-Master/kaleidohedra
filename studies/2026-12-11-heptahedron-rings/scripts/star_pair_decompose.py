"""DICTO 16 Dec 2026 ("is it known or possibly ours?"): split the exact TT-star tiling (tiling 1 of star_pair_exact.py) into truncated
tetrahedra and small tetrahedra. Each limb = hull(hexagon, three points a third of the way to the apex, apex) = a truncated tetrahedron
of the core's size plus the apex corner tetrahedron (checked exactly: the limb minus its apex tetrahedron is congruent to the core TT and
the volumes add). Then: every truncated tetrahedron of a patch, its hexagon contacts (shared hexagon), and for each contact whether the
neighbour is the point reflection through the hexagon's centre (staggered, c-type, as in the quarter cubic honeycomb) or the mirror image
in the hexagon's plane (eclipsed, h-type). A diamond-type stacking has 4 hexagon contacts per TT, the eclipsed ones all along one axis.
With Claude (Anthropic)."""
import itertools, collections
exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0])
TET = [tuple(Fr(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
neg = lambda P: [tuple(-x for x in p) for p in P]
tr = lambda P, t: [tuple(p[k] + t[k] for k in range(3)) for p in P]
def split_limb(i):
    P = limb(i, 2); apex = max(P, key=lambda p: sum((p[k] - sum(q[k] for q in P) / len(P)) ** 2 for k in range(3)))
    near = sorted([p for p in P if p != apex], key=lambda p: sum((p[k] - apex[k]) ** 2 for k in range(3)))[:3]
    ttp = [p for p in P if p != apex]
    # the TT part: the 9 non-apex corners plus the three 'near' points mirrored? A truncated tetrahedron has 12 corners: the hexagon (6),
    # the 3 near points, and 3 points two thirds of the way to the apex.
    far = [tuple(apex[k] + (q[k] - apex[k]) / 2 for k in range(3)) for q in near]     # points a third of the edge from the apex
    tt = sorted(set(ttp) | set(far)); cap = [apex] + far
    return tt, cap
def is_TT(Q):
    return len(Q) == 12 and len(facets(Q)) == 8 and vol(Q) == vol(TT)
ok = True; LIMBS = []
for i in range(4):
    tt, cap = split_limb(i); v_ok = vol(tt) + vol(cap) == vol(limb(i, 2)); ok &= is_TT(tt) and v_ok and vol(cap) == vol(TET)
    LIMBS.append((tt, cap))
print('limb = TT + apex tetrahedron (exact, all four limbs):', ok, flush=True)
L, t1, t2, t3 = (8, 4, 0, 20, 12, 4), (2, 6, 2), (6, 6, 2), (4, 0, 0)
a, b, c, d, e, f = L; basis = [(a, 0, 0), (b, d, 0), (c, e, f)]
STAR_TT = [TT] + [l[0] for l in LIMBS]
BTT = [(s, P) for s, P in [(1, Q) for Q in STAR_TT]] + [(-1, tr(neg(Q), t1)) for Q in STAR_TT]
nTT_per = len(BTT); nTET_per = 4 + 4 + 2
print(f'per period: truncated tetrahedra {nTT_per}, small tetrahedra {nTET_per} (4 + 4 limb caps + 2 loose); volume check',
      nTT_per * vol(TT) + nTET_per * vol(TET) == a * d * f, flush=True)
allTT = []
for m in itertools.product(range(-2, 3), repeat=3):
    v = tuple(sum(m[i] * basis[i][k] for i in range(3)) for k in range(3))
    for s, P in BTT: allTT.append(tuple(sorted(tr(P, v))))
allTT = list(set(allTT))
def hexes(Q): return {frozenset(F) for (n, dd), F in facets(list(Q)).items() if len(F) == 6}
H = {Q: hexes(Q) for Q in allTT}
owner = collections.defaultdict(list)
for Q in allTT:
    for h in H[Q]: owner[h].append(Q)
def centre(Q): return tuple(sum(p[k] for p in Q) / len(Q) for k in range(3))
core0 = tuple(sorted(TT)); cnt = collections.Counter(); axes = collections.Counter(); per = []
mids = [Q for Q in allTT if max(abs(x) for x in centre(Q)) <= 12]
for Q in mids:
    kinds = []
    for h in H[Q]:
        nb = [R for R in owner[h] if R != Q]
        if not nb: kinds.append('open'); continue
        R = nb[0]; hc = tuple(sum(p[k] for p in h) / 6 for k in range(3))
        pref = sorted(tuple(2 * hc[k] - p[k] for k in range(3)) for p in Q)
        n = [x for (nn, dd), F in facets(list(Q)).items() if frozenset(F) == h][0] if False else None
        kind = 'c' if pref == sorted(R) else 'h'
        kinds.append(kind)
        if kind == 'h':
            cq, cr = centre(Q), centre(R); dv = tuple(cr[k] - cq[k] for k in range(3)); g = max(abs(x) for x in dv); axes[tuple(x / g for x in dv)] += 1
    per.append(''.join(sorted(kinds))); cnt.update(kinds)
print('hexagon contacts of the TTs near the middle:', dict(cnt), '; per TT:', dict(collections.Counter(per)))
print('directions of eclipsed contacts (normalised):', dict(axes))
print('FINAL ok (read by hand)' if ok else 'FINAL FAIL (limb split)')
