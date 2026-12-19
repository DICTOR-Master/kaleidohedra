# Heptahedra angle sequence, EXACT (20 Dec 2026, DICTO chose term (a): the number of distinct angles round the corner axis per
# shell; his words: "counting round the beams of my model at the very centre closest to central nodes"; "counting upwards a few
# degrees at a time getting infinitely smaller divisions"; with Claude (Anthropic)).
# PURPOSE: exact terms of the sequence for the five DICTO Heptahedra clusters (shell construction of layer2.py, unchanged), to
# replace the float pilot (face-rings study, beam_angles.py) and to give enough terms for a formula search and an OEIS entry.
# DEFINITION (as the pilot): body = the cut pieces of the solid (one per tetrahedron T = (O, T1, T2, T3), O the centre); shell n =
# the pieces (T, t) with t = (2/3)(a T1 + b T2 + c T3), a + b + c = n, a, b, c >= 0 (the layer2 rule; (n+1)(n+2)/2 per body piece).
# Nodes of shell n = the corners of the pieces of shell n (10 per piece: t and t + 2/3 Tx + 1/3 Ty, Ty in {O, T1, T2, T3}, y != x).
#   Reading R1 (pilot): every corner of a shell-n piece counts, also when it is a corner of a shell-(n-1) piece as well.
#   Reading R2: only the nodes that are not corners of any earlier shell.
# Axis = the line from O through the corner A of the solid (the pilot's corner). Nodes ON the axis are left out. The angle of a
# node X round the axis is the angle of its projection on the plane perpendicular to the axis, from the projection of the body
# node nearest the axis on A's side (pilot's reference), counter-clockwise seen from A; angles mod 360. Term = number of distinct
# angles. (The count does not depend on the reference: any reference shifts all angles by one constant.)
# METHOD: exact arithmetic. Coordinates in Q (cube; octahedron and tetrahedron after scaling out sqrt 2) or Q(sqrt 5)
# (icosahedron, dodecahedron), all scaled to integers a + b sqrt 5. Projection: u = X . w, v = X . (A x w) with
# w = (A.A) N0 - (N0.A) A (N0 = reference node), both exact; (u, v) is the true projection with the v axis stretched by |A| > 0,
# which keeps every direction distinct/equal as it is. Two nodes have the same angle iff (u1, v1) and (u2, v2) are positive
# multiples: key = (sign u, v/u in lowest terms) or (0, sign v) when u = 0; v/u = v conj(u) / N(u) exactly in Z[sqrt 5].
# CHECKS: (1) exact nodes = pilot float nodes (layer2 construction run here) for shells 0..4, after scaling; (2) the solid's
# rotation about the axis (order 5, 4, 3) is found exactly and maps the set of body pieces onto itself (so every shell's node set,
# hence its angle set, is invariant: a proof, not a sample); (3) R2 by exact 3D node sets for shells <= NCHK equals R1 with the
# piece centre corners left out (the rule used beyond NCHK; proof in README); (4) the pilot's float counts for shells 0..7.
# Usage: python3 angle_seq.py NMAX_D NMAX_I NMAX_C NMAX_T NMAX_O [NCHK] -> angle_seq.json
import sys, json, itertools, math, time
from fractions import Fraction as F
import numpy as np
src = open('layer2.py').read().split('def spawn')[0]
exec(src)
S5 = 5 ** 0.5
# ---------- Q(sqrt5) arithmetic on pairs (a, b) = a + b sqrt5 ----------
def qadd(x, y): return (x[0] + y[0], x[1] + y[1])
def qsub(x, y): return (x[0] - y[0], x[1] - y[1])
def qmul(x, y): return (x[0] * y[0] + 5 * x[1] * y[1], x[0] * y[1] + x[1] * y[0])
def qsc(k, x): return (k * x[0], k * x[1])
def qsign(x):
    a, b = x
    if a >= 0 and b >= 0: return 0 if a == 0 and b == 0 else 1
    if a <= 0 and b <= 0: return -1
    return (1 if a > 0 else -1) if a * a > 5 * b * b else (1 if b > 0 else -1)
def qinv(x):
    n = x[0] * x[0] - 5 * x[1] * x[1]; return (F(x[0]) / n, F(-x[1]) / n)
