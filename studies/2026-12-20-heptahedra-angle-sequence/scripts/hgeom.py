# Independent exact geometry for the heptahedra angle formula (own construction; no floats, no layer2).
# Q(sqrt5) numbers = pairs (a, b) of integers = a + b*sqrt5; all solids scaled to integer pairs.
import itertools, math
def qadd(x, y): return (x[0] + y[0], x[1] + y[1])
def qsub(x, y): return (x[0] - y[0], x[1] - y[1])
def qmul(x, y): return (x[0] * y[0] + 5 * x[1] * y[1], x[0] * y[1] + x[1] * y[0])
def qsign(x):
    a, b = x
    if a >= 0 and b >= 0: return 0 if a == 0 and b == 0 else 1
    if a <= 0 and b <= 0: return -1
    return (1 if a > 0 else -1) if a * a > 5 * b * b else (1 if b > 0 else -1)
Z0 = (0, 0)
def vadd(X, Y): return tuple(qadd(a, b) for a, b in zip(X, Y))
def vsub(X, Y): return tuple(qsub(a, b) for a, b in zip(X, Y))
def vsc(k, X): return tuple((k * c[0], k * c[1]) for c in X)
def vdot(X, Y):
    s = Z0
    for a, b in zip(X, Y): s = qadd(s, qmul(a, b))
    return s
def vcross(X, Y): return (qsub(qmul(X[1], Y[2]), qmul(X[2], Y[1])), qsub(qmul(X[2], Y[0]), qmul(X[0], Y[2])), qsub(qmul(X[0], Y[1]), qmul(X[1], Y[0])))
def det3(X, Y, W): return vdot(X, vcross(Y, W))
def R(a, b=0): return (a, b)
def V3(*c): return tuple(c)
def solid(nm):
    """returns (cones, verts, A): cones = list of (T1, T2, T3) exact integer-pair vectors; A the axis corner"""
    one, m1 = R(2), R(-2)                       # everything doubled: phi = (1 + s5)/2 -> (1, 1)
    P, iP = R(1, 1), R(-1, 1)                   # 2 phi, 2/phi
    sg = lambda s, x: x if s > 0 else (-x[0], -x[1])
    if nm == 'O':
        V = [V3(*(sg(s, one) if i == k else Z0 for i in range(3))) for k in range(3) for s in (1, -1)]
        F = [t for t in itertools.combinations(V, 3) if all(vdot(a, b) == Z0 for a, b in itertools.combinations(t, 2))]
        return [tuple(f) for f in F], V, V[0]
    if nm == 'T':
        V = [V3(*(sg(s, one) for s in v)) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
        return [tuple(f) for f in itertools.combinations(V, 3)], V, V[0]
    if nm == 'I':
        V = []
        for s1 in (1, -1):
            for s2 in (1, -1): V += [V3(Z0, sg(s1, one), sg(s2, P)), V3(sg(s1, one), sg(s2, P), Z0), V3(sg(s2, P), Z0, sg(s1, one))]
        d2 = lambda a, b: vdot(vsub(a, b), vsub(a, b))
        e = (16, 0)
        F = [t for t in itertools.combinations(V, 3) if all(d2(a, b) == e for a, b in itertools.combinations(t, 2))]
        assert len(F) == 20
        return [tuple(f) for f in F], V, V[0]
    if nm in ('C', 'D'):
        if nm == 'C':
            V = [V3(*(sg(s, one) for s in v)) for v in itertools.product((1, -1), repeat=3)]
            normals = [V3(*(sg(s, one) if i == k else Z0 for i in range(3))) for k in range(3) for s in (1, -1)]; nf = 4
        else:
            V = [V3(*(sg(s, one) for s in v)) for v in itertools.product((1, -1), repeat=3)]
            for x, y in itertools.product((1, -1), repeat=2):
                V += [V3(Z0, sg(x, iP), sg(y, P)), V3(sg(x, iP), sg(y, P), Z0), V3(sg(y, P), Z0, sg(x, iP))]
            normals = []                       # face normals = icosahedron vertex directions, dual position: (0, +-phi, +-1) type or (0,+-1,+-phi)
            for cand in ([Z0, one, P], [Z0, P, one]):
                N = []
                for s1 in (1, -1):
                    for s2 in (1, -1):
                        for rot in range(3):
                            v = [Z0, sg(s1, cand[1]), sg(s2, cand[2])]; N.append(V3(*(v[(i - rot) % 3] for i in range(3))))
                ok = True
                for nrm in N:
                    ds = sorted(V, key=lambda v: _qkey(vdot(v, nrm)), reverse=True)
                    if not (vdot(ds[0], nrm) == vdot(ds[4], nrm) and vdot(ds[4], nrm) != vdot(ds[5], nrm)): ok = False
                if ok: normals = N; break
            assert len(normals) == 12; nf = 5
        cones = []
        d2 = lambda a, b: vdot(vsub(a, b), vsub(a, b))
        emin = min((d2(a, b) for a, b in itertools.combinations(V, 2)), key=_qkey)
        for nrm in normals:
            ds = sorted(V, key=lambda v: _qkey(vdot(v, nrm)), reverse=True)[:nf]
            assert len({vdot(v, nrm) for v in ds}) == 1
            csum = ds[0]
            for v in ds[1:]: csum = vadd(csum, v)       # nf * centre
            for a, b in itertools.combinations(ds, 2):
                if d2(a, b) == emin: cones.append((csum, vsc(nf, a), vsc(nf, b)))   # everything scaled by nf
        Vs = [vsc(nf, v) for v in V]
        return cones, Vs, Vs[0]
def _qkey(x): return x[0] + x[1] * 5 ** 0.5     # only used for ordering well-separated values at construction
OFFS = [(0, 0, 0)] + [tuple((2 if i == x else 0) + (1 if i == y else 0) for i in range(3)) for x in range(3) for y in range(3) if y != x] + [tuple(2 if i == x else 0 for i in range(3)) for x in range(3)]
def comb(T, c):
    X = (Z0, Z0, Z0)
    for ci, Ti in zip(c, T):
        if ci: X = vadd(X, vsc(ci, Ti))
    return X
def qnorm_dir(n):
    """canonical form of a nonzero Q(sqrt5)^3 vector up to a POSITIVE Q(sqrt5) scalar"""
    for c in n:
        if c != Z0: break
    s = qsign(c); cc = (c[0], -c[1]); N = c[0] * c[0] - 5 * c[1] * c[1]          # n / |c| = n * conj(c) * s / N... sign of N handled
    out = [qmul(x, cc) for x in n]
    k = s * (1 if N > 0 else -1); N = abs(N)
    g = N
    for x in out: g = math.gcd(g, math.gcd(x[0], x[1]))
    return tuple((k * x[0] // g, k * x[1] // g) for x in out) + (N // g,)
