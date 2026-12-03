# Generate the exact data tables of the octahedron (O) and cube (C) builds (same method as gen_builds.py) for the Lean certificates of #126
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

def build_I():
    dirs = ico
    E = (4, 0)
    tris = []
    for a, b, c in itertools.combinations(range(12), 3):
        if d2(dirs[a], dirs[b]) == E and d2(dirs[a], dirs[c]) == E and d2(dirs[b], dirs[c]) == E: tris.append((a, b, c))
    assert len(tris) == 20
    return dirs, tris

def build_D():
    dirs = dod[:]
    E = (8, -4)                       # (2/phi)^2 = 8 - 4 phi
    normals = []
    for s1 in (1, -1):
        for s2 in (1, -1): normals += cyc((Z, sg(s1, PHI), sg(s2, ONE)))
    faces = []
    for n in normals:
        vals = [dot(n, v) for v in dod]
        mx = vals[0]
        for v in vals:
            if pos(sub(v, mx)): mx = v
        f = [i for i, v in enumerate(vals) if v == mx]
        assert len(f) == 5, f
        faces.append(f)
    tris = []
    for fi, f in enumerate(faces):
        dirs.append(normals[fi])       # face centre direction, label 20 + fi
        c = 20 + fi
        for a, b in itertools.combinations(f, 2):
            if d2(dod[a], dod[b]) == E: tris.append((c, a, b))
    assert len(tris) == 60
    return dirs, tris, normals, faces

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
    # separation certificates
    cands = [(v, w, fl) for v in range(len(dirs)) for w in range(len(dirs)) if v < w for fl in (False, True)]
    cands += [(v, v, fl) for v in range(len(dirs)) for fl in (False, True)]
    cands += [(v, w, fl) for v in range(len(dirs)) for w in range(len(dirs)) if v > w for fl in (False, True)]
    def fvec(c):
        v, w, fl = c
        f = cross(dirs[v], dirs[w]) if v < w else (dirs[v] if v == w else vadd(dirs[v], dirs[w]))
        return vneg(f) if fl else f
    sep = []
    for t in range(N):
        row = []
        for t2 in range(N):
            if t2 == t or t2 in part[t]:
                row.append((0, 0, False, 0)); continue
            sh = set(tris[t]) & set(tris[t2])
            assert len(sh) <= 1
            k = tris[t].index(next(iter(sh))) if sh else 0
            found = None
            for c in cands:
                f = fvec(c)
                a = [dot(f, dirs[tris[t][i]]) for i in range(3)]
                b = [dot(f, dirs[tris[t2][j]]) for j in range(3)]
                if all(nonneg(x) for x in a) and all(pos(a[i]) for i in range(3) if i != k) and all(nonneg(neg(x)) for x in b):
                    found = c; break
            assert found is not None, (t, t2)
            row.append((found[0], found[1], found[2], k))
        sep.append(row)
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


def build_O():
    dirs = []
    for i in range(3):
        for sgn in (1, -1):
            v = [Z, Z, Z]; v[i] = (sgn, 0); dirs.append(tuple(v))
    tris = [(a, b, c) for a, b, c in itertools.combinations(range(6), 3)
            if d2(dirs[a], dirs[b]) == (2, 0) and d2(dirs[a], dirs[c]) == (2, 0) and d2(dirs[b], dirs[c]) == (2, 0)]
    assert len(tris) == 8
    return dirs, tris

def build_C():
    cube = [(sg(a, ONE), sg(b, ONE), sg(c, ONE)) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
    cen = []
    for i in range(3):
        for sgn in (1, -1):
            v = [Z, Z, Z]; v[i] = (sgn, 0); cen.append(tuple(v))
    dirs = cube + cen
    tris = []
    for ci, c in enumerate(cen):
        f = [i for i, v in enumerate(cube) if dot(c, v) == (1, 0)]
        assert len(f) == 4
        for a, b in itertools.combinations(f, 2):
            if d2(cube[a], cube[b]) == (4, 0): tris.append((8 + ci, a, b))
    assert len(tris) == 24
    return dirs, tris

dO, tO = build_O()
TO = tables(dO, tO)
dC, tC = build_C()
TC = tables(dC, tC)
hdr = """module

public import Mathlib
public import DictoHeptahedra.ZPhi

@[expose] public section

/-!
# Exact data of the octahedron and cube builds (generated by gen_oc.py)

Octahedron: corners `±e_i` (labels 0 to 5), 8 faces. Cube: labels 0 to 7 the cube's vertices, 8 to 13 its face centres;
24 triangles (face centre, edge). Every table is checked by the kernel (`OcBuilds.lean`).
-/

namespace DictoHeptahedraProof

"""
src = hdr + lean_block("oct", dO, tO, *TO) + "\n\n" + lean_block("cub", dC, tC, *TC) + "\n\nend DictoHeptahedraProof\n"
open(sys.argv[1], "w").write(src)
nO = sum(1 for r in TO[4] for c in r if not (c == (0, 0, False, 0)))
nC = sum(1 for r in TC[4] for c in r if not (c == (0, 0, False, 0)))
print(f"O: 8 cones, separated ordered pairs {nO}; C: 24 cones, separated ordered pairs {nC}")
print("FINAL ok" if (nO == 8 * 4 and nC > 0) else "FINAL FAIL: pair counts")
