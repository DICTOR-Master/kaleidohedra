# Zero lines of G for the 108 carrying pairs, from the Lean literals (CuspForms th_j, CuspContent T_j, CuspPairs herm).
# Exact (Fractions). Per pair: per-entry Hermitian fits of T_j, T_i in (A, A'); G(P) as a binary form; its rational
# zero lines; on each line the reduced linear test (u = N(A), w = t): X_k = a_k u + b_k w, Z_k = a'_k N0 w + b'_k u.
import re, glob, sys, json, math, itertools
from fractions import Fraction as F
src = sys.argv[1]
txt = "".join(open(f).read() for f in sorted(glob.glob(src + "/CuspForms[1-4].lean")))
TH = {int(j): ((int(a), int(b)), (int(c), int(d))) for j, a, b, c, d in re.findall(
    r"theorem th(\d+) \(x y : ZPhi\) : thC W\d+ \(planeV x y\) = ⟨(-?\d+), (-?\d+)⟩ \* x \+ ⟨(-?\d+), (-?\d+)⟩ \* y", txt)}
txt = "".join(open(f).read() for f in sorted(glob.glob(src + "/CuspContent[1-4].lean")))
mons = ["a ^ 2", "b ^ 2", "c ^ 2", "d ^ 2", "a * b", "a * c", "a * d", "b * c", "b * d", "c * d"]
T = {}
for j, body in re.findall(r"theorem T(\d+) \(a b c d : ℤ\) : TC W\d+ \(planeV ⟨a, b⟩ ⟨c, d⟩\) = \((.*?)\) := by", txt, re.S):
    comps = body.split(", (0)*")  # not used
    parts = re.split(r",\s*(?=\(-?\d+\) \* a \^ 2)", body)
    assert len(parts) == 3, j
    T[int(j)] = [[int(re.search(r"\((-?\d+)\) \* " + re.escape(m) + r"(?![\w^])", p).group(1)) for m in mons] for p in parts]
txt = "".join(open(f).read() for f in sorted(glob.glob(src + "/CuspPairs[1-4].lean")))
HP = {}
for j, i, s, D, e, m0, m1 in re.findall(r"theorem herm_(\d+)_(\d+)([ab]) \(x y : ZPhi\) :\s*\n\s*(-?\d+) \* HC W\d+ \(planeV x y\) = (-?\d+) \* QuadraticAlgebra\.norm .*?\n\s*trace \(⟨(-?\d+), (-?\d+)⟩", txt):
    HP.setdefault((int(j), int(i)), {})[s] = (int(D), int(e), int(m0), int(m1))
print("cones:", len(TH), len(T), "pairs:", len(HP))
def km(x, y): return (x[0]*y[0]+x[1]*y[1], x[0]*y[1]+x[1]*y[0]+x[1]*y[1])
def ka(x, y): return (x[0]+y[0], x[1]+y[1])
def kc(x): return (x[0]+x[1], -x[1])
def kn(x): return x[0]*x[0]+x[0]*x[1]-x[1]*x[1]
def ktr(x): return 2*x[0]+x[1]
# polynomials in a,b,c,d as dicts over the 10 monomials: evaluate via symbolic approach with vectors
def lin(j):  # A as (re, im) each a linear form in (a,b,c,d): coefficient vectors
    (p, q), (r, s) = TH[j]
    # x = a + b phi, y = c + d phi ; (p + q phi)(a + b phi) = (pa + q b) + (pb + qa + qb) phi
    re_ = [p, q, r, s]; im_ = [q, p + q, s, r + s]
    return re_, im_
idx = {(0,0):0,(1,1):1,(2,2):2,(3,3):3,(0,1):4,(0,2):5,(0,3):6,(1,2):7,(1,3):8,(2,3):9}
def qmul(u, v):
    out = [F(0)]*10
    for s in range(4):
        for t in range(4):
            k = idx[(min(s,t), max(s,t))]; out[k] += F(u[s]*v[t])
    return out
def qadd(*ps): return [sum(x) for x in zip(*ps)]
def qsc(c, p): return [c*x for x in p]
def normq(j):
    r, m = lin(j); return qadd(qmul(r, r), qmul(r, m), qsc(-1, qmul(m, m)))
def conjmul(j, i):  # conj(A_j) * A_i as (re, im) quadratic polys
    r1, m1 = lin(j); r2, m2 = lin(i)
    cr = [x + y for x, y in zip(r1, m1)]; cm = [-y for y in m1]   # conj = (r+m, -m)
    re_ = qadd(qmul(cr, r2), qmul(cm, m2)); im_ = qadd(qmul(cr, m2), qmul(cm, r2), qmul(cm, m2))
    return re_, im_
def trq(c, P):  # Tr(c * P) for c in K, P=(re,im) polys: c*P = (c0 P0 + c1 P1, c0 P1 + c1 P0 + c1 P1); Tr = 2re + im
    return qadd(qsc(2*c[0] + c[1], P[0]), qsc(c[0] + 3*c[1], P[1]))
def solve(A, b):
    n = len(A[0]); M = [row[:] + [bb] for row, bb in zip(A, b)]; piv = []; r = 0
    for c in range(n):
        p = next((k for k in range(r, len(M)) if M[k][c] != 0), None)
        if p is None: continue
        M[r], M[p] = M[p], M[r]
        M[r] = [x / M[r][c] for x in M[r]]
        for k in range(len(M)):
            if k != r and M[k][c] != 0: f = M[k][c]; M[k] = [x - f*y for x, y in zip(M[k], M[r])]
        piv.append(c); r += 1
    if any(all(x == 0 for x in row[:n]) and row[n] != 0 for row in M): return None
    sol = [F(0)]*n
    for k, c in enumerate(piv): sol[c] = M[k][n]
    return sol
