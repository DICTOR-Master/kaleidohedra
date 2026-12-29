"""Fable area 6 (29 Dec 2026): the chipless 10-faced union of Part III Fig. 11 (ledger 27 Dec), rebuilt exactly.
The symmetric pentagon prism (type 2: pentagon (1,-7), (-1,-7), (-4,-3), (0,0), (4,-3), height 8; type 9: the square with a
corner cut off, (-1/2,0), (1/2,0), (1,1/2), (0,3/2), (-1,1/2), height 1) is halved by the plane through its 2-fold axis at slope
k; between the two corner slopes the half has 8 faces (the grey solids of Fig. 11). Leaving one small face off (the solid
bounded by the other seven planes) gives a chipless heptahedron S. For every face C of S, every affine mirror of C and every
affine half-turn g that continues it (one free number alpha), the set of alpha with S u gS convex is found exactly (linear
inequalities in alpha: every face plane of S other than C must support gS). Prints each convex union. Fractions only.
With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from fa_lib import *
def prism(pent, h):
    H = []; n = len(pent)
    for i in range(n):
        a, b = pent[i], pent[(i + 1) % n]; nx, ny = b[1] - a[1], a[0] - b[0]; d = nx * a[0] + ny * a[1]
        c = pent[(i + 2) % n]
        if nx * c[0] + ny * c[1] > d: nx, ny, d = -nx, -ny, -d
        H.append((Fr(nx), Fr(ny), Fr(0), Fr(d)))
    H += [(Fr(0), Fr(0), Fr(1), Fr(h)), (Fr(0), Fr(0), Fr(-1), Fr(0))]; return H
T2 = ([(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)], 8); T9 = ([(Fr(-1, 2), 0), (Fr(1, 2), 0), (1, Fr(1, 2)), (0, Fr(3, 2)), (-1, Fr(1, 2))], 1)
def area2(P, i):
    """squared area (times 4) of face i"""
    lp = P.loops()[i]; v = (Fr(0),) * 3
    for j in range(1, len(lp) - 1): v = add(v, cross(sub(lp[j], lp[0]), sub(lp[j + 1], lp[0])))
    return dot(v, v)
def inv3(B):
    """inverse of the matrix with columns B[0..2] (returned as rows)"""
    cols = B; rows = list(zip(*cols)); return [solve3(rows, e) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]   # columns of inverse
def unions(S):
    out = []; loops = S.loops()
    for ci, C in enumerate(loops):
        m = len(C); h = S.planes[ci]; n = h[:3]; e1 = sub(C[1], C[0]); e2 = sub(C[2], C[0])
        def co(p):                                  # coordinates of p - C0 in (e1, e2, n)
            return solve3(list(zip(e1, e2, n)), sub(p, C[0]))
        X = [co(p)[:2] for p in C]
        for r in range(m):
            perm = [(r - i) % m for i in range(m)]
            # affine map of the plane with X[i] -> X[perm[i]], from the first three corners
            A = [(X[i][0], X[i][1], Fr(1)) for i in range(3)]
            if det3(*A) == 0: continue
            sx = solve3(A, [X[perm[i]][0] for i in range(3)]); sy = solve3(A, [X[perm[i]][1] for i in range(3)])
            f = lambda q: (sx[0]*q[0] + sx[1]*q[1] + sx[2], sy[0]*q[0] + sy[1]*q[1] + sy[2])
            if any(f(X[i]) != X[perm[i]] for i in range(m)): continue
            L = ((sx[0], sx[1]), (sy[0], sy[1]))
            if L[0][0] + L[1][1] != 0 or L[0][0]*L[1][1] - L[0][1]*L[1][0] != -1: continue
            # eigenvectors: +1 and -1
            def ev(lam):
                a, b, c, d = L[0][0] - lam, L[0][1], L[1][0], L[1][1] - lam
                return (-b, a) if (a, b) != (0, 0) else (-d, c)
            ax, rf = ev(1), ev(-1)
            fx = f((Fr(0), Fr(0))); q0 = (fx[0] / 2, fx[1] / 2)           # midpoint of a point and its image is fixed
            if f(q0) != q0: continue
            la = add(tuple(ax[0]*x for x in e1), tuple(ax[1]*x for x in e2)); lw = add(tuple(rf[0]*x for x in e1), tuple(rf[1]*x for x in e2))
            p0 = add(C[0], add(tuple(q0[0]*x for x in e1), tuple(q0[1]*x for x in e2)))
            # g(x) = p0 + (a - 2 alpha c) la - b lw - c n with (a, b, c) the coordinates of x - p0 in (la, lw, n)
            cs = {x: solve3(list(zip(la, lw, n)), sub(x, p0)) for x in S.V}
            lo, hi = None, None; feas = True
            for fi, pl in enumerate(S.planes):
                if fi == ci: continue
                for x in S.V:
                    a, b, c = cs[x]; base = add(p0, add(tuple(a*t for t in la), add(tuple(-b*t for t in lw), tuple(-c*t for t in n))))
                    k0 = dot(pl[:3], base) - pl[3]; k1 = dot(pl[:3], tuple(-2*c*t for t in la))      # k0 + k1 alpha <= 0
                    if k1 == 0:
                        if k0 > 0: feas = False
                    elif k1 > 0: hi = -k0/k1 if hi is None else min(hi, -k0/k1)
                    else: lo = -k0/k1 if lo is None else max(lo, -k0/k1)
            if not feas or (lo is not None and hi is not None and lo > hi): continue
            out.append((ci, r, lo, hi, p0, la, lw, n, cs))
    return out
def image(S, rec, al):
    ci, r, lo, hi, p0, la, lw, n, cs = rec; g = {}
    for x in S.V:
        a, b, c = cs[x]; g[x] = add(p0, add(tuple((a - 2*al*c)*t for t in la), add(tuple(-b*t for t in lw), tuple(-c*t for t in n))))
    return g
def hull_planes(pts):
    H = []
    for a, b, c in itertools.combinations(pts, 3):
        nn = cross(sub(b, a), sub(c, a))
        if not any(nn): continue
        d = dot(nn, a); s = [dot(nn, p) - d for p in pts]
        if all(x <= 0 for x in s): H.append(nn + (d,))
        elif all(x >= 0 for x in s): H.append(tuple(-x for x in nn) + (-d,))
    return H
def bounded(H):
    N = [h[:3] for h in H]
    for a, b in itertools.combinations(N, 2):
        d0 = cross(a, b)
        if not any(d0): continue
        for d in (d0, tuple(-x for x in d0)):
            if all(dot(n, d) <= 0 for n in N): return False
    return True
T3 = ([(0, 2), (-1, 1), (0, 0), (2, 0), (2, 1)], 2)        # hexagonal frame (x a1 + y a2, 60 degrees): affine picture of the type 3 prism
CASES = (('type 2', T2, lambda k, h: (-k, Fr(0), Fr(1), Fr(h, 2)), (Fr(5, 4), Fr(7, 4), Fr(2), Fr(5, 2), Fr(3), Fr(13, 4), Fr(15, 4))),
         ('type 9', T9, lambda k, h: (-k, Fr(0), Fr(1), Fr(h, 2)), (Fr(9, 16), Fr(5, 8), Fr(3, 4), Fr(7, 8), Fr(15, 16))),
         ('type 3', T3, lambda k, h: (-2 * k, -k, Fr(1), 1 - 2 * k), (Fr(3, 8), Fr(5, 12), Fr(11, 24))))
if __name__ == '__main__':
    ok = True; found = {}; chipless = {}
    for name, (pent, h), cutf, ks in CASES:
        Hp = prism(pent, h); P = Poly(Hp); print(name, 'prism:', P.row(), 'volume', P.volume())
        for k in ks:
            cut = cutf(k, h); Q = Poly(Hp + [cut]); order = sorted(range(len(Q.faces)), key=lambda i: area2(Q, i))
            Qm = Poly(Hp + [tuple(-x for x in cut)]); ctl = Q.volume() * 2 == P.volume() and Q.key() == Qm.key()
            print(f'  k = {k}: grey half {Q.row()}; control (two halves of equal volume and row) {ctl}'); ok &= ctl and len(Q.faces) == 8
            ci_cut = Q.planes.index(norm_plane(cut))
            for w in range(2):                  # the two small faces (the chips of the ledger entry of 27 Dec)
                fi = order[w]; Hs = [pl for i, pl in enumerate(Q.planes) if i != fi]
                what = 'the cut face' if fi == ci_cut else f'chip {w}' if w < 2 else f'face {w} by size'
                if not bounded(Hs): print(f'    {what} left off ({len(Q.faces[fi])} corners): unbounded'); continue
                S = Poly(Hs); us = unions(S)
                if w < 2: chipless[(name, k, w)] = S.H
                print(f'    {what} left off ({len(Q.faces[fi])} corners, plane {tuple(str(x) for x in Q.planes[fi])}): S {S.row()}, volume / half = {float(S.volume() / Q.volume()):.6f}; convex unions S u gS: {len(us)}')
                for rec in us:
                    ci, r, lo, hi = rec[:4]
                    als = [lo] if lo == hi and lo is not None else [x for x in (lo, hi) if x is not None]
                    for al in als:
                        g = image(S, rec, al); pts = sorted(set(S.V) | set(g.values())); U = Poly(hull_planes(pts))
                        conv = U.volume() == 2 * S.volume(); iso = dot(rec[5], rec[6]) == 0 and dot(rec[5], rec[7]) == 0 and name != 'type 3'
                        print(f'      cut face {ci} ({len(S.faces[ci])} corners), mirror {r}, alpha in [{lo}, {hi}], at alpha {al}: U {U.row()}; volume = 2 vol S: {conv}; g an isometry: {iso if name != "type 3" else "(affine frame)"}')
                        if conv: found[(name, k, w, ci, r, al)] = (S.H, U.H, rec[:8], what)
    import pickle; pickle.dump((found, chipless), open('fa6_found.pkl', 'wb'))
    print('FINAL', 'ok' if ok else 'FAIL', '; unions found:', len(found))
