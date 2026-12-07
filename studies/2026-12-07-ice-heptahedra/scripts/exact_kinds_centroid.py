# Exact kinds with the CENTROID split (foot split withdrawn: foot_check.py). Otherwise as exact_kinds.py.
# Exact heptahedron kinds (corner matching, apex fixed) for all ice stackings (DICTO 7 Dec 2026, paper preparation). With Claude (Anthropic). Built on exact_cells.py.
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

CELLS = {}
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
    CELLS[t] = (C, fs, Cf)
    print(f'cell {t}: {len(C)} corners, {len(sizes)} faces {sizes}; all corners exactly inside every bisector: {inside}; volume {vol} = {float(vol):.9f}')
    ok &= inside; res[t] = (len(C), sizes, vol)

# exact heptahedra: foot-point split of every face; kinds by sorted exact squared edge lengths; keyed marks as ice_kinds_keyed.py
def sq(u, v): return sp.nsimplify(sp.radsimp(sp.expand((u - v).dot(u - v))))
U0, U1 = set(), set(); okk = True
for t, (C, fs, Cf) in sorted(CELLS.items()):
    X0 = sp.zeros(3, 1); kinds = set(); kk = set()
    for eq, f in fs.items():
        f = list(f); n = np.array(eq[:3]); cc_ = Cf[f].mean(0); u = Cf[f[0]] - cc_; u /= np.linalg.norm(u); w = np.cross(n, u)
        f = sorted(f, key=lambda i: np.arctan2((Cf[i] - cc_) @ w, (Cf[i] - cc_) @ u)); Ce = [C[i] for i in f]
        ne = (Ce[1] - Ce[0]).cross(Ce[2] - Ce[0]); ne = ne / sp.sqrt(ne.dot(ne)); foot = sp.simplify(sum(Ce, sp.zeros(3, 1)) / len(Ce))
        slanted = len(f) == 6 and abs(abs(float(ne[2])) - 1) > 1e-6
        if slanted:
            best = max(range(6), key=lambda s_: sum(abs(float(Ce[(s_ + q) % 6][2])) for q in range(3))); far = {(best + q) % 6 for q in range(3)}
        for k in range(len(f)):
            T = [X0, foot, Ce[k], Ce[(k + 1) % len(f)]]
            if sp.simplify(sp.Matrix.hstack(T[1] - T[0], T[2] - T[0], T[3] - T[0]).det()) == 0: continue
            D = {(i, j): sq(T[i], T[j]) for i in range(4) for j in range(4) if i != j}
            cands = []
            for p in itertools.permutations((1, 2, 3)):
                o = (0,) + p; cands.append(tuple(float(D[(o[i], o[j])]) for i in range(4) for j in range(i + 1, 4)))
            sig = tuple(round(x, 12) for x in min(cands))      # apex (the kept corner, the atom) fixed; other corners matched
            mark = ''
            if slanted:
                ends = {k, (k + 1) % len(f)}
                mark = ('B' + t[0]) if ends <= far else (('S' + t[1]) if not (ends & far) else ('B' + t[0] + 'S' + t[1]))
            kinds.add(sig); kk.add((sig, mark))
    U0 |= kinds; U1 |= kk
    print(f'exact cell {t}: {len(kinds)} shapes, {len(kk)} keyed kinds')
print(f'EXACT, all ice stackings: {len(U0)} heptahedron shapes; {len(U1)} keyed kinds')

print("FINAL ok" if len(U0) == 8 and len(U1) == 16 else "FINAL: exact centroid counts differ from the float 8 / 16 (see above)")
