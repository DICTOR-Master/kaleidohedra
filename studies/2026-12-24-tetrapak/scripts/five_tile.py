"""Does the five-tetrapak solid tile space when the face-to-face condition is dropped?

Search: periodic tilings by copies of `five` placed along the tetrapak tiling (each copy a union of five cells of the
tiling; copies may meet in part-faces).  For each period lattice (a sublattice of the tiling's translations, index n)
the cells of one period must be covered exactly once by placements (exact cover, SAT).  Output: the first tiling found
(placements as signed permutation + translation) or, per index, UNSAT.
"""
import sys, itertools as it, json, time
from fractions import Fraction as Fr
from pysat.solvers import Cadical153
from pysat.card import CardEnc, EncType

BASE = ((0, 0, 0), (0, 0, 2), (1, -1, 1), (1, 1, 1))
FIVE = [[(0, 0, 0), (0, 0, 2), (1, -1, 1), (1, 1, 1)], [(0, 0, 0), (1, -1, -1), (1, -1, 1), (2, 0, 0)],
        [(0, 0, 0), (1, -1, -1), (1, 1, -1), (2, 0, 0)], [(0, 0, 0), (1, -1, 1), (1, 1, 1), (2, 0, 0)],
        [(0, 0, 0), (1, 1, -1), (1, 1, 1), (2, 0, 0)]]
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def reflect(v, a, b, c):
    n = cross(sub(b, a), sub(c, a)); q, r = divmod(2 * dot(n, sub(v, a)), dot(n, n)); assert r == 0
    return sub(v, tuple(q * x for x in n))
def neighbours(cell):
    for v in cell:
        o = [w for w in cell if w != v]
        yield tuple(sorted(o + [reflect(v, *o)]))
OH = [(p, s) for p in it.permutations(range(3)) for s in it.product((1, -1), repeat=3)]
def act(g, v): p, s = g; return tuple(s[i] * v[p[i]] for i in range(3))

# the tiling near the origin
R = 9
cells = {tuple(sorted(BASE))}; todo = [tuple(sorted(BASE))]
while todo:
    c = todo.pop()
    for d in neighbours(c):
        if d not in cells and all(abs(x) <= R for v in d for x in v):
            cells.add(d); todo.append(d)
inner = [c for c in cells if all(abs(x) <= R - 4 for v in c for x in v)]
def is_trans(t): return all(tuple(sorted(add(v, t) for v in c)) in cells for c in inner)
T = [t for t in it.product(range(-2, 3), repeat=3) if t != (0, 0, 0) and is_trans(t)]
print("translations found (|t|<=2):", sorted(T, key=lambda t: dot(t, t))[:12], file=sys.stderr)
# a basis of the translation lattice: try the BCC basis
cand = [(2, 0, 0), (0, 2, 0), (0, 0, 2), (1, 1, 1)]
print("BCC (1,1,1) a symmetry:", is_trans((1, 1, 1)), " (2,0,0):", is_trans((2, 0, 0)), file=sys.stderr)
TB = [(2, 0, 0), (0, 2, 0), (1, 1, 1)] if is_trans((1, 1, 1)) else [(2, 0, 0), (0, 2, 0), (0, 0, 2)]
# symmetries g in OH that map the tiling to itself up to a translation
def is_sym(g):
    gb = tuple(sorted(act(g, v) for v in BASE))
    for d in cells:
        for w in d:
            t = sub(w, gb[0])
            if tuple(sorted(add(v, t) for v in gb)) == d and all(
                    tuple(sorted(add(act(g, v), t) for v in c)) in cells for c in inner):
                return t
    return None
SYM = [(g, is_sym(g)) for g in OH]; SYM = [(g, t) for g, t in SYM if t is not None]
print("point symmetries of the tiling:", len(SYM), file=sys.stderr)

def hnf(n):
    for a in range(1, n + 1):
        if n % a: continue
        for d in range(1, n // a + 1):
            if (n // a) % d: continue
            f = n // (a * d)
            for b in range(d):
                for c in range(f):
                    for e in range(f):
                        yield ((a, 0, 0), (b, d, 0), (c, e, f))

def solve(P):
    """P: period lattice rows (integer vectors).  Exact cover of the cells of one period."""
    import numpy as np
    M = np.array(P, dtype=object)
    det = int(round(abs(float(np.linalg.det(np.array(P, float))))))
    Minv = [[Fr(int(x)) for x in row] for row in P]
    # inverse by fractions
    from sympy import Matrix
    Mi = Matrix(P).inv()
    def red(v):
        c = [sum(Fr(int(v[k]) * Mi[k, j].p, Mi[k, j].q) for k in range(3)) for j in range(3)]
        c = [x - (x.numerator // x.denominator) for x in c]
        return tuple(sum(c[j] * P[j][i] for j in range(3)) for i in range(3))
    def key(cell):
        # a cell up to the period lattice: its corner differences and one corner reduced (canonical choice)
        return min((red(v), tuple(sorted(sub(w, v) for w in cell))) for v in cell)
    torus = {}
    for c in cells:
        torus.setdefault(key(c), c)
    ncell = len(torus)
    if ncell % 5: return ("skip", ncell)
    idx = {k: i for i, k in enumerate(torus)}
    pl = {}
    for g, tg in SYM:
        img = [tuple(sorted(act(g, v) for v in c)) for c in FIVE]
        for k, d in torus.items():
            for w in d:
                t = sub(w, img[0][0])
                if tuple(sorted(add(v, t) for v in img[0])) != d: continue
                ks = [key([add(v, t) for v in c]) for c in img]
                if all(kk in idx for kk in ks) and len(set(ks)) == 5:
                    pl.setdefault(frozenset(idx[kk] for kk in ks), (g, t))
    pls = list(pl.items())
    cov = [[] for _ in range(ncell)]
    for j, (s, _) in enumerate(pls):
        for i in s: cov[i].append(j + 1)
    if any(not c for c in cov): return ("UNSAT-trivial", ncell, len(pls))
    S = Cadical153(); top = len(pls)
    for c in cov:
        enc = CardEnc.equals(lits=c, bound=1, top_id=top, encoding=EncType.seqcounter)
        top = max(top, enc.nv)
        for cl in enc.clauses: S.add_clause(cl)
    if S.solve():
        m = set(x for x in S.get_model() if x > 0)
        sol = [pls[j - 1][1] for j in range(1, len(pls) + 1) if j in m]
        return ("SAT", ncell, len(pls), sol)
    return ("UNSAT", ncell, len(pls))

NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 10
t0 = time.time()
for n in range(5, NMAX + 1, 5):
    res = {}
    for H in hnf(n):
        P = [tuple(sum(H[r][k] * TB[k][i] for k in range(3)) for i in range(3)) for r in range(3)]
        r = solve(P)
        if r is None: res.setdefault("too small", 0); res["too small"] += 1; continue
        if r[0] == "SAT":
            print("SAT at index", n, "period", P, "cells", r[1], "placements", r[2], file=sys.stderr)
            print(json.dumps({"period": P, "placements": [[list(g[0]), list(g[1]), list(t)] for g, t in r[3]]}))
            print("FINAL found", file=sys.stderr); sys.exit(0)
        res.setdefault(r[0], 0); res[r[0]] += 1
    print(f"index {n}: {res}  t={time.time()-t0:.0f}s", file=sys.stderr, flush=True)
print("FINAL none up to index", NMAX, file=sys.stderr)
