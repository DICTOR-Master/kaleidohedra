# DICTO · dictospheres.com — exact checks for the heptahedral sphere (sympy; numbers in Q(sqrt5) and square roots of them).
# Pieces in one orbit of I_h are congruent by symmetry (the construction commutes with I_h). Here, for f = 1..4, every claim that goes
# beyond symmetry is decided exactly on one representative per orbit: (1) two face orbits give one kind of heptahedron iff some ordering
# makes the Gram matrices of the cone vectors (cosines of the arcs between the corners) EQUAL; distinct kinds: for every ordering some
# entry differs, proved nonzero by its minimal polynomial (not x); (2) chirality: achiral iff a transposition keeps the Gram matrix
# (#126 test), decided the same way; (3) fillers: stars or pit pieces of different vertex orbits are not congruent (different degree, or
# different sums of squared distances between their corners, nonzero exactly); (4) f = 1 and 2: in/circumradius in closed form for both
# fills, and f = 1: the body fills its hull (the truncated icosahedron) to an exact share. Kind and chirality results must equal
# sphere.py's (float at 50 digits) for the FINAL ok. With Claude (Anthropic).
import json, os, itertools
import numpy as np
import sympy as sp
from common import *

x = sp.Symbol('x'); r5 = sp.sqrt(5); ph = (1 + r5) / 2
IV = [sp.Matrix([sp.S(w[(k - c) % 3]) for k in range(3)]) for c in range(3) for w in [(0, s, t * ph) for s in (1, -1) for t in (1, -1)]]
_, FI = icosa(); G = group()
res = json.load(open(os.path.join(STUDY, 'logs', 'sphere_results.json')))
def zero(e):
    e = sp.nsimplify(e) if e.is_Rational else e
    return sp.minimal_polynomial(e, x) == x
def exv(b, f):
    fa, i, j, k = b; A, B, C = (IV[q] for q in FI[fa]); return (i * A + j * B + k * C) / f      # before the push to the sphere
