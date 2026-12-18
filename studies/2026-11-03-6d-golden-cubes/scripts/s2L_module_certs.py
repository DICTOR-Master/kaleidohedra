"""Theorem 2 certificates for Lean (claims sweep, 18 Dec 2026). For each golden cut of D, I, T, O: corners encoded in Z^6
(each coordinate a + b*phi, scaled by one common integer), a Z-basis B of the corner module (Hermite normal form), integer
matrices C (corners from B), E (B from corners), an integer A with B*A = d*I (d != 0: B independent, rank 6), D with
phi^k B = D B for the smallest k, and for every j < k a witness (row i, w, m) with m | w.b for all b in B but not m | w.phi^j b_i.
For the cubes (coordinate a + b*t): the encodings of the corners (signed permutations of (1, 1, t)), B, C, E, A.
Every certificate is also checked here in exact integer arithmetic; Lean checks them again by kernel computation.
usage (compute-host): python3 s2L_module_certs.py -> ../data/s2L-module-certs.json, ../data/GoldenModulesData.lean
"""
from sixd_lib import *          # noqa
import sympy as sp
from sympy.matrices.normalforms import hermite_normal_form
from math import lcm

def enc5(x):                     # x in Q(sqrt5): a + c sqrt5 = (a - c) + 2c phi
    a, b, c, d = x.v; assert b == 0 and d == 0; return [a - c, 2 * c]

def phimap(v):                   # (a + b phi) phi = b + (a + b) phi
    o = []
    for q in range(0, len(v), 2): a, b = v[q], v[q + 1]; o += [b, a + b]
    return o

def phipow(v, k):
    for _ in range(k): v = phimap(v)
    return v

def certs(Pint, infl_max=6, golden=True):
    M = sp.Matrix(Pint).T                                    # columns = corners
    H = hermite_normal_form(M)                               # columns = basis of the column span
    assert H.shape[1] == 6, H.shape
    B = sp.Matrix(H.T)                                       # rows = basis
    Binv = B.inv()
    C = sp.Matrix(Pint) * Binv; assert all(x.is_integer for x in C)
    E = sp.Matrix(Pint).T.pinv() if False else None
    # E: express each basis row as an integer combination of corners (solve over Z by HNF transform)
    _, U = None, None
    Ms = sp.Matrix(Pint)                                     # rows = corners
    # greedy: B rows are in the row span over Z; find integer combination via Smith-like elimination using sympy's
    # diophantine solve on the transpose system
    from sympy.matrices.normalforms import smith_normal_decomp
    Sn, Lm, Rm = smith_normal_decomp(Ms.T)                   # Lm * Ms.T * Rm = Sn
    Erows = []
    for r in range(6):
        b = B.row(r).T                                       # solve Ms.T x = b over Z
        y = Lm * b; z = sp.zeros(Ms.shape[0], 1)
        for q in range(6):
            assert y[q] % Sn[q, q] == 0; z[q] = y[q] // Sn[q, q]
        x = Rm * z; assert Ms.T * x == b; Erows.append([int(t) for t in x])
    d = int(B.det()); A = (B.adjugate()); assert B * A == d * sp.eye(6)
    out = {'P': Pint, 'B': [[int(t) for t in B.row(r)] for r in range(6)], 'C': [[int(t) for t in C.row(r)] for r in range(C.shape[0])],
           'E': Erows, 'A': [[int(t) for t in A.row(r)] for r in range(6)], 'd': d}
    if not golden: return out
    k = None
    for kk in range(1, infl_max + 1):
        coeff = [sp.Matrix([phipow([int(t) for t in B.row(r)], kk)]) * Binv for r in range(6)]
        if all(all(x.is_integer for x in c) for c in coeff): k = kk; out['D'] = [[int(x) for x in c] for c in coeff]; break
        # witness: a row i and coordinate j with non-integer coefficient; w = column j of A, m = |d|
        for i, c in enumerate(coeff):
            j = next((j for j in range(6) if not c[j].is_integer), None)
            if j is not None:
                w = [int(A[q, j]) for q in range(6)]; m = abs(d)
                bi = phipow([int(t) for t in B.row(i)], kk)
                assert all(sum(a * b for a, b in zip(w, [int(t) for t in B.row(r)])) % m == 0 for r in range(6))
                assert sum(a * b for a, b in zip(w, bi)) % m != 0
                out.setdefault('noninc', []).append({'j': kk, 'i': i, 'w': w, 'm': m}); break
    out['k'] = k
    return out

res = {}
for name, (V, n) in platonic().items():
    if name == 'cube': continue
    for lab, x in zip(('greater', 'lesser'), x_golden(n)):
        P = cut_solid(V, x)
        rows = [sum((enc5(c) for c in p), []) for p in P]
        den = 1
        for r in rows:
            for t in r: den = lcm(den, t.denominator)
        Pint = [[int(t * den) for t in r] for r in rows]
        c = certs(Pint); c['scale'] = den; c['corners'] = len(P)
        res[f'{lab}_{name}'] = c
        check(f'{lab} golden cut {name}: {len(P)} corners, rank 6 (d = {c["d"]}), smallest golden inflation phi^{c["k"]}, '
              f'{len(c.get("noninc", []))} smaller powers excluded', c['k'] is not None and len(c.get('noninc', [])) == c['k'] - 1)
# cubes: corners = signed permutations of (1, 1, t); coordinate a + b t encoded (a, b)
import itertools
cube = set()
for perm in set(itertools.permutations([(1, 0), (1, 0), (0, 1)])):
    for s in itertools.product((1, -1), repeat=3):
        cube.add(tuple(e * si for (pair, si) in zip(perm, s) for e in pair))
Pc = [list(p) for p in sorted(cube)]
c = certs(Pc, golden=False); c['corners'] = len(Pc); res['cut_cube'] = c
check(f'Golden Cut Cubes: {len(Pc)} corners, corner module of rank 6 in (Z + Zt)^3 (d = {c["d"]})', len(Pc) == 24)
dump('s2L-module-certs.json', res)

L = lambda M: '[' + ', '.join('[' + ', '.join(str(t) for t in r) + ']' for r in M) + ']'
with open(os.path.join(DATA, 'GoldenModulesData.lean'), 'w') as f:
    f.write('-- generated by s2L_module_certs.py (study 2026-11-03-6d-golden-cubes); do not edit\n')
    for key, c in [(k_, v_) for k_, v_ in res.items() if isinstance(v_, dict) and "P" in v_]:
        f.write(f'\n-- {key}: {c["corners"]} corners' + (f', golden inflation phi^{c["k"]}' if 'k' in c else '') + '\n')
        for nm in ['P', 'B', 'C', 'E', 'A'] + (['D'] if 'D' in c else []):
            f.write(f'def {key}_{nm} : List (List ℤ) := {L(c[nm])}\n')
        f.write(f'def {key}_d : ℤ := {c["d"]}\n')
        if 'k' in c:
            f.write(f'def {key}_k : ℕ := {c["k"]}\n')
            f.write(f'def {key}_noninc : List (ℕ × ℕ × List ℤ × ℤ) := [' + ', '.join(f'({w["j"]}, {w["i"]}, [{", ".join(map(str, w["w"]))}], {w["m"]})' for w in c.get('noninc', [])) + ']\n')
