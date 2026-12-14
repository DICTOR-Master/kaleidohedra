"""Every wall of every parent (#136 rebuild, 14 Dec 2026).
Builds each parent's triangles (outward), lists its walls exactly as the Lean `walls` does, checks every wall exactly
(sympy), and for the s and t families finds the signed permutation carrying a representative wall onto each wall."""
import itertools, json, sys
import sympy as sp
s5 = sp.sqrt(5); phi = (1 + s5) / 2
t, s = sp.symbols('t s', positive=True)

def V(*a): return sp.Matrix(a)

def tris_from_faces(pts, faces, centres=None):
    """faces: lists of point indices (any order); centre index or None; returns outward triangles"""
    out = []
    for fi, f in enumerate(faces):
        c = None if centres is None else centres[fi]
        P = [pts[i] for i in f]
        g = sum(P, sp.zeros(3, 1)) / len(P)
        # order cyclically around the face normal g
        n = g
        a0 = (P[0] - g)
        b0 = n.cross(a0)
        ang = lambda p: sp.atan2(float((p - g).dot(b0)), float((p - g).dot(a0)))
        order = sorted(f, key=lambda i: ang(pts[i]))
        if c is None:
            assert len(order) == 3
            out.append(tuple(order))
        else:
            for k in range(len(order)):
                out.append((c, order[k], order[(k + 1) % len(order)]))
    # orient outward
    res = []
    for (a, b, c) in out:
        nrm = (pts[b] - pts[a]).cross(pts[c] - pts[a])
        if sp.simplify(nrm.dot(pts[a] + pts[b] + pts[c])) < 0:
            res.append((a, c, b))
        else:
            res.append((a, b, c))
    return res

def apex(a, b, tri):
    x, y, z = tri
    if (x, y) == (a, b): return z
    if (y, z) == (a, b): return x
    if (z, x) == (a, b): return y
    return None

def walls(tris):
    W = []
    for (x, y, z) in tris:
        for (a, b, c) in [(x, y, z), (y, z, x), (z, x, y)]:
            if a < b:
                o = [apex(b, a, T) for T in tris if apex(b, a, T) is not None]
                if o: W.append((a, b, c, o[0]))
    return W

def closed(tris):
    return all(len([T for T in tris if apex(b, a, T) is not None]) == 1
               for (x, y, z) in tris for (a, b) in [(x, y), (y, z), (z, x)])

def coeffs(X, Y, Z, W):
    M = sp.Matrix.hstack(X, Y, Z)
    return [sp.nsimplify(sp.simplify(c)) for c in M.LUsolve(W)]

def isint(c): return sp.simplify(c).is_integer

def tie(X, Y, Z, Zp):
    c = coeffs(X, Y, Z, Zp + Z)
    return sp.simplify(c[2]) == 0 and isint(c[0]) and isint(c[1])

def seam(X, Y, Z, Zp):
    return not all(isint(c) for c in coeffs(X, Y, Z, Zp))

# ---- parents
def tetra():
    pts = [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1)]
    return pts, tris_from_faces(pts, [list(f) for f in itertools.combinations(range(4), 3)])

def octa():
    pts = [V(1, 0, 0), V(-1, 0, 0), V(0, 1, 0), V(0, -1, 0), V(0, 0, 1), V(0, 0, -1)]
    faces = [[a, b, c] for a in (0, 1) for b in (2, 3) for c in (4, 5)]
    return pts, tris_from_faces(pts, faces)

