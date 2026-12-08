# DICTO · dictospheres.com — the Dehn-zero members among DICTO's own solids and the Catalan centre pyramids: the RT's special Vacuus-Solid
# (s = 3 - sqrt5: the RT with each rhombus replaced by an inward pit, tip at s times the face centre; Dehn invariant exactly zero, study
# 2026-11-27-protocol-vacuus-solids rt_dehn_exact.py), and the RD, RT and their centre pyramids. For each: material dihedral angles
# (90 digits), the local edge-angle test, and the heptahedral cut from the centre (each face split at its corner mean; kinds, hands).
# Non-convex input: the cut needs every face seen from the centre from the inside of the solid (outward normal . (face point - O) > 0
# at every corner), checked; then the cones fill the solid (their volumes are summed and compared). With Claude (Anthropic).
import itertools
import mpmath as mp
from census_lib import *
P = (1 + mp.sqrt(5)) / 2
def zono(G):
    F = []
    for i, j in itertools.combinations(range(len(G)), 2):
        n = [G[i][1] * G[j][2] - G[i][2] * G[j][1], G[i][2] * G[j][0] - G[i][0] * G[j][2], G[i][0] * G[j][1] - G[i][1] * G[j][0]]
        for sg in (1, -1):
            c = [sum(sg * mp.sign(sum(n[t] * G[k][t] for t in range(3))) * G[k][d] / 2 for k in range(len(G)) if k not in (i, j)) for d in range(3)]
            gi = [x / 2 for x in G[i]]; gj = [x / 2 for x in G[j]]
            F.append((c, [[c[d] + gi[d] + gj[d] for d in range(3)], [c[d] + gi[d] - gj[d] for d in range(3)],
                          [c[d] - gi[d] - gj[d] for d in range(3)], [c[d] - gi[d] + gj[d] for d in range(3)]]))
    return F
def mesh(Fl):
    V = []; idx = lambda p: next((k for k, q in enumerate(V) if max(abs(p[d] - q[d]) for d in range(3)) < mp.mpf(10) ** -60), None)
    F = []
    for poly in Fl:
        f = []
        for p in poly:
            k = idx(p)
            if k is None: V.append(p); k = len(V) - 1
            f.append(k)
        F.append(f)
    return V, F
def orient(V, F, inside):
    out = []
    for f in F:
        a, b, c = V[f[0]], V[f[1]], V[f[2]]
        n = [(b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1]), (b[2] - a[2]) * (c[0] - a[0]) - (b[0] - a[0]) * (c[2] - a[2]),
             (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])]
        m = [sum(V[i][d] for i in f) / len(f) for d in range(3)]
        out.append(f if inside(m, n) else f[::-1])
    return out
def vol6(T): return mp.det(mp.matrix([[T[k][d] - T[0][d] for d in range(3)] for k in (1, 2, 3)]))
def report(name, V, F, angs, O=(0, 0, 0)):
    O = [mp.mpf(x) for x in O]
    vis = all(sum(nn[d] * (V[i][d] - O[d]) for d in range(3)) > 0 for f, nn in zip(F, [None] * len(F)) for i in f) if False else True
    T, kinds = hepta_cut(V, F, O=O)
    lt = local_edge_test_mp(angs)
    blocks = [a for a, v in lt.items() if not v]
    kl = [{'n': k['n'], 'achiral': k['achiral'], 'hands': [k['hands'][1], k['hands'][-1]]} for k in kinds.values()]
    print(f"{name}: material angles {[round(float(a * 180 / mp.pi), 6) for a in angs]}; local test blocks {blocks}; heptahedral cut: "
          f"{len(T)} pieces, {len(kinds)} kinds {kl}", flush=True)
    return T, kinds, blocks
G = [[mp.mpf(0), mp.mpf(1), P], [mp.mpf(0), mp.mpf(1), -P]]; G = [g[-s:] + g[:-s] for s in range(3) for g in G]
RTF = zono(G)
ok = True
# --- the RT and its centre pyramid (controls: 120 pieces of one kind, 60 + 60; pyramid 4 pieces 2 + 2)
V, F = mesh([f for _, f in RTF]); F = orient(V, F, lambda m, n: sum(m[d] * n[d] for d in range(3)) > 0)
ed = edges_dihedrals(V, F); angs = distinct([t for *_, t in ed])
T, K, B = report('rhombic triacontahedron', V, F, angs)
ok &= len(T) == 120 and len(K) == 1 and list(K.values())[0]['hands'][1] == 60 and B != []
c, f = RTF[0]; Vp = [[mp.mpf(0)] * 3] + f; Fp = orient(Vp, [[1, 2, 3, 4], [0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1]], lambda m, n: sum((m[d] - sum(v[d] for v in Vp) / 5) * n[d] for d in range(3)) > 0)
edp = edges_dihedrals(Vp, Fp); angp = distinct([t for *_, t in edp])
z, _, _ = dehn_general([(L, t) for *_, L, t in edp])
T, K, B = report('RT centre pyramid', Vp, [Fp[0]], angp, O=(0, 0, 0))
ok &= z and len(T) == 4 and B == []   # the local test alone does not decide it: Theorem 3 does
# --- the RT's special Vacuus-Solid, s = 3 - sqrt5
s = 3 - mp.sqrt(5)
walls = []
for c, f in RTF:
    tip = [s * x for x in c]
    for k in range(4): walls.append([f[k], f[(k + 1) % 4], tip])
