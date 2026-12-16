"""DICTO 16 Dec 2026: "yes, run the heptahedra cube test". In #127's one-piece tilings (heptahedron H, cores on the diamond stacking,
bond |d|^2 = 3), the cubes found among the atoms (edge a = 4/sqrt3 bonds = 4 here, corners = cores of one kind, in the cubic stretches
of a stacking): which pieces fill each cube? For every cube with all 8 corners cores, deep inside the box: the pieces meeting its
interior, the fraction of each piece inside (volume of piece within cube / volume of piece), the number of whole pieces, and the
pattern of fractions; also the same for the cores (truncated tetrahedra) and the small corner tetrahedra. Words: 3C (ccc), 6H (hcc),
8H (hccc), 9R... as WORDS. Uses every_word.py / contacts.py unchanged (exact pieces); volumes by float halfspace clipping (survey).
With Claude (Anthropic)."""
import os, sys, itertools, numpy as np
from collections import Counter
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
RAD = float(os.environ.get('RAD', '7'))
sys.argv = [sys.argv[0], '3', str(RAD), '4']
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
fl = lambda v: np.array([float(x) for x in v])
def clipvol(Vpiece, cube_H):
    Hp = ConvexHull(Vpiece).equations; H = np.r_[Hp, cube_H]
    A, b = H[:, :3], -H[:, 3]
    r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-7: return 0.0
    return ConvexHull(HalfspaceIntersection(H, r.x[:3]).intersections).volume
WORDS = os.environ.get('WORDS', 'ccc,hcc,hccc').split(',')
for unit in WORDS:
    p = len(unit); L = 6 * p + 5; w = (unit * L)[:L - 1]
    P = apply_word(build(L, RAD), w)
    cores = np.array([fl(q['c']) for q in P]); key = {tuple(np.round(c, 6)): i for i, c in enumerate(cores)}
    inner = [i for i, q in enumerate(P) if 12 < q['s0'] < 4 * L - 12 and q['r0'] < RAD - 5]
    vol = ConvexHull(np.array([fl(v) for v in P[0]['V']])).volume
    seen = set(); pats = Counter(); ncube = 0
    for i in inner:
        O = cores[i]; D = cores - O; d2 = (D ** 2).sum(1); W = D[abs(d2 - 16) < 1e-6]
        for x, y, z in itertools.combinations(W, 3):
            if abs(x @ y) > 1e-6 or abs(x @ z) > 1e-6 or abs(y @ z) > 1e-6: continue
            C = [O + c for c in (0 * x, x, y, z, x + y, x + z, y + z, x + y + z)]
            if not all(tuple(np.round(c, 6)) in key for c in C): continue
            ck = tuple(sorted(tuple(np.round(c, 6)) for c in C))
            if ck in seen: continue
            seen.add(ck); ncube += 1
            cen = np.mean(C, 0); hull = ConvexHull(np.array(C)); cube_H = hull.equations
            near = [j for j in range(len(P)) if np.linalg.norm(cores[j] - cen) < 7]
            fr = []
            for j in near:
                v = clipvol(np.array([fl(t) for t in P[j]['V']]), cube_H)
                if v > 1e-7: fr.append(round(v / vol, 4))
            tot = sum(fr) * vol
            pat = (len(fr), sum(1 for f in fr if f > 0.9999), tuple(sorted(Counter(fr).items())), round(tot / hull.volume, 6))
            pats[pat] += 1
            if ncube >= int(os.environ.get('MAXC', '40')): break
        if ncube >= int(os.environ.get('MAXC', '40')): break
    print(f'{unit}: piece volume {vol:.4f}, cube volume 64; {ncube} cubes examined', flush=True)
    for (n, whole, fr, cover), m in pats.items():
        print(f'   {m} cubes: {n} pieces meet the cube, {whole} whole inside; fractions inside (fraction: how many) {list(fr)}; covered {cover}', flush=True)
print('survey report (no claim)')