def cosg(v, w): return sp.radsimp((v.dot(w)) / sp.sqrt(sp.expand(v.dot(v) * w.dot(w))))
ok = True
for f in (1, 2, 3, 4):
    P, T, bary, R = geodesic(f); Pf = np.array([fl(p) for p in P])
    flab, freps, fstab = orbits(G, Pf, T)
    keys = [hepta_key(*(P[i] for i in T[r])) for r in freps]
    E = [[exv(bary[i], f) for i in T[r]] for r in freps]
    M = [[[sp.expand(cosg(e[p], e[q])) for q in range(3)] for p in range(3)] for e in E]
    # (1) kinds
    n = len(freps); same = {}
    for a, b in itertools.combinations(range(n), 2):
        eq = None
        for o in itertools.permutations(range(3)):
            if all(zero(M[a][o[p]][o[q]] - M[b][p][q]) for p in range(3) for q in range(p, 3)): eq = True; break
        same[a, b] = bool(eq)
    par = list(range(n))
    for (a, b), s in same.items():
        if s: par[b] = par[a] if par[a] < par[b] else par[b]
    kinds = len(set(par)); fl_kinds = len(res[str(f)]['hepta_kinds'])
    # (2) chirality per orbit
    chi = []
    for a in range(n):
        ach = any(all(zero(M[a][s[p]][s[q]] - M[a][p][q]) for p in range(3) for q in range(3)) for s in ([1, 0, 2], [2, 1, 0], [0, 2, 1]))
        chi.append(ach)
    fl_chi = sorted(k['achiral'] for k in res[str(f)]['hepta_kinds'])
    ex_chi = sorted(chi[min(b for b in range(n) if par[b] == p)] for p in sorted(set(par)))
    merged = [sorted(b for b in range(n) if par[b] == p) for p in sorted(set(par))]
    print(f'f = {f}: {n} face orbits -> {kinds} kinds exactly (sphere.py: {fl_kinds}); orbits merged: {[m for m in merged if len(m) > 1]}; '
          f'achiral per kind {ex_chi} (sphere.py {fl_chi})')
    ok &= kinds == fl_kinds and ex_chi == fl_chi
    # (3) fillers: one rep per vertex orbit, sum of squared distances among the star's corners X, 2X/3, (2X + B)/3 (exact, before the push
    # each point is scaled to the sphere: p = R v / |v|)
    vlab, vreps, _ = orbits(G, Pf, [(i,) for i in range(len(P))])
    Rx = sp.sqrt(1 + ph ** 2)
    def push(v): return v * Rx / sp.sqrt(sp.expand(v.dot(v)))
    inv = []
    for r in vreps:
        X = push(exv(bary[r], f)); nbr = sorted({b for t in T if r in t for b in t if b != r})
        pts = [X, 2 * X / 3] + [(2 * X + push(exv(bary[b], f))) / 3 for b in nbr]
        inv.append((len(nbr), sp.expand(sum((p - q).dot(p - q) for p, q in itertools.combinations(pts, 2)))))
    dist = all(d1 != d2_ or not zero(s1 - s2) for (d1, s1), (d2_, s2) in itertools.combinations(inv, 2))
    print(f'  {len(vreps)} vertex orbits, degrees {[d for d, _ in inv]}: stars pairwise not congruent (exact): {dist}')
    ok &= dist
    # pit pieces: corners 2X/3 and the ring
    inv2 = []
    for r in vreps:
        X = push(exv(bary[r], f)); nbr = sorted({b for t in T if r in t for b in t if b != r})
        pts = [2 * X / 3] + [(2 * X + push(exv(bary[b], f))) / 3 for b in nbr]
        inv2.append((len(nbr), sp.expand(sum((p - q).dot(p - q) for p, q in itertools.combinations(pts, 2)))))
    dist2 = all(d1 != d2_ or not zero(s1 - s2) for (d1, s1), (d2_, s2) in itertools.combinations(inv2, 2))
    print(f'  pit pieces pairwise not congruent (exact): {dist2}'); ok &= dist2
    if f <= 2:
        # (4) closed forms. S: inradius = min over triangles of |det(A,B,C)| / |(B-A)x(C-A)|, circumradius Rx.
        vals = []
        for r in freps:
            A, B, C = (push(exv(bary[i], f)) for i in T[r]); nn = (B - A).cross(C - A)
            vals.append(sp.Abs(sp.Matrix.hstack(A, B, C).det()) / sp.sqrt(sp.expand(nn.dot(nn))))
        fv = [float(v.evalf(30)) for v in vals]; inS = vals[int(np.argmin(fv))]
        ratio = sp.nsimplify(sp.simplify(inS / Rx)) if f == 1 else sp.simplify(inS / Rx)
        print(f'  S: in/circ = {sp.simplify(ratio)} = {float(ratio.evalf(30)):.15f} (sphere.py {res[str(f)]["S"]["in_circ"]:.15f})')
        ok &= abs(float(ratio.evalf(30)) - res[str(f)]['S']['in_circ']) < 1e-13
        if f == 1:
            # H: the truncated icosahedron: hexagon planes = icosahedron face planes (distance inS); circumradius |(2A + B)/3|
            A, B = IV[FI[0][0]], IV[FI[0][1]]; Rt = sp.sqrt(sp.expand(((2 * A + B) / 3).dot((2 * A + B) / 3)))
            u = A / Rx; dpent = sp.expand(((2 * A + B) / 3).dot(u))            # pentagon plane distance
            inH = sp.Min(inS, dpent); rh = sp.radsimp(sp.simplify(inH / Rt))
            print(f'  H (truncated icosahedron): pentagon plane {sp.nsimplify(dpent / Rx)} R, hexagon plane {sp.simplify(inS / Rx)} R; in/circ = {rh} = {float(rh.evalf(30)):.15f}')
            ok &= abs(float(rh.evalf(30)) - res['1']['H']['in_circ']) < 1e-13
            # body share of its hull: hull = icosahedron minus 12 tips (each a pyramid h_X of the pentagonal cap at scale 1/3); body = icosahedron
            # minus 12 stars; star = (1/27) of the 5 tetrahedra at X; tip = cap pyramid X, ring = (1/27) of the 5 tetrahedra (O, X, B, C) cut to
            # the outer pyramid (X; ring) of the star. Exact volumes from coordinates.
            vt = lambda a, b, c, d: sp.Abs(sp.Matrix.hstack(b - a, c - a, d - a).det()) / 6
            X = IV[0]; nbr = [IV[j] for j in range(12) if j and sp.simplify((IV[j] - X).dot(IV[j] - X) - 4) == 0]
            cen = sum(nbr, sp.zeros(3, 1)) / 5; n0 = nbr[0]; ang = lambda v: float(sp.atan2((v - cen).dot((n0 - cen).cross(X)), (v - cen).dot(n0 - cen)))
            nbr.sort(key=ang); ring = [(2 * X + b) / 3 for b in nbr]; a = 2 * X / 3
            tip = sp.nsimplify(sum(vt(X, cen / 3 + 2 * X / 3, ring[k], ring[(k + 1) % 5]) for k in range(5)))
            pit = sp.nsimplify(sum(vt(a, cen / 3 + 2 * X / 3, ring[k], ring[(k + 1) % 5]) for k in range(5)))
            ico = sp.nsimplify(20 * vt(sp.zeros(3, 1), *(IV[q] for q in FI[0])))
            hullv = ico - 12 * tip; body = hullv - 12 * pit; share = sp.radsimp(sp.simplify(body / hullv))
            print(f'  body / hull = {share} = {float(share.evalf(30)):.10f} (sphere.py {res["1"]["body_over_hull"]:.10f}; #126: 94.71%)')
            ok &= abs(float(share.evalf(30)) - res['1']['body_over_hull']) < 1e-12
print('FINAL ok' if ok else 'FINAL FAIL')
