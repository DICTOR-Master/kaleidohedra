# DICTO FCC's heptahedron kinds, EXACT in Q(sqrt5) (DICTO 8 Dec 2026: "a few proofs we can make more solid"; replaces the float counts
# 16 and 24 of sheared_hepta.py). With Claude (Anthropic).
# A #126 heptahedron is fixed by its cone tetrahedron (O, S, V_k, V_k+1) (O kept, S the face's split point); two are congruent, mirror
# images together, exactly when the Gram matrices of their three edge vectors from O agree up to a simultaneous permutation.
# DICTO FCC = zonotope on four icosahedral two-fold axes at 60,60,60,72,72,72 degrees (place.py's choice). Faces (i, j): parallelograms
# spanned by g_i, g_j at centre c = (1/2) sum_{k != i,j} sign(n.g_k) g_k, n = g_i x g_j. Counts: split at the face centre; split at the
# foot of the perpendicular (as sheared_hepta.py did); and the image of fcc's cut RD under the golden shear (fcc neighbours -> face
# translations). Controls: the fcc RD itself (1 kind) and the bound of Theorem 2 without half-turns (24).
import itertools, sympy as sp
r5 = sp.sqrt(5); PHI = (1 + r5) / 2
def can(x): return sp.nsimplify(sp.radsimp(sp.expand(x)), [r5]) if False else sp.simplify(sp.radsimp(sp.expand(x)))
def lines():
    out = []
    for k in range(3):
        e = [0, 0, 0]; e[k] = sp.Integer(1); out.append(sp.Matrix(e))
        for s1 in (1, -1):
            for s2 in (1, -1):
                q = [0, 0, 0]; q[k] = sp.Rational(1, 2); q[(k + 1) % 3] = s1 * PHI / 2; q[(k + 2) % 3] = s2 / (2 * PHI); out.append(sp.Matrix(q))
    return out
L = lines(); fl = lambda v: [float(x) for x in v]
import numpy as np
Lf = [np.array(fl(v)) for v in L]
ang = lambda a, b: round(np.degrees(np.arccos(min(1, abs(a @ b)))))
G = next([L[a], L[b], L[c], L[d]] for a, b, c, d in itertools.combinations(range(15), 4)
         if all(abs(np.linalg.det(np.array([Lf[i], Lf[j], Lf[k]]))) > 1e-9 for i, j, k in itertools.combinations((a, b, c, d), 3))
         and sorted(ang(Lf[i], Lf[j]) for i, j in itertools.combinations((a, b, c, d), 2)) == [60, 60, 60, 72, 72, 72])
def faces(Gs):
    F = []
    for i, j in itertools.combinations(range(len(Gs)), 2):
        n = Gs[i].cross(Gs[j])
        for sg in (1, -1):
            c = sp.zeros(3, 1)
            for k in range(len(Gs)):
                if k in (i, j): continue
                d = can(n.dot(Gs[k])); assert d != 0
                c += (sg * sp.sign(float(d))) * Gs[k] / 2
            gi, gj = Gs[i] / 2, Gs[j] / 2
            F.append((sg * n, c, [c + gi + gj, c + gi - gj, c - gi - gj, c - gi + gj]))
    return F
def gram_kind(S, A, B):
    vs = [S, A, B]; M = [[can(vs[p].dot(vs[q])) for q in range(3)] for p in range(3)]
    return min(tuple(M[o[p]][o[q]] for p in range(3) for q in range(p, 3)) for o in itertools.permutations(range(3)))
def kinds(F, split):
    K = set(); n = 0
    for nrm, c, V in F:
        S = c if split == 'centre' else (nrm.dot(c) / nrm.dot(nrm)) * nrm
        S = S.applyfunc(can)
        for k in range(4): K.add(gram_kind(S, V[k], V[(k + 1) % 4])); n += 1
    return n, len(K)
Fd = faces(G)
# foot inside the face? (barycentric check in the face plane)
def inside(nrm, c, V, S):
    a, b = V[0] - V[1], V[1] - V[2]
    M = sp.Matrix.hstack(a, b, nrm); x = M.LUsolve(S - c); return all(abs(float(t)) <= 0.5 + 1e-12 for t in x[:2])
feet_in = sum(inside(nrm, c, V, ((nrm.dot(c) / nrm.dot(nrm)) * nrm)) for nrm, c, V in Fd)
nc, kc = kinds(Fd, 'centre'); nf, kf = kinds(Fd, 'foot')
print(f'DICTO FCC: {len(Fd)} faces; split at centres: {nc} heptahedra, {kc} kinds (exact); split at feet: {nf} heptahedra, {kf} kinds (exact); feet inside their faces: {feet_in}/12')
# control: fcc RD = zonotope on the four cube diagonals
C = [sp.Matrix(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]
Fc = faces(C); n0, k0 = kinds(Fc, 'centre'); print(f'control fcc RD: {n0} heptahedra, {k0} kind(s) (expected 48, 1)')
# golden shear: linear map sending the RD's 12 face translations (2c) to DICTO FCC's, exactly; images of the RD's cut
Tc = [2 * c for _, c, _ in Fc]; Td = [2 * c for _, c, _ in Fd]; Tdf = [np.array(fl(t)) for t in Td]; Tcf = [np.array(fl(t)) for t in Tc]
# every linear map sending the 12 RD face translations onto DICTO FCC's (fixed basis triple, all image triples)
i0 = next(t for t in itertools.combinations(range(12), 3) if abs(np.linalg.det(np.array([Tcf[x] for x in t]).T)) > 1e-9)
Ainv = np.linalg.inv(np.array([Tcf[x] for x in i0]).T); maps = []
for p, q, s_ in itertools.permutations(range(12), 3):
    Mf = np.array([Tdf[p], Tdf[q], Tdf[s_]]).T @ Ainv
    if all(min(np.linalg.norm(Mf @ t - u) for u in Tdf) < 1e-7 for t in Tcf): maps.append((p, q, s_, Mf))
Vd = {tuple(can(x) for x in v) for _, _, V in Fd for v in V}
res = {}
for p, q, s_, Mf in maps:
    M = (sp.Matrix.hstack(Td[p], Td[q], Td[s_]) * sp.Matrix.hstack(*[Tc[x] for x in i0]).inv()).applyfunc(can)
    assert all(any(all(can(x) == 0 for x in (M * t - u)) for u in Td) for t in Tc)
    onto = {tuple(can(x) for x in (M * v)) for _, _, V in Fc for v in V} == Vd
    K = set()
    for nrm, c, V in Fc:
        S = (M * c).applyfunc(can); W = [(M * v).applyfunc(can) for v in V]
        for kk in range(4): K.add(gram_kind(S, W[kk], W[(kk + 1) % 4]))
    dist = float(np.linalg.norm(Mf / np.cbrt(abs(np.linalg.det(Mf))) - np.eye(3)))
    res.setdefault((onto, len(K)), []).append(round(dist, 4))
for (onto, k), d in sorted(res.items()):
    print(f'shears carrying the RD {"ONTO DICTO FCC" if onto else "onto another cell with the same translations"}: {len(d)} maps, {k} kinds each (exact); distance from identity {min(d)}..{max(d)}')
ok = (n0, k0) == (48, 1) and nc == 48
print('FINAL ok' if ok else 'FINAL FAIL')
