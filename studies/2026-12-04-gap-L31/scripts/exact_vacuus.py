#!/usr/bin/env python3
"""Gap L31 (Concordance; home #87): the Johnson solids exact, including J84-J90, and the reason the
Vacuus is the same about the corner centroid and the volume centroid.

For each Johnson solid:
 1. the Gram matrix G_ij = v_i . v_j (corners about the corner centroid, edge 1) is recognised in a
    number field K = Q(theta) (theta a Gram entry; minimal polynomial and power-basis coordinates found
    by LLL from the polished values of polish.py), and then VERIFIED EXACTLY in K:
      - G has rank 3: with three basis corners a, b, c and G0 their Gram matrix (positive definite,
        checked by certified signs of its leading minors), every corner gets coordinates
        x_i = G0^-1 (G_ai, G_bi, G_ci) in K^3 and G_ij = x_i^T G0 x_j holds for ALL i, j;
      - sum x_i = 0 (corner centroid at 0); every edge has length 1; every face is planar, regular
        (equal edges, all corners equidistant from the face centre) and supporting (all other corners
        strictly on one side, certified signs); Euler V - E + F = 2;
    so the exact points are a convex polyhedron with regular faces and the registry's face structure.
 2. its full symmetry group (permutations preserving G exactly), the fixed space L of the group, the
    exact volume centroid;
 3. the Vacuus (edge plates of #110 / #87, the definitions of vacuus_exact.analyse of 24 Nov) about the
    corner centroid and about the volume centroid: kind, plates, classes (edges per plate, sheet,
    slice, mirror), and the face-parallel planes, with the same output format as the 24 Nov table;
 4. the centre-independence check: every pair of coplanar edges, the plane they span, whether it
    contains L; the special centres A (points or lines of L where the plate structure can change);
    whether either centroid lies in A; the special centres inside the solid; controls at a generic
    centre of L (structure must equal the corner centroid's) and at the special centres.
Arithmetic: flint fmpq_poly modulo the minimal polynomial (exact); signs by Arb balls at the certified
real root (rigorous). Floats are used only to propose (faces from a float hull, symmetry candidates,
recognition), never to decide."""
import json, sys, time, itertools, random, os
sys.set_int_max_str_digits(0)
import numpy as np, mpmath as mp
import flint
from flint import fmpq_poly, fmpz_poly, fmpq
sys.path.insert(0, "scripts")
from nf import NF

# ---------------------------------------------------------------- recognition (proposals only)
def lll_relation(vals, digits):
    S = mp.mpf(10) ** digits
    rows = []
    for k, v in enumerate(vals):
        r = [0] * len(vals); r[k] = 1; r.append(int(mp.nint(v * S))); rows.append(r)
    M = flint.fmpz_mat(rows).lll()
    return [int(M[0, k]) for k in range(len(vals))]

