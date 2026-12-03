# Generate the exact data tables of the icosahedron (I) and dodecahedron (D) builds for the Lean certificates of #126
# Theorem 8 (M1b): corner directions in Z[phi]^3 (a + b phi), the 20 / 60 triangles (cones from the centre), the partner
# across each wall with matching permutations, wall certificates (Cramer, exact) and separation certificates for every
# other ordered pair of cones (a plane through the centre: cross product of two corner directions, or a direction).
# Every sign is decided exactly in Z[phi] by the same rule as the Lean function zpPos. With Claude (Anthropic).
import itertools, sys

def add(x, y): return (x[0] + y[0], x[1] + y[1])
def neg(x): return (-x[0], -x[1])
def sub(x, y): return add(x, neg(y))
def mul(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
Z = (0, 0)
def pos(x):
    a, b = x
    nrm = a * a + a * b - b * b
    return (a >= 0 and b >= 0 and a + b > 0) or (a > 0 and b < 0 and nrm > 0) or (a < 0 and b > 0 and nrm < 0)
def nonneg(x): return x == Z or pos(x)
def dot(u, v): return add(add(mul(u[0], v[0]), mul(u[1], v[1])), mul(u[2], v[2]))
def cross(u, v):
    return (sub(mul(u[1], v[2]), mul(u[2], v[1])), sub(mul(u[2], v[0]), mul(u[0], v[2])), sub(mul(u[0], v[1]), mul(u[1], v[0])))
def det(u, v, w): return dot(u, cross(v, w))
def vneg(u): return tuple(neg(c) for c in u)
def vsub(u, v): return tuple(sub(a, b) for a, b in zip(u, v))
def smul(c, u): return tuple(mul(c, a) for a in u)
def vadd(u, v): return tuple(add(a, b) for a, b in zip(u, v))
ONE, PHI, IPHI = (1, 0), (0, 1), (-1, 1)   # 1, phi, 1/phi = phi - 1
def sg(s, x): return x if s > 0 else neg(x)
def cyc(v): return [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]

ico = []
for s1 in (1, -1):
    for s2 in (1, -1): ico += cyc((Z, sg(s1, ONE), sg(s2, PHI)))
dod = [(sg(a, ONE), sg(b, ONE), sg(c, ONE)) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
for s1 in (1, -1):
    for s2 in (1, -1): dod += cyc((Z, sg(s1, IPHI), sg(s2, PHI)))
assert len(set(ico)) == 12 and len(set(dod)) == 20
def d2(u, v): w = vsub(u, v); return dot(w, w)

PERMS = [(0, 1, 2), (1, 0, 2), (2, 1, 0), (0, 2, 1), (1, 2, 0), (2, 0, 1)]   # perm6N 0..5: i -> p[i]

def tables(dirs, tris):
    N = len(tris)
    part, sgt, sgt2, wc = [], [], [], []
    for t in range(N):
        P, S1, S2, W = [], [], [], []
        for k in range(3):
            others = [i for i in range(3) if i != k]
            shared = {tris[t][i] for i in others}
            cand = [u for u in range(N) if u != t and shared <= set(tris[u])]
            assert len(cand) == 1, (t, k, cand)
            u = cand[0]
            sig = (others[0], others[1], k)
            sig2 = (tris[u].index(tris[t][sig[0]]), tris[u].index(tris[t][sig[1]]))
            sig2 = sig2 + (3 - sig2[0] - sig2[1],)
            P.append(u); S1.append(PERMS.index(sig)); S2.append(PERMS.index(sig2))
            Du, Dw, Dz = (dirs[tris[t][sig[i]]] for i in range(3))
            Dz2 = dirs[tris[u][sig2[2]]]
            dl = det(Du, Dw, Dz)
            A, B, C = det(Dz2, Dw, Dz), det(Du, Dz2, Dz), det(Du, Dw, Dz2)
            G = neg(C)
            if not pos(dl): dl, A, B, G = neg(dl), neg(A), neg(B), neg(G)
            assert pos(dl) and pos(G), (t, k)
            assert smul(dl, Dz2) == vsub(vadd(smul(A, Du), smul(B, Dw)), smul(G, Dz))
            W.append((A, B, G, dl))
        assert len(set(P)) == 3
        part.append(tuple(P)); sgt.append(tuple(S1)); sgt2.append(tuple(S2)); wc.append(tuple(W))
    sep = []
    for t in range(N):                                   # independence
        assert pos(det(*(dirs[i] for i in tris[t]))) or pos(neg(det(*(dirs[i] for i in tris[t]))))
    return part, sgt, sgt2, wc, sep

def lz(x): return f"({x[0]}, {x[1]})"
def lv(u): return "(" + ", ".join(lz(c) for c in u) + ")"
def lean_block(pre, dirs, tris, part, sgt, sgt2, wc, sep):
    out = []
    out.append(f"/-- Corner directions (`a + b φ` per coordinate). -/\ndef {pre}Dirs : List ZV :=\n  [" + ",\n   ".join(lv(u) for u in dirs) + "]")
    out.append(f"/-- The triangles (cones), corner labels. -/\ndef {pre}Tri : List (ℕ × ℕ × ℕ) :=\n  [" + ", ".join(str(t) for t in tris) + "]")
    out.append(f"/-- The partner cone across the wall opposite position 0, 1, 2. -/\ndef {pre}Part : List (ℕ × ℕ × ℕ) :=\n  [" + ", ".join(str(t) for t in part) + "]")
    out.append(f"/-- The permutation (`perm6N`) of the cone at each wall. -/\ndef {pre}Sg : List (ℕ × ℕ × ℕ) :=\n  [" + ", ".join(str(t) for t in sgt) + "]")
    out.append(f"/-- The permutation (`perm6N`) of the partner at each wall. -/\ndef {pre}Sg' : List (ℕ × ℕ × ℕ) :=\n  [" + ", ".join(str(t) for t in sgt2) + "]")
    def w4(w): return "(" + ", ".join(lz(c) for c in w) + ")"
    out.append(f"/-- Wall certificates `(A, B, G, Δ)`: `Δ D_z' = A D_u + B D_w - G D_z`. -/\ndef {pre}W : List (WCert × WCert × WCert) :=\n  [" +
               ",\n   ".join("(" + ", ".join(w4(w) for w in row) + ")" for row in wc) + "]")
    def s4(c): return f"({c[0]}, {c[1]}, {'true' if c[2] else 'false'}, {c[3]})"
    out.append(f"/-- Separation certificates per ordered pair: `(v, w, flip, k)`. -/\ndef {pre}S : List (List (ℕ × ℕ × Bool × ℕ)) :=\n  [" +
               ",\n   ".join("[" + ", ".join(s4(c) for c in row) + "]" for row in sep) + "]")
    return "\n\n".join(out)


import math
from scipy.spatial import ConvexHull

def icofaces():
    E = (4, 0)
    F = []
    for a, b, c in itertools.combinations(range(12), 3):
        if d2(ico[a], ico[b]) == E and d2(ico[a], ico[c]) == E and d2(ico[b], ico[c]) == E:
            if not pos(det(ico[a], ico[b], ico[c])): b, c = c, b
            F.append((a, b, c))
    assert len(F) == 20
    return F

def zl(n): return (n, 0)
def lin3(a, b, c, A, B, C): return vadd(vadd(smul(zl(a), A), smul(zl(b), B)), smul(zl(c), C))
def fval(z):  # float value of a + b phi
    return z[0] + z[1] * (1 + 5 ** 0.5) / 2

def build_class(h, k):
    T = h * h + h * k + k * k
    pts = []
    R = h + k + 2
    for (ia, ib, ic) in icofaces():
        A, B, C = ico[ia], ico[ib], ico[ic]
        for a in range(-R, R + 1):
            for b in range(-R, R + 1):
                S = a * (h + k) + b * k; Rr = b * h - a * k; U = T - S - Rr
                if S >= 0 and Rr >= 0 and U >= 0:
                    p = lin3(U, S, Rr, A, B, C)
                    if p not in pts: pts.append(p)
    assert len(pts) == 10 * T + 2, (len(pts), T)
    fl = [[fval(c) for c in p] for p in pts]
    fl = [[x / math.sqrt(sum(y * y for y in v)) for x in v] for v in fl]
    hull = ConvexHull(fl)
    tris = []
    for sx in hull.simplices:
        a, b, c = (int(x) for x in sx)
        if not pos(det(pts[a], pts[b], pts[c])): b, c = c, b
        assert pos(det(pts[a], pts[b], pts[c]))
        tris.append((a, b, c))
    assert len(tris) == 20 * T
    return pts, tris

def mults(dirs, M=10 ** 6):
    return [max(1, round(M / math.sqrt(sum(fval(c) ** 2 for c in v)))) for v in dirs]

def conv_ok(dirs, tris, mult):
    P = [smul(zl(m), v) for m, v in zip(mult, dirs)]
    for t in tris:
        a, b, c = t
        n = cross(vsub(P[b], P[a]), vsub(P[c], P[a]))
        cc = dot(n, P[a])
        if not pos(cc): return False
        for v in range(len(dirs)):
            if v in t: continue
            if not pos(sub(cc, dot(n, P[v]))): return False
    return True

def incid(dirs, tris):
    return [[t for t, tr in enumerate(tris) if v in tr] for v in range(len(dirs))]

out = []
summary = []
ok = True
for (h, k) in ((1, 1), (2, 0), (2, 1), (3, 1), (3, 2)):
    dirs, tris = build_class(h, k)
    part, sgt, sgt2, wc, _ = tables(dirs, tris)
    for M in (10 ** 2, 3 * 10 ** 2, 10 ** 3, 3 * 10 ** 3, 10 ** 4, 10 ** 5, 10 ** 6):
        mult = mults(dirs, M)
        cv = conv_ok(dirs, tris, mult)
        if cv: break
    summary.append(f"class ({h},{k}): smallest multiplier scale passing the exact convexity check: {M}")
    inc = incid(dirs, tris)
    degs = sorted(set(len(l) for l in inc))
    summary.append(f"class ({h},{k}): {len(dirs)} directions, {len(tris)} cones, convex certificate {cv}, vertex degrees {degs}")
    ok = ok and cv
    pre = f"c{h}{k}"
    blk = lean_block(pre, dirs, tris, part, sgt, sgt2, wc, [])
    blk = blk[:blk.index("/-- Separation certificates")].rstrip()
    blk += f"\n\n/-- Position multipliers (convexity certificate). -/\ndef {pre}Mult : List ℕ := {mult}"
    blk += f"\n\n/-- Triangles at each corner. -/\ndef {pre}Inc : List (List ℕ) := {inc}"
    out.append(blk)
    print("PROGRESS", h, k, file=sys.stderr)
hdr = """module

public import Mathlib
public import DictoHeptahedra.ZPhi

@[expose] public section

/-!
# Exact data of the class-(h, k) heptahedron sets (generated by gen_cls.py)

As in chiral_sets.py: the class-(h, k) lattice points on the faces of the icosahedron (exact, `U A + S B + R C`), the
triangles of the convex hull of their projections to the sphere (found numerically, all checked exactly by the kernel in
`ClassBuilds.lean`), partner and wall tables, position multipliers for the convexity certificate, incidence lists.
-/

namespace DictoHeptahedraProof

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

"""
open(sys.argv[1], "w").write(hdr + "\n\n".join(out) + "\n\nend DictoHeptahedraProof\n")
print("\n".join(summary))
print("FINAL ok" if ok else "FINAL FAIL")