def qf(x): return float(x[0]) + float(x[1]) * S5
def vdot(X, Y): return qadd(qadd(qmul(X[0], Y[0]), qmul(X[1], Y[1])), qmul(X[2], Y[2]))
def vsc(k, X): return tuple(qmul(k, c) for c in X)
def vsub(X, Y): return tuple(qsub(a, b) for a, b in zip(X, Y))
def vcross(X, Y): return (qsub(qmul(X[1], Y[2]), qmul(X[2], Y[1])), qsub(qmul(X[2], Y[0]), qmul(X[0], Y[2])), qsub(qmul(X[0], Y[1]), qmul(X[1], Y[0])))
def vf(X): return np.array([qf(c) for c in X])
# ---------- exact solids, same vertex sets as layer2.solids() up to scale ----------
one, P, iP = (F(1), F(0)), (F(1, 2), F(1, 2)), (F(-1, 2), F(1, 2))
neg = lambda x: (-x[0], -x[1]); Z = (F(0), F(0))
def sg(s, x): return x if s > 0 else neg(x)
def exact_vertices(nm):
    if nm == 'icosahedron':
        V = []
        for s1 in (1, -1):
            for s2 in (1, -1): V += [(Z, sg(s1, one), sg(s2, P)), (sg(s1, one), sg(s2, P), Z), (sg(s2, P), Z, sg(s1, one))]
        return V, 1.5
    if nm == 'octahedron':
        return [(one, Z, Z), (neg(one), Z, Z), (Z, one, Z), (Z, neg(one), Z), (Z, Z, one), (Z, Z, neg(one))], 3 / 2 ** 0.5
    if nm == 'tetrahedron':
        return [tuple(sg(s, one) for s in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]], 3 / (2 * 2 ** 0.5)
    if nm == 'cube':
        return [tuple(sg(s, one) for s in v) for v in itertools.product((1, -1), repeat=3)], 1.5
    if nm == 'dodecahedron':
        V = [tuple(sg(s, one) for s in v) for v in itertools.product((1, -1), repeat=3)]
        for x, y in itertools.product((1, -1), repeat=2): V += [(Z, sg(x, iP), sg(y, P)), (sg(x, iP), sg(y, P), Z), (sg(y, P), Z, sg(x, iP))]
        return V, 1.5
def exact_body(nm, Sf):
    V, k = exact_vertices(nm); Vf = np.array([vf(v) for v in V]) * k
    def ex(x):
        d = np.linalg.norm(Vf - x, axis=1)
        if d.min() < 1e-9: return V[int(d.argmin())]
        idx = np.where(np.abs(d - d.min()) < 1e-9)[0]            # a face centre: mean of the nearest vertices (the face)
        s = (Z, Z, Z)
        for i in idx: s = tuple(qadd(a, b) for a, b in zip(s, V[i]))
        c = tuple((a[0] / len(idx), a[1] / len(idx)) for a in s); assert np.linalg.norm(vf(c) * k - x) < 1e-9; return c
    body = [[ex(np.array(p, float)) for p in T[1:]] for T in Sf[nm]]
    L = 1
    for T in body:
        for X in T:
            for c in X: L = math.lcm(L, c[0].denominator, c[1].denominator)
    bi = [[tuple((int(c[0] * L), int(c[1] * L)) for c in X) for X in T] for T in body]
    return bi, k / L, V, k
# node offsets (3 x node = 2 (a, b, c) + offset, in the basis T1, T2, T3), the order of layer2's cut()
OFFS = [(0, 0, 0)]
for x in range(3):
    for y in range(4):
        if y == x + 1: continue
        o = [0, 0, 0]; o[x] += 2
        if y: o[y - 1] += 1
        OFFS.append(tuple(o))
def comb(T, c):
    X = ((0, 0), (0, 0), (0, 0))
    for ci, Ti in zip(c, T):
        if ci: X = tuple(qadd(a, qsc(ci, b)) for a, b in zip(X, Ti))
    return X
