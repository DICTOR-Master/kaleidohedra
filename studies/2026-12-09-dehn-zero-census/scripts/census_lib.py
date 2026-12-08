# DICTO · dictospheres.com — Dehn-zero census, shared tools (DICTO 9 Dec 2026: "widen the paper"). With Claude (Anthropic).
# (1) refine(): a regular-faced convex polyhedron from double-precision corners to ~80 digits: Gauss-Newton (python-flint arb matrices,
#     300 bits) on the equations |x_i - x_j|^2 = (regular n-gon chord)^2 for every pair of corners of every face (this fixes every face as
#     a planar regular polygon of edge 1; a convex polyhedron is fixed by its faces, Cauchy), with six gauge equations (centroid, rotation).
# (2) dihedral angles from outward face normals (mpmath, 90 digits).
# (3) Dehn tests. Regular faces: every edge has length 1, so D = 1 (x) S, S = sum of the dihedral angles, and D = 0 iff S is a rational
#     multiple of pi (1 (x) x = 0 in R (x)_Q R/Q pi iff x in Q pi). Tested by PSLQ on (S, pi) at 80 digits (coefficients up to 10^9);
#     a found relation is re-checked at 90 digits. General polyhedra: D = sum_e l_e (x) theta_e; a Q-basis of the lengths and a basis of the
#     angles mod Q pi are found by PSLQ (relations re-checked), and D = 0 iff every coefficient vanishes.
# (4) the heptahedral cut (#126, #130): cone from a centre O to every face split at its corner mean; kinds by the Gram matrix of the three
#     edge vectors from O up to simultaneous permutation (mirror images together, rounded to 40 digits), achiral iff a transposition
#     preserves the Gram matrix, hands by the sign of the determinant in the canonical (key-minimising) order.
import itertools, json, math
import mpmath as mp
import numpy as np
import flint
mp.mp.dps = 90
flint.ctx.prec = 320


def faces_outward(V, F):
    c = np.mean(V, axis=0); out = []
    for f in F:
        a, b, d = (np.asarray(V[i], float) for i in f[:3])
        n = np.cross(b - a, d - a)
        out.append(list(f) if n @ (a - c) > 0 else list(f)[::-1])
    return out


def chord(n, k):
    return mp.sin(k * mp.pi / n) / mp.sin(mp.pi / n)


def refine(V, F, iters=6):
    """V float corners, F faces (regular polygons, edge 1). Returns mp corners (90 digits) and the max residual."""
    V = np.asarray(V, float); nV = len(V)
    # scale the float input to edge 1 first
    e = np.mean([np.linalg.norm(V[f[i]] - V[f[(i + 1) % len(f)]]) for f in F for i in range(len(f))]); V = V / e
    eqs = []
    for f in F:
        n = len(f)
        for i, j in itertools.combinations(range(n), 2):
            k = min(j - i, n - (j - i)); eqs.append((f[i], f[j], chord(n, k) ** 2))
    x = [flint.arb(str(repr(float(v)))) for v in V.reshape(-1)]
    x0 = [mp.mpf(float(v)) for v in V.reshape(-1)]
    c0 = [sum(x0[3 * i + d] for i in range(nV)) / nV for d in range(3)]
    for it in range(iters):
        rows = []; res = []
        for a, b, d2 in eqs:
            dv = [x[3 * a + k] - x[3 * b + k] for k in range(3)]
            r = sum(t * t for t in dv) - flint.arb(mp.nstr(d2, 100))
            row = {}
            for k in range(3):
                row[3 * a + k] = 2 * dv[k]; row[3 * b + k] = -2 * dv[k]
            rows.append(row); res.append(r)
        # gauge: centroid fixed, and no infinitesimal rotation relative to the start (sum x_i x x0_i = 0, linearised)
        for d in range(3):
            row = {3 * i + d: flint.arb(1) / nV for i in range(nV)}
            rows.append(row); res.append(sum(x[3 * i + d] for i in range(nV)) / nV - flint.arb(mp.nstr(c0[d], 100)))
        for d in range(3):
            p, q = (d + 1) % 3, (d + 2) % 3
            row = {}
            for i in range(nV):
                row[3 * i + p] = row.get(3 * i + p, 0) + flint.arb(mp.nstr(x0[3 * i + q], 100))
                row[3 * i + q] = row.get(3 * i + q, 0) - flint.arb(mp.nstr(x0[3 * i + p], 100))
            r = sum(x[3 * i + p] * flint.arb(mp.nstr(x0[3 * i + q], 100)) - x[3 * i + q] * flint.arb(mp.nstr(x0[3 * i + p], 100)) for i in range(nV))
            rows.append(row); res.append(r)
        N = 3 * nV
        A = [[flint.arb(0)] * N for _ in range(N)]; g = [flint.arb(0)] * N
        for row, r in zip(rows, res):
            items = list(row.items())
            for i, vi in items:
                g[i] += vi * r
                Ai = A[i]
                for j, vj in items: Ai[j] += vi * vj
        M = flint.arb_mat(A); dx = M.solve(flint.arb_mat([[t] for t in g]))
        x = [x[i] - dx[i, 0] for i in range(N)]
        mres = max(abs(float(r.mid())) for r in res)
        if it >= 2 and mres < 1e-75: break
    Vm = [[mp.mpf(x[3 * i + k].mid().str(100, radius=False)) for k in range(3)] for i in range(nV)]
    # final residual in mp
    mx = max(abs(sum((Vm[a][k] - Vm[b][k]) ** 2 for k in range(3)) - d2) for a, b, d2 in eqs)
    return Vm, mx


