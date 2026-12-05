# RD shells (DICTO 5 Dec 2026: "can the cube version be made to be built on as RDs built as shells? the last version had a strange
# leftover cube aspect like a pineapple crown"). With Claude (Anthropic). Double precision.
# Two cores, each 48 DICTO heptahedra (#126 cut of a tetrahedron, centre corner kept):
#   CUBE  DICTO's 48-piece RD from the cube's heptahedra (app recipe hepta.C_rhombic_dodecahedron; data/cube_rd_tets.json)
#   OWN   the RD's own heptahedron: the 48 tetrahedra (centre, rhombus centre, 4-valent corner, 3-valent corner)
# Shell rule (studies/2026-11-30-heptahedron-spacefiller, TWO SHELLS): every piece makes copies moved by (2/3)(X - centre corner) for
# its three cut corners X; duplicates removed. Per shell: piece count, overlaps (LP depth, pairs near each other), and the outline:
# the convex hull's face directions grouped as RD directions (+-1,+-1,0), cube directions (+-1,0,0), and others, with their areas.
# Usage: python3 scripts/rd_shells.py NSHELLS
import sys, json, itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
N = int(sys.argv[1]) if len(sys.argv) > 1 else 3
def cut(T): T = np.asarray(T, float); return np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def depth(A, B):
    if np.linalg.norm(A.mean(0) - B.mean(0)) > 1.2 * (np.ptp(A, 0).max() + np.ptp(B, 0).max()): return 0.0
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
def oh():
    G = []
    for p in itertools.permutations(range(3)):
        for s in itertools.product((1, -1), repeat=3):
            M = np.zeros((3, 3))
            for i in range(3): M[i, p[i]] = s[i]
            G.append(M)
    return G
cores = {}
cores['CUBE'] = [np.array(T, float) for T in json.load(open('data/cube_rd_tets.json'))['cubeRD']]
T0 = np.array([[0, 0, 0], [1, 1, 0], [2, 0, 0], [1, 1, 1]], float)
own = []
for M in oh():
    T = T0 @ M.T
    if not any(np.allclose(T, U) for U in own): own.append(T)
cores['OWN'] = own
def key(T): return tuple(np.round(np.asarray(T).ravel(), 6))
def outline(pieces):
    P = np.vstack([cut(T) for T in pieces]); h = ConvexHull(P); groups = {'RD': 0.0, 'cube': 0.0, 'other': 0.0}; dirs = set()
    for eq, s in zip(h.equations, h.simplices):
        n = eq[:3]; a = 0.5 * np.linalg.norm(np.cross(P[s[1]] - P[s[0]], P[s[2]] - P[s[0]]))
        m = np.sort(np.abs(n))[::-1]
        g = 'RD' if np.allclose(m, [2 ** -.5, 2 ** -.5, 0], atol=1e-6) else 'cube' if np.allclose(m, [1, 0, 0], atol=1e-6) else 'other'
        groups[g] += a; dirs.add(tuple(np.round(n, 5)))
    tot = sum(groups.values()); return {g: round(v / tot, 4) for g, v in groups.items()}, len(dirs)
res = {}
for name, core in cores.items():
    vols = [ConvexHull(cut(T)).volume for T in core]
    seen = {key(T): T for T in core}; layer = list(core); allp = list(core); rows = []
    # core check: pieces do not overlap; hull
    ovc = max((depth(cut(a), cut(b)) for a, b in itertools.combinations(core, 2)), default=0)
    o, nd = outline(core); rows.append({'shell': 0, 'pieces': len(core), 'max_overlap': ovc, 'hull_area_share': o, 'hull_directions': nd})
    print(f'{name} core: {len(core)} pieces, piece volume {np.mean(vols):.6f} (spread {np.ptp(vols):.1e}), max overlap {ovc:.2e}, hull {o}, {nd} directions')
    for s in range(1, N + 1):
        new = []
        for T in layer:
            for x in (1, 2, 3):
                U = T + (2 / 3) * (T[x] - T[0])
                k = key(U)
                if k not in seen: seen[k] = U; new.append(U)
        ov = max((depth(cut(a), cut(b)) for a in new for b in allp + new if a is not b), default=0)
        allp += new; layer = new; o, nd = outline(allp)
        rows.append({'shell': s, 'pieces': len(new), 'total': len(allp), 'max_overlap': ov, 'hull_area_share': o, 'hull_directions': nd})
        print(f'{name} shell {s}: {len(new)} new, {len(allp)} total, max overlap {ov:.2e}, hull area share {o}, {nd} directions')
    res[name] = rows
json.dump(res, open('data/rd_shells.json', 'w'), indent=1, default=float)
ok = all(r['max_overlap'] < 1e-7 for rows in res.values() for r in rows)
print('FINAL ok' if ok else 'FINAL: overlaps found (see max_overlap)')
