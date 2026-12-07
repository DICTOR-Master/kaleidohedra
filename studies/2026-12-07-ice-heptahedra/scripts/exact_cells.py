# Step 1 (DICTO 7 Dec 2026, "1234 in order"): the 4 oxygen cells of ice stacking, EXACT. With Claude (Anthropic). sympy.
# Atoms exact (a = 1, c = sqrt(8/3), column pair 3c/8 apart, layers c/2 apart, positions A, B, C). For a representative atom of each
# type (own letter, next letter on its bonded side) in the word below, faces found in floats, every corner solved exactly from three
# independent bisector planes and checked exactly inside ALL bisectors; exact volume; face sizes.
import itertools, numpy as np, sympy as sp
from scipy.spatial import HalfspaceIntersection, ConvexHull
r3 = sp.sqrt(3); c = sp.sqrt(sp.Rational(8, 3)); a1 = sp.Matrix([1, 0, 0]); a2 = sp.Matrix([sp.Rational(1, 2), r3 / 2, 0])
POS = {'A': sp.zeros(3, 1), 'B': (a1 + a2) / 3, 'C': 2 * (a1 + a2) / 3}
word = list('ABCABACBCBAB')                      # contains c and h layers and both mixed contexts
hc = lambda j: 'h' if word[j - 1] == word[j + 1] else 'c'
def atom(i, k, m, n): return POS[word[i]] + m * a1 + n * a2 + sp.Matrix([0, 0, i * c / 2 + k * sp.Rational(3, 8) * c])
def ctype(i, k): return hc(i) + hc(i - 1 if k == 0 else i + 1)
want = {}
for i in range(2, len(word) - 2):
    for k in (0, 1):
        want.setdefault(ctype(i, k), (i, k))
assert len(want) == 4, want
res = {}; ok = True
for t, (i, k) in sorted(want.items()):
    X = atom(i, k, 0, 0)
    nb = [atom(i2, k2, m, n) - X for i2 in range(max(0, i - 3), min(len(word), i + 4)) for k2 in (0, 1) for m in range(-3, 4) for n in range(-3, 4)]
    nb = [v for v in nb if 0 < float(v.norm()) < 2.2]
    Nf = np.array([[float(x) for x in v] for v in nb]); df = (Nf * Nf).sum(1) / 2
    V = HalfspaceIntersection(np.c_[Nf, -df], np.zeros(3)).intersections
    act = sorted({q for v in V for q in range(len(nb)) if abs(Nf[q] @ v - df[q]) < 1e-7})
    C = []
    for v in V:
        on = [q for q in act if abs(Nf[q] @ v - df[q]) < 1e-7]
        tri = next(list(s) for s in itertools.combinations(on, 3) if abs(np.linalg.det(Nf[list(s)])) > 1e-6)
        M = sp.Matrix.vstack(*[nb[q].T for q in tri]); rhs = sp.Matrix([nb[q].dot(nb[q]) / 2 for q in tri])
        x = sp.simplify(M.LUsolve(rhs))
        if not any(sp.simplify((x - y).norm()) == 0 for y in C): C.append(x)
    inside = all(sp.simplify(v.dot(x) - v.dot(v) / 2) <= 0 for x in C for v in nb)
    Cf = np.array([[float(z) for z in x] for x in C]); H = ConvexHull(Cf)
    fs = {}
    for eq, s in zip(np.round(H.equations, 7), H.simplices): fs.setdefault(tuple(eq), set()).update(s)
    vol = sp.nsimplify(0)
    for s in H.simplices:
        vol += abs(sp.Matrix.hstack(C[s[0]], C[s[1]], C[s[2]]).det()) / 6
    vol = sp.radsimp(sp.simplify(vol)); sizes = sorted(len(f) for f in fs.values())
    print(f'cell {t}: {len(C)} corners, {len(sizes)} faces {sizes}; all corners exactly inside every bisector: {inside}; volume {vol} = {float(vol):.9f}')
    ok &= inside; res[t] = (len(C), sizes, vol)
same_vol = sp.simplify(res['cc'][2] - res['hh'][2]) == 0 and sp.simplify(res['ch'][2] + res['hc'][2] - 2 * res['cc'][2]) == 0
print('pure cells equal and the two mixed cells together equal two pure cells (they always occur in pairs):', same_vol)
print('FINAL ok' if ok and same_vol else 'FINAL FAIL')