def normals(V, F):
    c = [sum(v[k] for v in V) / len(V) for k in range(3)]; out = []
    for f in F:
        a, b, d = V[f[0]], V[f[1]], V[f[2]]
        u = [b[k] - a[k] for k in range(3)]; w = [d[k] - a[k] for k in range(3)]
        n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]
        if sum(n[k] * (a[k] - c[k]) for k in range(3)) < 0: n = [-t for t in n]
        L = mp.sqrt(sum(t * t for t in n)); out.append([t / L for t in n])
    return out


def edges_dihedrals(V, F):
    """[(a, b, length, interior dihedral)] for a convex polyhedron"""
    N = normals(V, F); inc = {}
    for j, f in enumerate(F):
        for i in range(len(f)):
            e = tuple(sorted((f[i], f[(i + 1) % len(f)]))); inc.setdefault(e, []).append(j)
    out = []
    for (a, b), J in inc.items():
        assert len(J) == 2, ((a, b), J)
        c = sum(N[J[0]][k] * N[J[1]][k] for k in range(3))
        th = mp.pi - mp.acos(max(-1, min(1, c)))
        L = mp.sqrt(sum((V[a][k] - V[b][k]) ** 2 for k in range(3)))
        out.append((a, b, L, th))
    return out


def rational_multiple_of_pi(x, maxc=10 ** 9):
    """(p, q) with x = p pi / q (checked to 85 digits) or None"""
    rel = mp.pslq([x, mp.pi], maxcoeff=maxc, maxsteps=10 ** 6)
    if rel is None or rel[0] == 0: return None
    a, b = rel
    if abs(a * x + b * mp.pi) > mp.mpf(10) ** -85: return None
    return (-b, a)


def distinct(vals, tol=mp.mpf(10) ** -60):
    reps = []
    for v in vals:
        for r in reps:
            if abs(r - v) < tol: break
        else: reps.append(v)
    return reps


def angle_basis(angles):
    """basis of the given angles mod Q pi (greedy, PSLQ); returns (basis, coords) with angle_j = sum coords[j][k] basis[k] + rational pi"""
    basis = []; coords = []
    for t in angles:
        rel = mp.pslq([t] + basis + [mp.pi], maxcoeff=10 ** 7, maxsteps=10 ** 6) if True else None
        if rel is not None and rel[0] != 0 and abs(sum(r * v for r, v in zip(rel, [t] + basis + [mp.pi]))) < mp.mpf(10) ** -80:
            coords.append([mp.mpf(-r) / rel[0] for r in rel[1:-1]])
        else:
            basis.append(t); coords.append(None)
    k = len(basis); out = []; bi = 0
    for c in coords:
        if c is None: v = [0] * k; v[bi] = 1; bi += 1; out.append(v)
        else: out.append(list(c) + [0] * (k - len(c)))
    return basis, out


