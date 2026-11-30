# Bigger hulls from DICTO Heptahedra (30 Nov 2026, DICTO "head on up the ranks of the bigger hulls"; with Claude (Anthropic)).
# A zonohedron Z(v_1..v_n) is tiled by the parallelepipeds P(v_i, v_j, v_k), one per triple, each translated by the sum of the
# v_l lying below the plane of the lifted triple (a generic lift v_l -> (v_l, h_l); standard fine zonotopal tiling). Each
# parallelepiped = two heptahedra (Lean M2a). Checks: no two heptahedra overlap (LP); total volume = volume of the zonohedron.
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
exec(open('axis_corner.py').read())   # 1 Dec fix (Fable review): cut every tile at its three-fold corner
P = (1 + 5 ** 0.5) / 2
def zono_tiles(vs, h):
    vs = [np.array(v, float) for v in vs]; n = len(vs); L = [np.append(v, hh) for v, hh in zip(vs, h)]; out = []
    for i, j, k in itertools.combinations(range(n), 3):
        d = np.linalg.det(np.array([vs[i], vs[j], vs[k]]))
        off = sum((vs[l] for l in range(n) if l not in (i, j, k) and np.sign(np.linalg.det(np.array([L[i], L[j], L[k], L[l]]))) == np.sign(d)), np.zeros(3))
        out.append((off, [vs[i], vs[j], vs[k]]))
    return out
def halves(o, E):
    o, E = axis_corner(o, E); A = np.array(E).T
    H = [o + A @ np.array(p, float) for p in itertools.product((0, 1), repeat=3) if sum(p) <= 1]
    H += [o + A @ ((np.array(p) + np.array(q)) / 2) for p in itertools.product((0, 1), repeat=3) for q in itertools.product((0, 1), repeat=3)
          if sum(p) == 1 and sum(q) == 2 and sum(abs(a - b) for a, b in zip(p, q)) == 1]
    H = np.array(H); top = o + A @ np.ones(3)
    return [H, top - (H - o)]
def ov(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); nn = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], nn], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
def angle_kind(E):
    a = [np.degrees(np.arccos(E[i] @ E[j] / np.linalg.norm(E[i]) / np.linalg.norm(E[j]))) for i, j in ((0, 1), (0, 2), (1, 2))]
    # a rhombohedron's three edge angles, folded to the acute representative
    a = sorted(min(x, 180 - x) for x in a)
    return 'prolate' if abs(a[0] - 63.435) < 0.01 and len(set(np.round(a, 2))) == 1 and np.linalg.det(np.array(E)) != 0 and all(abs(x - 63.435) < .01 for x in a) else 'other'
cases = {
  'Kepler rhombic dodecahedron (T-hulls)': [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)],
  'Bilinski golden rhombic dodecahedron': [(0, 1, P), (0, -1, P), (1, P, 0), (-1, P, 0)],
  'rhombic triacontahedron': [(0, 1, P), (0, -1, P), (1, P, 0), (-1, P, 0), (P, 0, 1), (P, 0, -1)],
  'rhombic icosahedron': [(0, 1, P), (0, -1, P), (1, P, 0), (-1, P, 0), (P, 0, 1)],
}
ok = True; store = {}
rng = np.random.default_rng(3)
for name, vs in cases.items():
    tiles = zono_tiles(vs, rng.normal(size=len(vs)))
    pieces = [(H, E) for o, E in tiles for H in halves(o, E)]
    Z = np.array([sum((np.array(v, float) * s for v, s in zip(vs, sg)), np.zeros(3)) for sg in itertools.product((0, 1), repeat=len(vs))])
    vz = ConvexHull(Z).volume; vp = sum(ConvexHull(H).volume for H, _ in pieces)
    worst = max(ov(a, b) for (a, _), (b, _) in itertools.combinations(pieces, 2))
    good = abs(vz - vp) < 1e-9 and worst < 1e-7; ok &= good
    kinds = {}
    for o, E in tiles:
        c = [abs(E[i] @ E[j]) / np.linalg.norm(E[i]) / np.linalg.norm(E[j]) for i, j in ((0, 1), (0, 2), (1, 2))]
        key = 'golden' if all(abs(x - 1 / 5 ** .5) < 1e-9 for x in c) else ('cubic-109' if all(abs(x - 1 / 3) < 1e-9 for x in c) else 'other')
        if key == 'golden':
            sgn = np.sign((E[0] @ E[1]) * (E[0] @ E[2]) * (E[1] @ E[2]))
            key = 'prolate' if abs(np.linalg.det(np.array(E))) > 0.6 * np.linalg.norm(E[0]) ** 3 else 'oblate'
        kinds[key] = kinds.get(key, 0) + 1
    shp = {kept_key(*axis_corner(o, E)) for o, E in tiles}
    print(f"{name}: {len(tiles)} parallelepipeds {kinds}, {len(shp)} heptahedron shapes -> {len(pieces)} heptahedra; volume {vp:.6f} = zonohedron {vz:.6f}; overlap {worst:.1e}")
    store[name] = (pieces, tiles)
np.save('/tmp/zono_names.npy', np.array(list(store)))
for k, (name, (pieces, tiles)) in enumerate(store.items()):
    np.save(f'/tmp/zono_{k}.npy', np.array([H for H, _ in pieces]))
    np.save(f'/tmp/zono_{k}_vol.npy', np.array([abs(np.linalg.det(np.array(E))) for H, E in pieces]))
print("FINAL ok (each zonohedron = its heptahedra, no overlaps)" if ok else "FINAL FAIL")