def minpoly(x, dmax, digits):
    for d in range(1, dmax + 1):
        c = lll_relation([x ** k for k in range(d + 1)], digits)
        if all(v == 0 for v in c): continue
        val = sum(ck * x ** k for k, ck in enumerate(c))
        if abs(val) < mp.mpf(10) ** (-(digits * 3) // 4) and max(abs(v) for v in c) < mp.mpf(10) ** (0.8 * digits / (d + 1)):
            for f, e in fmpz_poly(c).factor()[1]:
                fl = [int(a) for a in f.coeffs()]
                if abs(sum(a * x ** k for k, a in enumerate(fl))) < mp.mpf(10) ** (-(digits * 3) // 4):
                    return fl
    return None

def recognise(y, pw, digits):
    """y as a Q-combination of pw = [1, theta, ..., theta^(D-1)] (proposal)."""
    c = lll_relation([y] + pw, digits)
    if c[0] == 0: return None
    if max(abs(v) for v in c) > mp.mpf(10) ** (0.8 * digits / (len(pw) + 1)): return None
    approx = -sum(ck * p for ck, p in zip(c[1:], pw)) / c[0]
    if abs(approx - y) > mp.mpf(10) ** (-(digits * 3) // 4): return None
    return fmpq_poly([fmpq(-ck, c[0]) for ck in c[1:]])

def find_field(vals, digits, dmax=64):
    """theta = a Gram entry (or a sum of two) generating every entry; returns (minpoly, theta value, elements)."""
    keys = list(vals)
    cands = []
    for k in keys[:40]:
        p = minpoly(vals[k], dmax, digits)
        if p: cands.append((len(p) - 1, max(abs(c) for c in p), k, p))
    cands.sort(key=lambda t: (-t[0], t[1]))
    tries = [(vals[c[2]], c[3]) for c in cands[:3]]
    extra = 0
    while tries:
        th, p = tries.pop(0)
        D = len(p) - 1
        pw = [th ** k for k in range(D)]
        out = {}; fail = None
        for k in keys:
            r = recognise(vals[k], pw, digits)
            if r is None: fail = k; break
            out[k] = r
        if fail is None:
            return p, th, out
        if extra < 6:      # enlarge: theta + the entry that failed
            extra += 1
            th2 = th + (extra + 1) * vals[fail]
            p2 = minpoly(th2, dmax, digits)
            if p2: tries.insert(0, (th2, p2))
    raise RuntimeError("no field found")

# ---------------------------------------------------------------- exact vector algebra in K
class Geo:
    def __init__(self, K, G0):
        self.K = K; self.G0 = G0
        z = K.zero
        self.Z = (z, z, z)
    def add(self, u, v): return tuple(a + b for a, b in zip(u, v))
    def sub(self, u, v): return tuple(a - b for a, b in zip(u, v))
    def sc(self, s, u): return tuple(self.K.mul(s, a) for a in u)
    def cdot(self, c, y):  # covector . vector (no metric)
        K = self.K; return K.red(c[0] * y[0] + c[1] * y[1] + c[2] * y[2])
    def cross(self, u, v):  # covector of the plane spanned by u, v: y -> det[u, v, y]
        K = self.K
        return (K.red(u[1] * v[2] - u[2] * v[1]), K.red(u[2] * v[0] - u[0] * v[2]), K.red(u[0] * v[1] - u[1] * v[0]))
    def det(self, u, v, w): return self.cdot(self.cross(u, v), w)
    def g(self, u, v):  # metric
        K = self.K; G = self.G0
        return K.red(sum((u[i] * G[i][j] * v[j] for i in range(3) for j in range(3)), K.zero))
    def key(self, u): return tuple(str(a) for a in u)
    def canon(self, c):
        K = self.K
        for a in c:
            if not a.is_zero():
                ia = K.inv(a); return tuple(K.mul(ia, b) for b in c)
        raise ValueError("zero covector")
    def is_zero(self, u): return all(a.is_zero() for a in u)

def nullspace(K, rows, ncols=3):
    """exact nullspace of a matrix over K (rows: lists of K elements)."""
    A = [list(r) for r in rows]; piv = []; r = 0
    for c in range(ncols):
        p = next((i for i in range(r, len(A)) if not A[i][c].is_zero()), None)
        if p is None: continue
        A[r], A[p] = A[p], A[r]
        iv = K.inv(A[r][c]); A[r] = [K.mul(iv, a) for a in A[r]]
        for i in range(len(A)):
            if i != r and not A[i][c].is_zero():
                f = A[i][c]; A[i] = [K.red(a - f * b) for a, b in zip(A[i], A[r])]
        piv.append(c); r += 1
        if r == len(A): break
    free = [c for c in range(ncols) if c not in piv]
    basis = []
    for fc in free:
        v = [K.zero] * ncols; v[fc] = K.one
        for i, pc in enumerate(piv): v[pc] = K.red(-A[i][fc])
        basis.append(tuple(v))
    return basis

# ---------------------------------------------------------------- the solid
def build(entry, digits):
    mp.mp.dps = digits + 30
    Vn = [[mp.mpf(a) for a in v] for v in entry["V"]]
    n = len(Vn)
    vals = {}; idx = {}
    for i in range(n):
        for j in range(i, n):
            gij = sum(Vn[i][t] * Vn[j][t] for t in range(3))
            k = mp.nstr(gij, 40)
            vals.setdefault(k, gij); idx[(i, j)] = k
    p, th, rec = find_field(vals, digits, int(os.environ.get('DMAX', '40')))
    K = NF(p, th)
    G = [[None] * n for _ in range(n)]
    for (i, j), k in idx.items():
        G[i][j] = G[j][i] = rec[k] % K.m
    # basis corners: largest |det| numerically (choice only)
    Vf = np.array([[float(a) for a in v] for v in Vn])
    best = max(itertools.combinations(range(n), 3), key=lambda t: abs(np.linalg.det(Vf[list(t)])))
    a, b, c = best
    G0 = [[G[a][a], G[a][b], G[a][c]], [G[b][a], G[b][b], G[b][c]], [G[c][a], G[c][b], G[c][c]]]
    geo = Geo(K, G0)
    # positive definite: leading minors > 0 (certified)
    m1 = G0[0][0]; m2 = K.red(G0[0][0] * G0[1][1] - G0[0][1] * G0[1][0])
    m3 = geo.det(tuple(G0[0]), tuple(G0[1]), tuple(G0[2]))
    assert K.sign(m1) > 0 and K.sign(m2) > 0 and K.sign(m3) > 0, "G0 not positive definite"
    # inverse of G0 (adjugate / det)
    cof = lambda r, s: K.red(G0[(r+1) % 3][(s+1) % 3] * G0[(r+2) % 3][(s+2) % 3] - G0[(r+1) % 3][(s+2) % 3] * G0[(r+2) % 3][(s+1) % 3])
    idet = K.inv(m3)
    Ginv = [[K.mul(cof(s, r), idet) for s in range(3)] for r in range(3)]
    X = []
    for i in range(n):
        gi = (G[a][i], G[b][i], G[c][i])
        X.append(tuple(K.red(sum((Ginv[r][s] * gi[s] for s in range(3)), K.zero)) for r in range(3)))
    checks = {}
    checks["rank3_gram"] = all(geo.g(X[i], X[j]) == G[i][j] for i in range(n) for j in range(i, n))
    checks["centroid_zero"] = geo.is_zero(tuple(K.red(sum((x[t] for x in X), K.zero)) for t in range(3)))
    # faces and edges (combinatorics proposed by the float hull, verified exactly)
    faces = entry["faces"]
    edges = sorted({tuple(sorted((f[i], f[(i+1) % len(f)]))) for f in faces for i in range(len(f))})
    checks["euler"] = n - len(edges) + len(faces) == 2
    checks["edge_in_two_faces"] = all(sum(1 for f in faces if a_ in f and b_ in f and abs(f.index(a_) - f.index(b_)) in (1, len(f) - 1)) == 2 for a_, b_ in edges)
    checks["edges_unit"] = all(K.red(G[i][i] + G[j][j] - 2 * G[i][j]) == K.one for i, j in edges)
    fdata = []
    sup = True; plan = True; regf = True
    for f in faces:
        nf_ = geo.cross(geo.sub(X[f[1]], X[f[0]]), geo.sub(X[f[2]], X[f[0]]))
        h = geo.cdot(nf_, X[f[0]])
        s0 = K.sign(h)                                     # 0 is inside: h != 0
        if s0 < 0: nf_ = tuple(-q for q in nf_); h = -h
        if s0 == 0: sup = False
        for v in range(n):
            val = geo.cdot(nf_, X[v]) - h
            if v in f:
                if not val.is_zero(): plan = False
            elif K.sign(val) >= 0: sup = False
        k = len(f); kinv = K.inv(K.c(k))
        cf = tuple(K.mul(kinv, sum((X[i][t] for i in f), K.zero)) for t in range(3))
        rad = {str(geo.g(geo.sub(X[i], cf), geo.sub(X[i], cf))) for i in f}
        if len(rad) != 1: regf = False
        fdata.append((nf_, h))
    checks["faces_planar"] = plan; checks["faces_supporting"] = sup; checks["faces_regular"] = regf
    return dict(K=K, geo=geo, X=X, G=G, n=n, faces=faces, edges=edges, fdata=fdata, checks=checks,
                minpoly=p, theta=mp.nstr(th, 40), basis=(a, b, c), Vf=Vf)

def symmetry(S):
    K, geo, X, G, n, Vf = S["K"], S["geo"], S["X"], S["G"], S["n"], S["Vf"]
    a, b, c = S["basis"]
    norms = np.linalg.norm(Vf, axis=1)
    A = Vf[[a, b, c]]
    cands = [[j for j in range(n) if abs(norms[j] - norms[i]) < 1e-7] for i in (a, b, c)]
    ops = []
    for img in itertools.product(*cands):
        if len(set(img)) < 3: continue
        M = np.linalg.solve(A, Vf[list(img)]).T
        if np.abs(M @ M.T - np.eye(3)).max() > 1e-6: continue
        Q = Vf @ M.T
        perm = [int(np.argmin(np.linalg.norm(Vf - q, axis=1))) for q in Q]
        if len(set(perm)) != n: continue
        # exact: the permutation preserves the Gram matrix
        if all(G[perm[i]][perm[j]] == G[i][j] for i in range(n) for j in range(i, n)):
            Mx = [[X[perm[col]][row] for col in (a, b, c)] for row in range(3)]   # columns = images of the basis
            ok = all(geo.key(tuple(K.red(sum((Mx[r][s] * X[i][s] for s in range(3)), K.zero)) for r in range(3))) == geo.key(X[perm[i]]) for i in range(n))
            assert ok, "linear map does not reproduce the permutation"
            ops.append((perm, Mx))
    return ops

def fixed_space(S, ops):
    K = S["K"]; rows = []
    for perm, M in ops:
        for r in range(3):
            rows.append([K.red(M[r][s] - (K.one if r == s else K.zero)) for s in range(3)])
    return nullspace(K, rows) if rows else [(K.one, K.zero, K.zero), (K.zero, K.one, K.zero), (K.zero, K.zero, K.one)]

def mirror_covectors(S, ops):
    K, geo = S["K"], S["geo"]; out = {}
    for perm, M in ops:
        D = [[K.red(M[r][s] - (K.one if r == s else K.zero)) for s in range(3)] for r in range(3)]
        nz = [tuple(row) for row in D if not all(x.is_zero() for x in row)]
        if not nz: continue
        # reflection: M^2 = I and rank(M - I) = 1
        rank1 = all(geo.is_zero(geo.cross(nz[0], q)) for q in nz)
        M2 = [[K.red(sum((M[r][t] * M[t][s] for t in range(3)), K.zero)) for s in range(3)] for r in range(3)]
        inv = all(M2[r][s] == (K.one if r == s else K.zero) for r in range(3) for s in range(3))
        if rank1 and inv:
            cvec = geo.canon(nz[0]); out[geo.key(cvec)] = cvec
    return out

def volume_centroid(S):
    K, geo, X = S["K"], S["geo"], S["X"]
    vol = K.zero; acc = geo.Z
    for f in S["faces"]:
        for j in range(1, len(f) - 1):
            p, q, r = X[f[0]], X[f[j]], X[f[j+1]]
            d = geo.det(p, q, r)
            if K.sign(d) < 0: d = -d
            vol = vol + d
            acc = geo.add(acc, geo.sc(d, tuple(x + y + z for x, y, z in zip(p, q, r))))
    return geo.sc(K.inv(K.red(4 * vol)), acc)

# ---------------------------------------------------------------- the Vacuus about a centre O
def vacuus(S, O, mirrors):
    K, geo, X, n, edges, faces = S["K"], S["geo"], S["X"], S["n"], S["edges"], S["faces"]
    keys = {geo.key(x): i for i, x in enumerate(X)}
    O2 = geo.sc(K.c(2), O)
    neg = {i: keys.get(geo.key(geo.sub(O2, X[i]))) for i in range(n)}
    cs = all(neg[i] is not None for i in range(n))
    ekeys = set(edges)
    def is_mirror(cv):
        k = geo.key(geo.canon(cv))
        return k in mirrors and geo.cdot(mirrors[k], O).is_zero()
    def section(m):
        s = [K.sign(geo.cdot(m, geo.sub(X[i], O))) for i in range(n)]
        pts = {}
        for i in range(n):
            if s[i] == 0: pts[("v", i)] = X[i]
        for a, b in edges:
            if s[a] * s[b] < 0:
                da, db = geo.cdot(m, geo.sub(X[a], O)), geo.cdot(m, geo.sub(X[b], O))
                w = K.inv(db - da)
                pts[("e", a, b)] = tuple(K.mul(K.red(db * x - da * y), w) for x, y in zip(X[a], X[b]))
        adj = {p: [] for p in pts}
        for f in faces:
            on = [("v", i) for i in f if ("v", i) in pts]
            for j in range(len(f)):
                e = tuple(sorted((f[j], f[(j+1) % len(f)])))
                if ("e",) + e in pts: on.append(("e",) + e)
            on = list(dict.fromkeys(on))
            assert len(on) <= 2 or len(on) == len(f), "face meets the plate in more than two points"
            if len(on) == 2:
                adj[on[0]].append(on[1]); adj[on[1]].append(on[0])
        adj = {q: list(dict.fromkeys(v)) for q, v in adj.items()}
        # the section polygon: one cycle through all points
        start = next(iter(pts)); order = [start]; prev = None; cur = start
        while True:
            nxt = [q for q in adj[cur] if q != prev]
            if not nxt: break
            if nxt[0] == start: break
            prev, cur = cur, nxt[0]; order.append(cur)
        assert len(order) == len(pts) and all(len(set(v)) == 2 for v in adj.values()), "section is not one polygon"
        k = len(order)
        sides = {str(geo.g(geo.sub(pts[order[j]], pts[order[(j+1) % k]]), geo.sub(pts[order[j]], pts[order[(j+1) % k]]))) for j in range(k)}
        radii = {str(geo.g(geo.sub(p, O), geo.sub(p, O))) for p in pts.values()}
        reg = len(sides) == 1 and len(radii) == 1
        desc = ("regular " if reg else "") + f"{k}-gon"
        if not reg: desc += f" ({len(sides)} side length{'s' if len(sides) > 1 else ''})"
        return desc
    plates = {}
    for a, b in edges:
        cv = geo.canon(geo.cross(geo.sub(X[a], O), geo.sub(X[b], O)))
        plates.setdefault(geo.key(cv), {"m": cv, "edges": []})["edges"].append((a, b))
    prows = []
    for k, p in plates.items():
        es = p["edges"]; eset = set(es)
        full = all(neg[a] is not None and neg[b] is not None and (min(neg[a], neg[b]), max(neg[a], neg[b])) in eset for a, b in es)
        kind = "full" if (full and len(es) >= 2) else ("shared" if len(es) >= 2 else "single")
        prows.append({"edges": len(es), "sheet": kind, "mirror": is_mirror(p["m"]), "shape": section(p["m"]), "key": k,
                      "edge_set": sorted(es)})
    sheets = {r["sheet"] for r in prows}
    vkind = "heart" if sheets == {"full"} else ("non-heart" if sheets == {"single"} else "inherited heart")
    fpl = {}
    for f, (nf_, h) in zip(faces, S["fdata"]):
        cv = geo.canon(nf_)
        fpl.setdefault(geo.key(cv), {"m": cv, "faces": []})["faces"].append(len(f))
    frows = [{"faces": len(p["faces"]), "face_sides": sorted(p["faces"]), "mirror": is_mirror(p["m"]), "shape": section(p["m"])} for p in fpl.values()]
    def summ(rows, cnt):
        cc = {}
        for r in rows:
            sig = (r[cnt], r.get("sheet", ""), r["shape"], r["mirror"]) if cnt == "edges" else (tuple(r["face_sides"]), r["shape"], r["mirror"])
            cc[sig] = cc.get(sig, 0) + 1
        return sorted(cc.items(), key=lambda kv: (-kv[1], str(kv[0])))
    return {"V": n, "E": len(edges), "F": len(faces), "centrally_symmetric": cs, "mirrors": len(mirrors),
            "plates": len(prows), "kind": vkind,
            "plate_classes": [{"count": c, "edges_per_plate": s[0], "sheet": s[1], "slice": s[2], "mirror": s[3]} for s, c in summ(prows, "edges")],
            "plates_on_mirrors": sum(r["mirror"] for r in prows),
            "face_plates": len(frows),
            "face_plate_classes": [{"count": c, "faces": list(s[0]), "slice": s[1], "mirror": s[2]} for s, c in summ(frows, "faces")],
            "face_plates_on_mirrors": sum(r["mirror"] for r in frows),
            "_partition": sorted(tuple(r["edge_set"]) for r in prows),
            "_sheets": sorted((tuple(r["edge_set"]), r["sheet"], r["mirror"]) for r in prows)}

def structure(v):
    """the Vacuus structure without the slices: the partition of the edges into plates, sheets, mirrors."""
    return (v["kind"], v["plates"], tuple(v["_sheets"]))

# ---------------------------------------------------------------- centre independence
def interior(S, O):
    K, geo = S["K"], S["geo"]
    return all(K.sign(geo.cdot(nf_, O) - h) < 0 for nf_, h in S["fdata"])

def special_set(S, Lb):
    """special centres in L: where some pair of edges becomes coplanar with O although its plane does not
    contain L, or where the point reflection through O swaps two edges."""
    K, geo, X, edges = S["K"], S["geo"], S["X"], S["edges"]
    pts = {}; lines = {}; contain = 0; coplanar = 0
    dimL = len(Lb)
    for (e, f) in itertools.combinations(edges, 2):
        a, b = e; c, d = f
        u = geo.sub(X[b], X[a]); w = geo.sub(X[d], X[c])
        if not geo.det(u, w, geo.sub(X[c], X[a])).is_zero(): continue
        coplanar += 1
        pi = geo.cross(u, w)
        if geo.is_zero(pi): pi = geo.cross(u, geo.sub(X[c], X[a]))
        h = geo.cdot(pi, X[a])
        pu = [geo.cdot(pi, l) for l in Lb]
        if h.is_zero() and all(q.is_zero() for q in pu):
            contain += 1
        elif dimL == 1 and not pu[0].is_zero():
            t = K.div(h, pu[0]); pts.setdefault(str(t), (t, (e, f), "coplanar"))
        elif dimL == 2 and not all(q.is_zero() for q in pu):
            cv = geo.canon((pu[0], pu[1], -h)); lines.setdefault(geo.key(cv), (cv, (e, f)))
        # point reflection through O carrying e onto f
        for (p1, p2) in (((a, c), (b, d)), ((a, d), (b, c))):
            s1 = geo.add(X[p1[0]], X[p1[1]]); s2 = geo.add(X[p2[0]], X[p2[1]])
            if geo.key(s1) != geo.key(s2): continue
            Om = geo.sc(K.inv(K.c(2)), s1)
            # Om in L ?
            if dimL == 0: continue
            if dimL == 1:
                l = Lb[0]; j = next(t for t in range(3) if not l[t].is_zero()); t = K.div(Om[j], l[j])
                if geo.key(geo.sc(t, l)) == geo.key(Om): pts.setdefault(str(t), (t, (e, f), "swap"))
            else:
                if geo.det(Lb[0], Lb[1], Om).is_zero():
                    M = [[Lb[0][r], Lb[1][r]] for r in range(3)]
                    # coordinates s, t of Om in the basis of L
                    for r1, r2 in itertools.combinations(range(3), 2):
                        dd = K.red(M[r1][0] * M[r2][1] - M[r1][1] * M[r2][0])
                        if not dd.is_zero():
                            s_ = K.div(K.red(Om[r1] * M[r2][1] - Om[r2] * M[r1][1]), dd)
                            t_ = K.div(K.red(M[r1][0] * Om[r2] - M[r2][0] * Om[r1]), dd)
                            break
                    pts.setdefault(str(s_) + "|" + str(t_), ((s_, t_), (e, f), "swap"))
    return pts, lines, contain, coplanar

def point_of(S, Lb, t):
    geo = S["geo"]
    if len(Lb) == 1: return geo.sc(t, Lb[0])
    return geo.add(geo.sc(t[0], Lb[0]), geo.sc(t[1], Lb[1]))

def coords_in_L(S, Lb, O):
    """coordinates of a point O of L in the basis Lb (exact; asserts O in L)."""
    K, geo = S["K"], S["geo"]
    if len(Lb) == 1:
        l = Lb[0]; j = next(t for t in range(3) if not l[t].is_zero()); t = K.div(O[j], l[j])
        assert geo.key(geo.sc(t, l)) == geo.key(O); return t
    for r1, r2 in itertools.combinations(range(3), 2):
        dd = K.red(Lb[0][r1] * Lb[1][r2] - Lb[1][r1] * Lb[0][r2])
        if not dd.is_zero():
            s_ = K.div(K.red(O[r1] * Lb[1][r2] - O[r2] * Lb[1][r1]), dd)
            t_ = K.div(K.red(Lb[0][r1] * O[r2] - Lb[0][r2] * O[r1]), dd)
            assert geo.key(point_of(S, Lb, (s_, t_))) == geo.key(O); return (s_, t_)

def in_special(S, Lb, sp_pts, sp_lines, O):
    K = S["K"]
    if not Lb: return False
    c = coords_in_L(S, Lb, O)
    if len(Lb) == 1:
        return str(c) in sp_pts
    if (str(c[0]) + "|" + str(c[1])) in sp_pts: return True
    return any(K.red(cv[0] * c[0] + cv[1] * c[1] + cv[2]).is_zero() for cv, _ in sp_lines.values())

def elements_containing(S, Lb, sp_pts, sp_lines, O):
    """the special elements (points, lines of L) that contain O, as sorted keys."""
    K = S["K"]
    if not Lb: return []
    c = coords_in_L(S, Lb, O)
    if len(Lb) == 1:
        return [str(c)] if str(c) in sp_pts else []
    out = [k for k in sp_pts if k == str(c[0]) + "|" + str(c[1])]
    out += [k for k, (cv, _) in sp_lines.items() if K.red(cv[0] * c[0] + cv[1] * c[1] + cv[2]).is_zero()]
    return sorted(str(k) for k in out)

def run(j, entry, digits, ref):
    t0 = time.time()
    S = build(entry, digits)
    K, geo = S["K"], S["geo"]
    ops = symmetry(S)
    Lb = fixed_space(S, ops)
    mirrors = mirror_covectors(S, ops)
    Oc = geo.Z
    Ov = volume_centroid(S)
    row = {"J": j, "name": entry["name"], "field_degree": K.deg, "minpoly": S["minpoly"], "theta": S["theta"],
           "checks": S["checks"], "group_order": len(ops), "mirror_planes": len(mirrors), "dim_fixed_space": len(Lb),
           "same_centre": geo.key(Oc) == geo.key(Ov), "volume_centroid_interior": interior(S, Ov)}
    # group sanity: L contains both centroids
    assert all(geo.key(Ov) == geo.key(tuple(K.red(sum((M[r][s] * Ov[s] for s in range(3)), K.zero)) for r in range(3))) for _, M in ops), "volume centroid not fixed"
    vc = vacuus(S, Oc, mirrors); vv = vacuus(S, Ov, mirrors)
    row["corner"] = {k: v for k, v in vc.items() if not k.startswith("_")}
    row["volume"] = {k: v for k, v in vv.items() if not k.startswith("_")}
    row["structure_equal"] = structure(vc) == structure(vv)
    row["slices_equal"] = row["corner"] == row["volume"]
    # centre independence
    if len(Lb) >= 1:
        sp_pts, sp_lines, contain, coplanar = special_set(S, Lb)
        row["coplanar_edge_pairs"] = coplanar; row["pairs_whose_plane_contains_L"] = contain
        row["special_points"] = len(sp_pts); row["special_lines"] = len(sp_lines)
        row["corner_centroid_special"] = in_special(S, Lb, sp_pts, sp_lines, Oc)
        row["volume_centroid_special"] = in_special(S, Lb, sp_pts, sp_lines, Ov)
        Ac = elements_containing(S, Lb, sp_pts, sp_lines, Oc); Av = elements_containing(S, Lb, sp_pts, sp_lines, Ov)
        row["special_elements_at_corner_centroid"] = len(Ac); row["special_elements_at_volume_centroid"] = len(Av)
        row["same_special_elements"] = Ac == Av
        # shared plates about the corner centroid that do not contain L (LEAD 8 says: none)
        bad = 0
        for es in vc["_partition"]:
            if len(es) < 2: continue
            a, b = es[0]
            pi = geo.cross(geo.sub(X_(S, a), Oc), geo.sub(X_(S, b), Oc))
            if not all(geo.cdot(pi, l).is_zero() for l in Lb): bad += 1
        row["shared_plates_not_containing_L"] = bad
        # special centres inside the solid and the Vacuus there (points only; lines: a point on each)
        inside = []
        for key_, (t, pair, why) in sp_pts.items():
            O = point_of(S, Lb, t)
            if interior(S, O):
                v = vacuus(S, O, mirrors)
                d2 = geo.g(O, O)
                sgn = K.sign(t) if not isinstance(t, tuple) else 1
                inside.append({"t": key_, "distance_from_corner_centroid": sgn * K.val(d2) ** 0.5, "distance_squared_exact": str(d2),
                               "why": why, "pair": [list(pair[0]), list(pair[1])],
                               "same_structure_as_corner_centroid": structure(v) == structure(vc), "kind": v["kind"], "plates": v["plates"]})
        row["special_points_inside"] = inside
        # control: a generic centre of L inside the solid (rational combination, not special)
        rng = random.Random(j)
        ctrl = None
        for _ in range(40):
            if len(Lb) == 1: t = K.c(fmpq(rng.randint(-50, 50), rng.randint(50, 400)))
            else: t = (K.c(fmpq(rng.randint(-50, 50), rng.randint(50, 400))), K.c(fmpq(rng.randint(-50, 50), rng.randint(50, 400))))
            O = point_of(S, Lb, t)
            if interior(S, O) and not in_special(S, Lb, sp_pts, sp_lines, O):
                ctrl = structure(vacuus(S, O, mirrors)) == structure(vc); break
        row["control_generic_centre_same"] = ctrl
        # the theorem predicts: a generic centre gives the corner centroid's structure exactly when no special element contains it
        row["control_as_predicted"] = (ctrl == (len(Ac) == 0)) if ctrl is not None else None
    row["secs"] = round(time.time() - t0, 1)
    if ref is not None:
        r = ref
        row["agrees_24nov"] = {lab: all(r[lab][k] == row[lab][k] for k in ("kind", "plates", "plate_classes", "face_plates", "face_plate_classes"))
                               for lab in ("corner", "volume")}
        row["agrees_24nov"]["same_centre"] = r["same_centre"] == row["same_centre"]
    return row

def X_(S, i): return S["X"][i]

if __name__ == "__main__":
    src = sys.argv[1]; outf = sys.argv[2]; digits = int(sys.argv[3]); js = [int(a) for a in sys.argv[4:]]
    data = json.load(open(src))
    try: ref = {r["J"]: r for r in json.load(open("data/johnson-exact-24nov.json"))}
    except Exception: ref = {}
    try: out = {int(k): v for k, v in json.load(open(outf)).items()}
    except Exception: out = {}
    js = js or sorted(int(k) for k in data)
    for i, j in enumerate(js):
        try:
            row = run(j, data[str(j)], digits, ref.get(j))
        except Exception as e:
            import traceback; traceback.print_exc()
            row = {"J": j, "error": repr(e)}
        out[j] = row
        json.dump(out, open(outf, "w"), indent=1, default=str)
        print(f"PROGRESS {(i+1)/len(js):.3f} J{j} deg {row.get('field_degree')} checks {all(row.get('checks', {0: False}).values())} "
              f"group {row.get('group_order')} dimL {row.get('dim_fixed_space')} kind {row.get('corner', {}).get('kind')} plates {row.get('corner', {}).get('plates')} "
              f"same_centre {row.get('same_centre')} struct_equal {row.get('structure_equal')} special(c,v) {row.get('corner_centroid_special')},{row.get('volume_centroid_special')} "
              f"agrees24 {row.get('agrees_24nov')} ctrl {row.get('control_generic_centre_same')} {row.get('secs')}s", flush=True)
    print("STEP done rows", len(out))