def cube_s(sv):
    corners = [V(x, y, z) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    cen = [V(sv, 0, 0), V(-sv, 0, 0), V(0, sv, 0), V(0, -sv, 0), V(0, 0, sv), V(0, 0, -sv)]
    pts = corners + cen
    faces, centres = [], []
    for k, (ax, sg) in enumerate([(0, 1), (0, -1), (1, 1), (1, -1), (2, 1), (2, -1)]):
        faces.append([i for i, p in enumerate(corners) if p[ax] == sg]); centres.append(8 + k)
    return pts, faces, centres

def jit(tv):
    pts = []
    for (a, b) in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
        pts.append(V(0, a, b * tv))
    for (a, b) in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
        pts.append(V(a * tv, 0, b))
    for (a, b) in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
        pts.append(V(a, b * tv, 0))
    return pts

def jit_faces():
    P = jit(phi)
    d2 = lambda i, j: sp.simplify((P[i] - P[j]).dot(P[i] - P[j]))
    faces = [list(f) for f in itertools.combinations(range(12), 3) if all(d2(i, j) == 4 for i, j in itertools.combinations(f, 2))]
    assert len(faces) == 20
    return faces

def dodeca():
    pts = [V(x, y, z) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    a, b = phi - 1, phi
    for (u, v) in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
        pts.append(V(0, u * a, v * b))
    for (u, v) in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
        pts.append(V(v * b, 0, u * a))
    for (u, v) in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
        pts.append(V(u * a, v * b, 0))
    pts = [p.applyfunc(sp.nsimplify) for p in pts]
    d2 = lambda i, j: sp.simplify((pts[i] - pts[j]).dot(pts[i] - pts[j]))
    e2 = min(d2(0, j) for j in range(1, 20))
    # faces: 5-cycles; find via normals: each face = points maximizing dot with a face direction
    faces = []
    for i, j, k in itertools.combinations(range(20), 3):
        n = (pts[j] - pts[i]).cross(pts[k] - pts[i])
        if n == sp.zeros(3, 1): continue
        dots = [sp.simplify(n.dot(p - pts[i])) for p in pts]
        if all(d <= 0 for d in dots) or all(d >= 0 for d in dots):
            f = sorted(q for q in range(20) if dots[q] == 0)
            if len(f) == 5 and f not in faces: faces.append(f)
    assert len(faces) == 12
    centres = []
    for f in faces:
        g = (sum([pts[q] for q in f], sp.zeros(3, 1)) / 5).applyfunc(sp.nsimplify)
        centres.append(len(pts)); pts.append(g)
    return pts, faces, list(range(20, 32))

out = {}
def report(name, pts, tris, expect):
    assert closed(tris), name
    W = walls(tris)
    bad = []
    for w in W:
        X, Y, Z, Zp = (pts[i] for i in w)
        e = expect(w)
        ok = tie(X, Y, Z, Zp) if e else (seam(X, Y, Z, Zp) and seam(X, Y, Zp, Z))
        if not ok: bad.append(w)
    print(f"{name}: {len(tris)} triangles, {len(W)} walls, closed, expected verdict on all: {not bad}", bad[:3])
    out[name] = {"tris": tris, "walls": W}
    return not bad

ok = True
p, T = tetra(); ok &= report("tetra", p, T, lambda w: True)
p, T = octa(); ok &= report("octa", p, T, lambda w: True)
p, F, C = cube_s(1); Tc = tris_from_faces(p, F, C)
ok &= report("cube", p, Tc, lambda w: not (w[0] < 8 and w[1] < 8))
p2, _, _ = cube_s(2); ok &= report("rd", p2, Tc, lambda w: True)
Tj = tris_from_faces(jit(phi), jit_faces())
ok &= report("cuboct", jit(1), Tj, lambda w: True)
ok &= report("ico", jit(phi), Tj, lambda w: False)
p, F, C = dodeca(); Td = tris_from_faces(p, F, C)
ok &= report("dodeca", p, Td, lambda w: False)
out["dodeca_pts"] = [[str(sp.nsimplify(x)) for x in q] for q in p]

# ---- families: signed permutations carrying a representative onto each wall (up to X<->Y, Z<->Z')
perms = list(itertools.permutations(range(3)))
signs = list(itertools.product([False, True], repeat=3))
def act(sig, eps, v): return V(*[(-1 if eps[i] else 1) * v[sig[i]] for i in range(3)])
def find(reps, pts, W):
    res = []
    for w in W:
        X, Y, Z, Zp = (pts[i] for i in w)
        hit = None
        for ri, R in enumerate(reps):
            for sig in perms:
                for eps in signs:
                    g = [act(sig, eps, v) for v in R]
                    for sxy in (False, True):
                        for szz in (False, True):
                            a, b = (g[1], g[0]) if sxy else (g[0], g[1])
                            c, d = (g[3], g[2]) if szz else (g[2], g[3])
                            if all(sp.simplify(u - v) == sp.zeros(3, 1) for u, v in [(a, X), (b, Y), (c, Z), (d, Zp)]):
                                hit = (ri, sig, eps, sxy, szz); break
                        if hit: break
                    if hit: break
                if hit: break
            if hit: break
        assert hit, w
        res.append(hit)
    return res

ps, _, _ = cube_s(s)
srep = [[V(s, 0, 0), V(1, 1, 1), V(1, -1, 1), V(1, 1, -1)], [V(1, 1, 1), V(1, 1, -1), V(s, 0, 0), V(0, s, 0)]]
out["sfam"] = find(srep, ps, walls(Tc))
jrep = [[V(0, 1, t), V(0, -1, t), V(t, 0, 1), V(-t, 0, 1)], [V(0, 1, t), V(t, 0, 1), V(1, t, 0), V(0, -1, t)]]
out["tfam"] = find(jrep, jit(t), walls(Tj))
print("s-family: all 36 walls carried from a representative:", len(out["sfam"]))
print("t-family: all 30 walls carried from a representative:", len(out["tfam"]))
json.dump(out, open(sys.argv[1] if len(sys.argv) > 1 else "walls.json", "w"), default=str)
print("FINAL ok" if ok else "FINAL FAIL")
