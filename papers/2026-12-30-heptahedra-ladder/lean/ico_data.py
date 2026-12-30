# Generates the icosahedron / truncated-icosahedron data for HeptahedraLadder/C60Cover.lean, exactly in Q(phi).
# Numbers a + b*phi as pairs of Fractions; phi^2 = phi + 1.
from fractions import Fraction as Fr
import itertools, math
PHI = (1 + 5 ** 0.5) / 2
def mul(p, q): a, b = p; c, d = q; return (a*c + b*d, a*d + b*c + b*d)
def add(p, q): return (p[0]+q[0], p[1]+q[1])
def sub(p, q): return (p[0]-q[0], p[1]-q[1])
def neg(p): return (-p[0], -p[1])
def val(p): return float(p[0]) + float(p[1]) * PHI
Z, O, P = (Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(0), Fr(1))
PM1 = (Fr(-1), Fr(1))  # phi - 1
def cyc(v): return [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]
ico = []
for s1 in (1, -1):
    for s2 in (1, -1):
        b = (Z, O if s1 > 0 else neg(O), P if s2 > 0 else neg(P))
        ico += cyc(b)
dod = []
for s in itertools.product((1, -1), repeat=3):
    dod.append(tuple(O if t > 0 else neg(O) for t in s))
for s1 in (1, -1):
    for s2 in (1, -1):
        dod += cyc((Z, P if s1 > 0 else neg(P), PM1 if s2 > 0 else neg(PM1)))
def dot(u, v):
    r = Z
    for a, b in zip(u, v): r = add(r, mul(a, b))
    return r
def cross(u, v):
    return (sub(mul(u[1], v[2]), mul(u[2], v[1])), sub(mul(u[2], v[0]), mul(u[0], v[2])), sub(mul(u[0], v[1]), mul(u[1], v[0])))
PHI2 = (Fr(1), Fr(1))
assert len(ico) == 12 and len(dod) == 20 and len(set(ico)) == 12 and len(set(dod)) == 20
faces = []
for g, D in enumerate(dod):
    assert dot(D, D) == (Fr(3), Fr(0))
    vs = [i for i, X in enumerate(ico) if dot(D, X) == PHI2]
    assert len(vs) == 3, (g, vs)
    for X in ico: assert val(dot(D, X)) <= val(PHI2) + 1e-12
    a, b, c = vs
    if val(dot(cross(ico[a], ico[b]), ico[c])) < 0: a, b = b, a
    faces.append((a, b, c))
nb = []
for f, (a, b, c) in enumerate(faces):
    row = []
    for (i, j) in ((a, b), (b, c), (c, a)):
        gs = [g for g, fv in enumerate(faces) if g != f and i in fv and j in fv]
        assert len(gs) == 1
        g = gs[0]
        lhs = cross(ico[i], ico[j]); rhs = tuple(mul(PHI2, sub(x, y)) for x, y in zip(dod[f], dod[g]))
        assert lhs == rhs, (f, i, j)
        row.append(g)
    nb.append(row)
def lean(p):
    a, b = p
    tbl = {(0, 0): "0", (1, 0): "1", (-1, 0): "-1", (0, 1): "φ", (0, -1): "-φ", (-1, 1): "φ - 1", (1, -1): "1 - φ"}
    return tbl[(int(a), int(b))]
def vec(v): return "![" + ", ".join(lean(x) for x in v) + "]"
print("/-- The 12 icosahedron corners: the cyclic permutations of `(0, ±1, ±φ)`. -/")
print("noncomputable def icoV : Fin 12 → R3 :=\n  ![" + ",\n    ".join(vec(v) for v in ico) + "]\n")
print("/-- The 20 face normals (dodecahedron corners `(±1, ±1, ±1)` and cyclic permutations of `(0, ±φ, ±(φ − 1))`),\nscaled so that `D f · X = φ + 1` on the corners `X` of face `f`. -/")
print("noncomputable def D : Fin 20 → R3 :=\n  ![" + ",\n    ".join(vec(v) for v in dod) + "]\n")
print("/-- The corners of face `f`, ordered so that `det (X₀, X₁, X₂) > 0`. -/")
print("def fv : Fin 20 → Fin 3 → Fin 12 :=\n  ![" + ", ".join("![%d, %d, %d]" % t for t in faces) + "]\n")
print("/-- `nb f e`: the face across the edge `(X e, X (e + 1))` of face `f`. -/")
print("def nb : Fin 20 → Fin 3 → Fin 20 :=\n  ![" + ", ".join("![%d, %d, %d]" % tuple(r) for r in nb) + "]\n")
# ---------------- rotations: P (cyclic), S = diag(1,-1,-1), R5 (face 0 -> face 8) ----------------
def inv(p):
    a, b = p; N = a*a + a*b - b*b; assert N != 0
    return ((a + b) / N, -b / N)