def dehn_general(ed):
    """ed = [(length, angle)]. Returns (zero?, description). Lengths grouped over a Q-basis found by PSLQ, angles over a basis mod Q pi."""
    angs = distinct([t for _, t in ed]); basis, coords = angle_basis(angs)
    coef = [mp.mpf(0)] * len(basis)
    terms = [[] for _ in basis]
    for L, t in ed:
        j = min(range(len(angs)), key=lambda i: abs(angs[i] - t))
        for k, c in enumerate(coords[j]):
            if c != 0: terms[k].append(L * c)
    # each basis angle's coefficient is a real number sum (lengths are reals): zero iff it vanishes
    vals = [sum(T) if T else mp.mpf(0) for T in terms]
    zero = all(abs(v) < mp.mpf(10) ** -70 for v in vals)
    return zero, [float(v) for v in vals], [float(b * 180 / mp.pi) for b in basis]


def hepta_cut(V, F, O=None):
    """cone tetrahedra (O, C, A, B) over every face split at its corner mean; kinds, achiral flags, hands"""
    if O is None: O = [sum(v[k] for v in V) / len(V) for k in range(3)]
    T = []
    for f in F:
        C = [sum(V[i][k] for i in f) / len(f) for k in range(3)]
        for i in range(len(f)):
            T.append((O, C, V[f[i]], V[f[(i + 1) % len(f)]]))
    kinds = {}; out = []
    for t in T:
        vs = [[t[j][k] - t[0][k] for k in range(3)] for j in (1, 2, 3)]
        G = [[sum(vs[p][k] * vs[q][k] for k in range(3)) for q in range(3)] for p in range(3)]
        keyof = lambda o: tuple(mp.nstr(G[o[p]][o[q]], 40) for p in range(3) for q in range(p, 3))
        perms = list(itertools.permutations(range(3)))
        keys = {o: keyof(o) for o in perms}
        kmin = min(keys.values()); best = [o for o in perms if keys[o] == kmin]
        achiral = len(best) > 1
        o = best[0]; det = mp.matrix([vs[o[0]], vs[o[1]], vs[o[2]]]); h = 0 if achiral else (1 if mp.det(det) > 0 else -1)
        kinds.setdefault(kmin, {'n': 0, 'achiral': achiral, 'hands': {1: 0, -1: 0, 0: 0}})
        kinds[kmin]['n'] += 1; kinds[kmin]['hands'][h] += 1
        out.append((kmin, h))
    return T, kinds


def local_edge_test(angles_deg_exact, maxn=12):
    """angles given as exact Fractions of degrees (or floats): for each angle a, can 360 - a be written as a sum of the angles (with
    repetition) and 180s? Returns {a: list of solutions (counts)}; an angle with no solution has no generic edge point in any tiling."""
    from fractions import Fraction as Fr
    A = sorted(set(angles_deg_exact)); out = {}
    for a in A:
        rest = 360 - a; sols = []
        def rec(i, left, cnt):
            if abs(left) < 1e-9: sols.append(dict(cnt)); return
            if i == len(A) + 1 or left < -1e-9: return
            vals = A + [180]
            if i == len(vals): return
            v = vals[i]; m = 0
            while m * v <= left + 1e-9:
                c2 = dict(cnt)
                if m: c2[v] = m
                rec(i + 1, left - m * v, c2); m += 1
        rec(0, rest, {})
        out[a] = sols
    return out


def local_edge_test_mp(angles, tol=mp.mpf(10) ** -40):
    """angles: the distinct (material) dihedral angles of the piece, in radians (mp). For each angle a: all ways to write 2 pi - a as a
    sum of angles of the piece (repetition allowed) and multiples of pi, to tol (an exact equality of these algebraic numbers shows as
    < 1e-80 at 90 digits; a failure is > tol). Returns {degrees(a): [solutions as {degrees: count}]}; an angle with no solution cannot
    occur at a generic edge point of any tiling by copies (mirror copies allowed): the piece does not tile (Chentouf-Sun Prop. 2.3 for
    tetrahedra; the same lune count in general)."""
    vals = sorted(angles) + [mp.pi]; out = {}
    for a in sorted(angles):
        sols = []
        def rec(i, left, cnt):
            if abs(left) < tol: sols.append(dict(cnt)); return
            if left < -tol or i == len(vals): return
            v = vals[i]; m = 0
            while m * v <= left + tol:
                c2 = dict(cnt)
                if m: c2[round(float(v * 180 / mp.pi), 6)] = m
                rec(i + 1, left - m * v, c2); m += 1
        rec(0, 2 * mp.pi - a, {})
        out[round(float(a * 180 / mp.pi), 6)] = sols
    return out
