# M1 step 2 (30 Nov 2026; with Claude (Anthropic)): the finite label table, checked exactly (integers and fractions only).
# f(x) = (x+y+z, x-y-z, -x+y-z, -x-y+z); the open cell of a label L = (a, b, c, d) is {2L_i < f_i < 2L_i + 2}.
# Facts checked: (A) every face plane of H0 and of HI0 = 4 - H0 is f_i = even constant, so every open cell lies inside or outside
# each piece as a whole; (B) a cell is non-empty iff a+b+c+d in {-3,-2,-1}; (C) the fcc translations shift labels by
# g1 = (2,0,0,-2), g2 = (2,0,-2,0), g3 = (2,-2,0,0), so every label reduces to one with b, c, d in {0,1}: 8 x 3 = 24 classes;
# (D) each of the 24 cells lies in exactly one piece (H0 + t or HI0 + t, t in fcc). (A)-(D) give the tiling: the pieces' interiors
# are disjoint and their closures cover R^3 (every point is in the closure of a cell).
import itertools
from fractions import Fraction as Fr
F = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
T = [(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)]
H0 = [T[0]] + [tuple(Fr(2, 3) * T[c][i] + Fr(1, 3) * T[d][i] for i in range(3)) for c in (1, 2, 3) for d in range(4) if d != c]
HI0 = [tuple(4 - v for v in p) for p in H0]
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def halfspaces(V):
    """supporting planes n.x <= c with n among +-F (the only candidates; the check below proves they bound V exactly)"""
    hs = []
    for n in F + [tuple(-v for v in f) for f in F]:
        c = max(dot(n, v) for v in V)
        if sum(1 for v in V if dot(n, v) == c) >= 3: hs.append((n, c))
    return hs
HS = {0: halfspaces(H0), 1: halfspaces(HI0)}
okA = all(c % 2 == 0 for k in HS for n, c in HS[k]) and len(HS[0]) == 7 and len(HS[1]) == 7
# the 7 planes really are the 7 faces: every vertex satisfies all, and each plane holds >= 3 vertices (checked above); count 7 = faces
inside = lambda x, k, t: all(dot(n, tuple(xi - ti for xi, ti in zip(x, t))) < c for n, c in HS[k])
def rep(L):
    """an exact point of the open cell of L: f_i = 2L_i + 1 + e_i with sum f = 0"""
    a, b, c, d = L; s = a + b + c + d                       # need sum of (2L_i + 1 + e_i) = 0 -> sum e = -(2s + 4)
    e = Fr(-(2 * s + 4), 4); fs = [2 * Li + 1 + e for Li in L]
    assert all(2 * Li < fi < 2 * Li + 2 for Li, fi in zip(L, fs)), (L, fs)
    f1, f2, f3, _ = fs                                       # invert x+y+z=f1, x-y-z=f2, -x+y-z=f3
    x = (f1 + f2) / 2; y = (f1 + f3) / 2; z = -(f2 + f3) / 2
    assert [dot(r, (x, y, z)) for r in F] == fs
    return (x, y, z)
classes = [(a, b, c, d) for b, c, d in itertools.product((0, 1), repeat=3) for s in (-3, -2, -1) for a in [s - b - c - d]]
assert len(classes) == 24
fcc = [t for t in itertools.product(range(-8, 9, 2), repeat=3) if sum(t) % 4 == 0]
okD = True; table = {}
for L in classes:
    x = rep(L); hits = [(k, t) for k in (0, 1) for t in fcc if inside(x, k, t)]
    table[L] = hits
    okD &= len(hits) == 1
# (B) emptiness for other sums: no point of such a cell exists since sum f = 0 forces sum of labels in {-3,-2,-1} (open intervals)
# (C) the shifts: F . t / 2 for the three fcc generators
gens = [(2, 2, 0), (2, 0, 2), (0, 2, 2)]
shifts = [tuple(dot(f, g) // 2 for f in F) for g in gens]
okC = sorted(shifts) == sorted([(2, 0, 0, -2), (2, 0, -2, 0), (2, -2, 0, 0)])
n0 = sum(1 for L in classes if table[L] and table[L][0][0] == 0); n1 = 24 - n0
print(f"(A) faces on even planes of the four families: {okA}; (C) label shifts: {okC}; (D) 24 cells each in exactly one piece: {okD}")
print(f"cells per fundamental domain: {n0} in H0-copies, {n1} in HI0-copies")
print("FINAL ok (finite exact table: the tiling holds)" if okA and okC and okD else "FINAL FAIL")