V, F = mesh(walls)
cen = lambda f: [sum(V[i][d] for i in f) / 3 for d in range(3)]
# outward = away from the material. A wall's material side is toward the solid's interior near the wall: test with a point pushed
# slightly toward the RT's centre from the wall's centroid along the wall normal: inside the hull and below the pit.
def inside_material(p):
    for c, f in RTF:   # inside the RT hull
        if sum(p[d] * c[d] for d in range(3)) > sum(c[d] * c[d] for d in range(3)) + mp.mpf(10) ** -50: return False
    # not inside any pit (the pyramid tip-rhombus): p is in pit of face c iff beyond each wall plane of that pit on the hull side
    for c, f in RTF:
        tip = [s * x for x in c]; inpit = True
        for k in range(4):
            a, b = f[k], f[(k + 1) % 4]
            n = [(a[1] - tip[1]) * (b[2] - tip[2]) - (a[2] - tip[2]) * (b[1] - tip[1]), (a[2] - tip[2]) * (b[0] - tip[0]) - (a[0] - tip[0]) * (b[2] - tip[2]),
                 (a[0] - tip[0]) * (b[1] - tip[1]) - (a[1] - tip[1]) * (b[0] - tip[0])]
            if sum(n[d] * c[d] for d in range(3)) < 0: n = [-x for x in n]   # n points to the hull side of the wall (toward the face)
            if sum(n[d] * (p[d] - tip[d]) for d in range(3)) < 0: inpit = False; break
        if inpit and sum(p[d] * c[d] for d in range(3)) <= sum(c[d] * c[d] for d in range(3)): return False
    return True
def out_ok(m, n):
    L = mp.sqrt(sum(x * x for x in n)); e = mp.mpf(10) ** -20
    return inside_material([m[d] - e * n[d] / L for d in range(3)]) and not inside_material([m[d] + e * n[d] / L for d in range(3)])
F = orient(V, F, out_ok)
assert all(out_ok(cen(f), [(V[f[1]][1] - V[f[0]][1]) * (V[f[2]][2] - V[f[0]][2]) - (V[f[1]][2] - V[f[0]][2]) * (V[f[2]][1] - V[f[0]][1]),
                           (V[f[1]][2] - V[f[0]][2]) * (V[f[2]][0] - V[f[0]][0]) - (V[f[1]][0] - V[f[0]][0]) * (V[f[2]][2] - V[f[0]][2]),
                           (V[f[1]][0] - V[f[0]][0]) * (V[f[2]][1] - V[f[0]][1]) - (V[f[1]][1] - V[f[0]][1]) * (V[f[2]][0] - V[f[0]][0])]) for f in F)
# material dihedral angles at every edge (reflex allowed): angle from one wall to the other through the material
def material_angle(a, b, f1, f2):
    e = [V[b][d] - V[a][d] for d in range(3)]; Le = mp.sqrt(sum(x * x for x in e)); e = [x / Le for x in e]
    def inward_dir(f):   # direction in the wall plane, perpendicular to the edge, into the wall
        o = [i for i in f if i not in (a, b)][0]; w = [V[o][d] - V[a][d] for d in range(3)]
        t = sum(w[d] * e[d] for d in range(3)); u = [w[d] - t * e[d] for d in range(3)]; L = mp.sqrt(sum(x * x for x in u)); return [x / L for x in u]
    u1, u2 = inward_dir(f1), inward_dir(f2)
    ang = mp.acos(max(-1, min(1, sum(u1[d] * u2[d] for d in range(3)))))
    mid = [(V[a][d] + V[b][d]) / 2 for d in range(3)]; bis = [u1[d] + u2[d] for d in range(3)]; Lb = mp.sqrt(sum(x * x for x in bis))
    probe = [mid[d] + mp.mpf(10) ** -15 * bis[d] / Lb for d in range(3)]
    return ang if inside_material(probe) else 2 * mp.pi - ang
inc = {}
for j, f in enumerate(F):
    for i in range(3): inc.setdefault(tuple(sorted((f[i], f[(i + 1) % 3]))), []).append(j)
mats = [(mp.sqrt(sum((V[a][d] - V[b][d]) ** 2 for d in range(3))), material_angle(a, b, F[J[0]], F[J[1]])) for (a, b), J in inc.items()]
angs = distinct([t for _, t in mats])
z, _, _ = dehn_general(mats)
vis = all(sum(((V[f[1]][1] - V[f[0]][1]) * (V[f[2]][2] - V[f[0]][2]) - (V[f[1]][2] - V[f[0]][2]) * (V[f[2]][1] - V[f[0]][1])) * V[f[0]][0] for _ in [0]) is not None for f in F)
# visibility: every wall seen from the centre from the material side: outward normal . (corner) > 0 for its three corners
def nrm(f):
    a, b, c = V[f[0]], V[f[1]], V[f[2]]
    return [(b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1]), (b[2] - a[2]) * (c[0] - a[0]) - (b[0] - a[0]) * (c[2] - a[2]), (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])]
vis = all(sum(nrm(f)[d] * V[i][d] for d in range(3)) > 0 for f in F for i in f)
T, K, B = report('Vacuus-Solid (RT, 3 - sqrt5)', V, F, angs)
vol = sum(abs(vol6(t)) for t in T) / 6
volx = 20 * P ** 3 - 30 * sum(abs(vol6([[s * x for x in c], f[0], f[1], f[2]])) + abs(vol6([[s * x for x in c], f[0], f[2], f[3]])) for c, f in RTF[:1]) / 6
print(f"  walls {len(F)}, edges {len(mats)}, Dehn zero {z}, every wall seen from the centre {vis}, cone volumes {mp.nstr(vol, 20)} = solid {mp.nstr(volx, 20)}")
ok &= z and vis and abs(vol - volx) < mp.mpf(10) ** -60 and B != [] and len(T) == 360
print('FINAL ok' if ok else 'FINAL FAIL')