def key(u, v):
    if u == (0, 0): return (0, qsign(v))
    p, q = qmul(v, (u[0], -u[1])); N = u[0] * u[0] - 5 * u[1] * u[1]
    if N < 0: p, q, N = -p, -q, -N
    g = math.gcd(math.gcd(p, q), N); return (qsign(u), p // g, q // g, N // g)
def az_deg(u, v, AA):
    return math.degrees(math.atan2(qf(v) / math.sqrt(qf(AA)), qf(u))) % 360
# exact Q5 linear solve (for the rotation matrix)
def qsolve(M, B):
    n = len(M); M = [list(r) + list(b) for r, b in zip(M, B)]
    for i in range(n):
        piv = next(r for r in range(i, n) if M[r][i] != (0, 0)); M[i], M[piv] = M[piv], M[i]
        inv = qinv(M[i][i]); M[i] = [qmul(inv, x) for x in M[i]]
        for r in range(n):
            if r != i and M[r][i] != (0, 0):
                f = M[r][i]; M[r] = [qsub(a, qmul(f, b)) for a, b in zip(M[r], M[i])]
    return [row[n:] for row in M]
ORDER = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
FOLD = {'dodecahedron': 3, 'icosahedron': 5, 'cube': 3, 'tetrahedron': 3, 'octahedron': 4}
PILOT = {'dodecahedron': [162, 516, 1140, 1872, 3168, 4584, 6012, 8136], 'icosahedron': [50, 140, 300, 500, 820, 1200, 1560, 2120],
         'cube': [36, 96, 192, 300, 456, 636, 828, 1080], 'tetrahedron': [9, 24, 48, 72, 108, 150, 174, 240],
         'octahedron': [12, 32, 56, 88, 128, 184, 216, 296]}
NMAX = dict(zip(ORDER, map(int, sys.argv[1:6]))); NCHK = int(sys.argv[6]) if len(sys.argv) > 6 else 10
Sf = solids(); res = {}; allok = True; t0 = time.time()
for nm in ORDER:
    body, scale, V, k = exact_body(nm, Sf)
    # axis corner: as the pilot (largest corner in lexicographic order of the rounded float corners)
    Tf = [np.array(T, float) for T in Sf[nm]]
    corners = np.unique(np.round(np.vstack([T[1:] for T in Tf]), 9), axis=0); R = max(np.linalg.norm(corners, axis=1))
    vtx = [c for c in corners if abs(np.linalg.norm(c) - R) < 1e-9]; Af = np.array(sorted(vtx, key=lambda v: tuple(-v))[0])
    A = None
    for T in body:
        for X in T:
            if np.linalg.norm(vf(X) * scale - Af) < 1e-7: A = X
    AA = vdot(A, A)
    # reference node: body node nearest the axis (exact), then the one furthest along A; first in the pilot's node order
    best = None
    for T in body:
        for o in OFFS:
            X = comb(T, o); xa = vdot(X, A); d = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
            if qsign(d) == 0: continue
            if best is None or qsign(qsub(d, best[0])) < 0 or (qsign(qsub(d, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (d, xa, X)
    N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); m = vcross(A, w)
    UV = [[(vdot(X, w), vdot(X, m)) for X in T] for T in body]
    # CHECK 2: exact rotation about the axis by 360/fold maps the body pieces onto themselves
    Vf = np.array([vf(v) for v in V]); ax = Af / np.linalg.norm(Af); th = 2 * math.pi / FOLD[nm]
    Kx = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); Rf = np.eye(3) + math.sin(th) * Kx + (1 - math.cos(th)) * Kx @ Kx
    src3 = None
    for tri in itertools.combinations(range(len(V)), 3):
        if abs(np.linalg.det(Vf[list(tri)])) > 1e-6: src3 = list(tri); break
    img = [V[int(np.argmin(np.linalg.norm(Vf - Rf @ Vf[i], axis=1)))] for i in src3]
    # R^T = solve(Vsrc, Vimg) (rows: Vsrc R^T = Vimg)
    RT = qsolve([list(V[i]) for i in src3], [list(x) for x in img])
    rot = lambda X: tuple(qadd(qadd(qmul(X[0], RT[0][j]), qmul(X[1], RT[1][j])), qmul(X[2], RT[2][j])) for j in range(3))
    bset = {frozenset(T) for T in body}
    rot_ok = all(frozenset(tuple((int(c[0]), int(c[1])) if F(c[0]).denominator == 1 and F(c[1]).denominator == 1 else None for c in rot(X)) for X in T) in bset for T in body)
    allok &= rot_ok
    # CHECK 1: exact nodes vs the pilot float construction, shells 0..4
    pieces = [(np.array(T, float), np.zeros(3)) for T in Sf[nm]]; fl_ok = True
    def fkey(T, t): return tuple(np.round(np.concatenate([T.ravel(), t]), 6))
    layers = [pieces]; have = {fkey(*p) for p in pieces}
    for d in range(1, 5):
        nxt = {fkey(T, t + 2 / 3 * (T[mm] - T[0])): (T, t + 2 / 3 * (T[mm] - T[0])) for T, t in layers[-1] for mm in (1, 2, 3)}
        nxt = [p for kk, p in nxt.items() if kk not in have]; have |= {fkey(*p) for p in nxt}; layers.append(nxt)
    for d in range(5):
        fset = {tuple(np.round(x, 6)) for T, t in layers[d] for x in cut(list(T)) + t}
        eset = set()
        for T in body:
            for a in range(d + 1):
                for b in range(d + 1 - a):
                    c = d - a - b
                    for o in OFFS: eset.add(tuple(np.round(vf(comb(T, (2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))) * scale / 3, 6)))
        fl_ok &= (fset == eset) and len(layers[d]) == len(body) * (d + 1) * (d + 2) // 2
    allok &= fl_ok
    # ---------- the counts ----------
    R1, R2, nodes, onax, nested, r2chk = [], [], [], [], [], True
    prev_keys = set(); prev_nodes = None
    for n in range(NMAX[nm] + 1):
        k1, k2 = set(), set(); on = set(); nd = set() if n <= NCHK else None; cen = set() if n <= NCHK else None
        for T, uv in zip(body, UV):
            (u1, v1), (u2, v2), (u3, v3) = uv
            for a in range(n + 1):
                for b in range(n + 1 - a):
                    c = n - a - b
                    for j, o in enumerate(OFFS):
                        al, be, ga = 2 * a + o[0], 2 * b + o[1], 2 * c + o[2]
                        u = (al * u1[0] + be * u2[0] + ga * u3[0], al * u1[1] + be * u2[1] + ga * u3[1])
                        v = (al * v1[0] + be * v2[0] + ga * v3[0], al * v1[1] + be * v2[1] + ga * v3[1])
                        if nd is not None:
                            X = comb(T, (al, be, ga)); nd.add(X)
                            if j == 0: cen.add(X)
                        if u == (0, 0) and v == (0, 0):
                            if nd is not None: on.add(comb(T, (al, be, ga)))
                            continue
                        kk = key(u, v); k1.add(kk)
                        if j or n == 0: k2.add(kk)
        if nd is not None:
            # CHECK 3: R2 by exact node sets = R1 without the centre corners (n >= 1)
            new = nd - prev_nodes if prev_nodes is not None else nd
            exp = (nd - cen) if n else nd
            r2chk &= (new == exp)
            k2x = set()
            for X in new:
                u, v = vdot(X, w), vdot(X, m)
                if u == (0, 0) and v == (0, 0): continue
                k2x.add(key(u, v))
            r2chk &= (k2x == k2)
            nodes.append(len(nd)); onax.append(len(on)); prev_nodes = nd
        R1.append(len(k1)); R2.append(len(k2)); nested.append(bool(n) and prev_keys <= k1); prev_keys = k1
        print(f"PROGRESS {(ORDER.index(nm) + n / (NMAX[nm] + 1)) / 5:.3f} {nm} shell {n}: R1 {len(k1)} R2 {len(k2)} "
              f"{'nodes ' + str(len(nd)) + ' on axis ' + str(len(on)) if nd is not None else ''} t {time.time() - t0:.0f}s", flush=True)
    allok &= r2chk
    pilot_diff = [(n, PILOT[nm][n], R1[n]) for n in range(min(8, len(R1))) if PILOT[nm][n] != R1[n]]
    # ---------- opening (c): centre beams (O to 2/3 Tx: directions of the corners and face centres), cones by angle from the axis
    beams = {}
    for T, uv in zip(body, UV):
        for X, (u, v) in zip(T, uv): beams[X] = (u, v)
    cones = {}
    for X, (u, v) in beams.items():
        xa = vdot(X, A)
        cos2 = qmul(xa, xa); xx = vdot(X, X)
        pol = math.degrees(math.acos(max(-1, min(1, qf(xa) / math.sqrt(qf(xx) * qf(AA))))))
        cones.setdefault(round(pol, 9), []).append((X, u, v))
    cone_out = []
    for pol in sorted(cones):
        L = cones[pol]; az = sorted({key(u, v): (az_deg(u, v, AA), u, v) for X, u, v in L if (u, v) != ((0, 0), (0, 0))}.values())
        cone_out.append(dict(polar_deg=pol, n_beams=len(L), azimuths=[dict(deg=a, u=list(u), v=list(v)) for a, u, v in az]))
    res[nm] = dict(fold=FOLD[nm], axis_corner=[list(c) for c in A], AA=list(AA), ref_node=[list(c) for c in N0], w=[list(c) for c in w],
                   m=[list(c) for c in m], body_pieces=len(body), R1=R1, R2=R2, nodes=nodes, on_axis=onax, nested_R1=nested,
                   pilot_R1_diff=pilot_diff, checks=dict(float_nodes_0_4=bool(fl_ok), rotation_maps_body=bool(rot_ok), R2_rule=bool(r2chk)),
                   cones=cone_out)
    print(f"{nm}: R1 {R1}\n  R2 {R2}\n  checks float {fl_ok} rotation {rot_ok} R2rule {r2chk}; pilot differences {pilot_diff}", flush=True)
    json.dump(res, open('angle_seq.json', 'w'))
print("checks (float nodes 0..4, exact rotation, R2 rule) all:", allok)
print("FINAL ok" if allok else "FINAL FAIL")