def matmul(A, B): return [[ (lambda i, j: add(add(mul(A[i][0], B[0][j]), mul(A[i][1], B[1][j])), mul(A[i][2], B[2][j])))(i, j) for j in range(3)] for i in range(3)]
def matinv(M):
    # adjugate / det
    def m(i, j): return M[i][j]
    det = add(add(mul(m(0,0), sub(mul(m(1,1), m(2,2)), mul(m(1,2), m(2,1)))), neg(mul(m(0,1), sub(mul(m(1,0), m(2,2)), mul(m(1,2), m(2,0)))))), mul(m(0,2), sub(mul(m(1,0), m(2,1)), mul(m(1,1), m(2,0)))))
    di = inv(det)
    C = [[None]*3 for _ in range(3)]
    for i in range(3):
        for j in range(3):
            r = [k for k in range(3) if k != j]; c = [k for k in range(3) if k != i]
            minor = sub(mul(M[r[0]][c[0]], M[r[1]][c[1]]), mul(M[r[0]][c[1]], M[r[1]][c[0]]))
            C[i][j] = mul(di, minor if (i + j) % 2 == 0 else neg(minor))
    return C
def cols(f): return [[ico[faces[f][e]][i] for e in range(3)] for i in range(3)]
def app(A, v): return tuple(add(add(mul(A[i][0], v[0]), mul(A[i][1], v[1])), mul(A[i][2], v[2])) for i in range(3))
def perm(A, L):
    out = []
    for v in L:
        w = app(A, v); assert w in L, "not a symmetry"; out.append(L.index(w))
    assert sorted(out) == list(range(len(L))); return out
I3 = [[O if i == j else Z for j in range(3)] for i in range(3)]
def transpose(A): return [[A[j][i] for j in range(3)] for i in range(3)]
Pm = [[Z, O, Z], [Z, Z, O], [O, Z, Z]]
Sm = [[O, Z, Z], [Z, neg(O), Z], [Z, Z, neg(O)]]
Rm = matmul(cols(8), matinv(cols(0)))
for A in (Pm, Sm, Rm): assert matmul(transpose(A), A) == I3
gens = {"gP": Pm, "gS": Sm, "gR": Rm}
pV = {k: perm(A, ico) for k, A in gens.items()}; pD = {k: perm(A, dod) for k, A in gens.items()}
def lean2(p):
    a, b = p
    def fr(q): return str(q.numerator) if q.denominator == 1 else "(%d / %d)" % (q.numerator, q.denominator)
    if b == 0: return fr(a)
    if a == 0: return fr(b) + " * φ"
    return "(" + fr(a) + " + " + fr(b) + " * φ)"
print("/-- R5: the rotation taking face 0 to face 8 (corners in order). -/")
print("noncomputable def matR : Matrix (Fin 3) (Fin 3) ℝ :=\n  !![" + ";\n    ".join(", ".join(lean2(x) for x in row) for row in Rm) + "]\n")
for k in gens:
    print("-- %s: V %s" % (k, pV[k])); print("-- %s: D %s" % (k, pD[k]))
# BFS words on faces (action on D indices); word w = [g1, g2, ...] means g1 o g2 o ...
from collections import deque
words = {0: []}; q = deque([0])
while q:
    f = q.popleft()
    for k in gens:
        g = pD[k][f]
        if g not in words: words[g] = [k] + words[f]; q.append(g)
assert len(words) == 20
for f in range(20): print("-- word %d: %s" % (f, words[f]))