def fit_entry(poly, own, other):
    # poly = e N(A_own) + z N(A_other) + m0 Tr(conj(A_own) A_other) + m1 Tr(phi conj(A_own) A_other)
    P = conjmul(own, other)
    basis = [normq(own), normq(other), trq((1, 0), P), trq((0, 1), P)]
    A = [[basis[b][k] for b in range(4)] for k in range(10)]
    return solve(A, [F(x) for x in poly])
res = {"kinds": {}, "bad": []}; out = []
def lines_of(g):   # g = (A, B, C): A p0^2 + B p0 p1 + C p1^2 ; rational zero lines as primitive integer (p0, p1)
    A, B, C = g; d = B*B - 4*A*C
    if d < 0: return "none", []
    sq = math.isqrt(d.numerator * d.denominator)
    if F(sq*sq, d.denominator**2) != d: return "q", []
    sqd = F(sq, d.denominator)
    dirs = set()
    if A != 0:
        for s in ([sqd, -sqd] if d != 0 else [0]):
            r = (-B + s) / (2*A)   # p0/p1 = r
            n, m = r.numerator, r.denominator; dirs.add((n, m))
    else:
        dirs.add((1, 0))
        if B != 0: r = -C / B; dirs.add((r.numerator, r.denominator))
    dirs = set(tuple(x // math.gcd(*x) for x in [dd]) [0] if False else (dd[0]//math.gcd(*dd), dd[1]//math.gcd(*dd)) for dd in dirs)
    return ("split" if d != 0 else "norm"), sorted(dirs)
def feasible(forms):
    # forms: list of (cu, cw) linear forms in (u, w); groups: first 3, last 3; feasible if some (u, w) makes each group strictly one-signed
    rays = []
    for cu, cw in forms:
        if cu == 0 and cw == 0: continue
        rays.append(math.atan2(cu, -cw)); rays.append(math.atan2(-cu, cw))  # zero directions (approx, for ordering only)
    # exact test: candidate directions = sums of adjacent exact zero directions; use exact rational directions
    zd = set()
    for cu, cw in forms:
        if (cu, cw) != (0, 0): zd.add((-cw, cu)); zd.add((cw, -cu))
    zd = sorted(zd, key=lambda p: math.atan2(p[1], p[0]))
    cands = [(p[0]/ (abs(p[0])+abs(p[1])) + q[0]/(abs(q[0])+abs(q[1])), p[1]/(abs(p[0])+abs(p[1])) + q[1]/(abs(q[0])+abs(q[1]))) for p, q in zip(zd, zd[1:] + zd[:1])]
    if not zd: cands = [(F(1), F(0))]
    for u, w in cands:
        vals = [cu*u + cw*w for cu, cw in forms]
        g1, g2 = vals[:3], vals[3:]
        if (all(x > 0 for x in g1) or all(x < 0 for x in g1)) and (all(x > 0 for x in g2) or all(x < 0 for x in g2)): return True
    return False
from collections import Counter
kinds = Counter()
for (j, i), h in sorted(HP.items()):
    D, e1, m0, m1 = h["a"]; D2, e2, n0, n1 = h["b"]
    fj = [fit_entry(T[j][k], j, i) for k in range(3)]; fi = [fit_entry(T[i][k], i, j) for k in range(3)]
    if any(f is None for f in fj + fi) or any(f[1] != 0 for f in fj + fi): res["bad"].append((j, i)); continue
    # G(P) = e1 e2 N(P) - Tr(mu P) Tr(mu'* P), P = p0 + p1 phi
    mu = (m0, m1); mus = kc((n0, n1))
    t1 = (2*mu[0] + mu[1], mu[0] + 3*mu[1]); t2 = (2*mus[0] + mus[1], mus[0] + 3*mus[1])   # Tr(c P) = t . (p0, p1)
    g = (F(e1*e2 - t1[0]*t2[0]), F(e1*e2 - t1[0]*t2[1] - t1[1]*t2[0]), F(-e1*e2 - t1[1]*t2[1]))
    kind, dirs = lines_of(g)
    rows = []
    for P0 in dirs:
        N0 = kn(P0); P0c = kc(P0)
        Xs = [(f[0], 2*(f[2]*P0[0] + f[3]*km((0,1),P0)[0]) + (f[2]*P0[1] + f[3]*km((0,1),P0)[1])) for f in fj]
        # careful: Tr(mu_k P0) with mu_k = f2 + f3 phi
        Xs = [(f[0], ktr(km((f[2], f[3]), P0))) for f in fj]
        Zs = [(f[3-3] * 0 + ktr(km((f[2], f[3]), P0c)), f[0]*N0) for f in fi]   # Z_k = b'_k u + a'_k N0 w
        rows.append({"P0": P0, "N0": N0, "X": [[str(a), str(b)] for a, b in Xs], "Z": [[str(a), str(b)] for a, b in Zs], "feasible": feasible(Xs + Zs)})
    kinds[(kind, len(dirs), sum(r["feasible"] for r in rows))] += 1
    out.append({"j": j, "i": i, "G": [str(x) for x in g], "kind": kind, "fj": [[str(x) for x in f] for f in fj], "fi": [[str(x) for x in f] for f in fi], "lines": rows})
print("fit failures / N(other) terms:", res["bad"])
print("kinds (kind, lines, feasible lines):", dict(kinds))
json.dump(out, open("zl_data.json", "w"))
