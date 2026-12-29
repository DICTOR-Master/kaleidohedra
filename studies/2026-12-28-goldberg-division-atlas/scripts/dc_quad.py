"""Division completeness (29 Dec 2026): exact sample points, one for every sign vector, of the arrangement of lines and conics that
governs the two-parameter families with quadratic walls (F1 S4, F1 S6). Parameter p = N + x e1 + y e2. The combinatorial type of
parent-and-cone depends only on the signs of (i) det(q_i(p), q_{i+1}(p), v), v a parent corner, and (ii) det(q_i(p), v, w), (v, w) a
parent edge, q_i the cone's corner rays. In (x, y) these are lines and conics through the origin with one common quadratic part.
Samples: every vertex (rational, or in one quadratic field), a rational point on every arc between vertices, a rational point on
each side of every arc. With Claude (Anthropic)."""
from dc_lib import *

def sign2(A, B, d1, C, d2):
    """sign of A + B sqrt(d1) + C sqrt(d2)"""
    if B == 0: return QF(A, C, d2).sign()
    if C == 0: return QF(A, B, d1).sign()
    if d1 == d2: return QF(A, B + C, d1).sign()
    sX = QF(A, B, d1).sign(); sY = (C > 0) - (C < 0)
    if sX == 0: return sY
    if sX == sY: return sX
    return sX * QF(A * A + B * B * d1 - C * C * d2, 2 * A * B, d1).sign()
def parts(x): return (x.a, x.b, x.d) if isinstance(x, QF) else (Fr(x), Fr(0), 2)
def cmpn(x, y):
    a1, b1, d1 = parts(x); a2, b2, d2 = parts(y); return sign2(a1 - a2, b1, d1, -b2, d2)
def fl(x): return float(x.a) + float(x.b) * math.sqrt(x.d) if isinstance(x, QF) else float(x)
def rat_between(lo, hi):
    m = (fl(lo) + fl(hi)) / 2; k = 10
    while True:
        r = Fr(m).limit_denominator(k)
        if cmpn(lo, r) < 0 and cmpn(r, hi) < 0: return r
        k *= 10
        if k > 10 ** 40: raise ValueError('rat_between')
def sqrt_rat(D):
    """D > 0 rational: (r, d) with sqrt(D) = r sqrt(d), d a non-square integer, or (r, None) if D is a square"""
    n, m = D.numerator * D.denominator, D.denominator; r = math.isqrt(n)
    if r * r == n: return Fr(r, m), None
    return Fr(1, m), n

def quad_samples(fam, V, E):
    N, e1, e2 = fam['N'], fam['e1'], fam['e2']; cm = fam['cornermaps']; m = len(cm)
    P = lambda x, y: tuple(N[k] + x * e1[k] + y * e2[k] for k in range(3))
    funcs = []
    for f in cm:
        for (v, w) in E: funcs.append(lambda x, y, f=f, v=v, w=w: det3(f(P(x, y)), v, w))
    for i in range(m):
        a, b = cm[i], cm[(i + 1) % m]
        for v in V: funcs.append(lambda x, y, a=a, b=b, v=v: det3(a(P(x, y)), b(P(x, y)), v))
    curves = {}
    for f in funcs:
        c0 = Fr(f(0, 0)); fx, fmx, fy, fmy, fxy = Fr(f(1, 0)), Fr(f(-1, 0)), Fr(f(0, 1)), Fr(f(0, -1)), Fr(f(1, 1))
        c1 = (fx - fmx) / 2; c3 = (fx + fmx) / 2 - c0; c2 = (fy - fmy) / 2; c5 = (fy + fmy) / 2 - c0; c4 = fxy - c0 - c1 - c2 - c3 - c5
        ev = lambda x, y: c0 + c1 * x + c2 * y + c3 * x * x + c4 * x * y + c5 * y * y
        assert f(2, 3) == ev(2, 3) and f(-5, 7) == ev(-5, 7) and f(Fr(1, 3), -4) == ev(Fr(1, 3), -4), 'not of degree two'
        c = (c0, c1, c2, c3, c4, c5)
        if not any(c[1:]): continue
        A0_ = (dot(e1, e1), 2 * dot(e1, e2), dot(e2, e2))
        if c0 == 0 and c1 == 0 and c2 == 0 and c3 != 0 and c3 * A0_[1] == c4 * A0_[0] and c3 * A0_[2] == c5 * A0_[0]:
            continue    # a multiple of |x e1 + y e2|^2: zero at the origin only (p on the axis, not a free corner), one sign elsewhere (29 Dec, pencil cube)
        L = 1
        for x in c: L = L * x.denominator // math.gcd(L, x.denominator)
        w = [int(x * L) for x in c]; g = 0
        for x in w: g = math.gcd(g, abs(x))
        w = tuple(x // g for x in w)
        if w < tuple(-x for x in w): w = tuple(-x for x in w)
        curves[w] = 1
    curves = sorted(curves); A0 = (dot(e1, e1), 2 * dot(e1, e2), dot(e2, e2))
    isline = [c[3] == c[4] == c[5] == 0 for c in curves]
    for c, il in zip(curves, isline):
        if not il: assert c[0] == 0 and c[3] * A0[1] == c[4] * A0[0] and c[3] * A0[2] == c[5] * A0[0] and c[3] != 0, ('unexpected conic', c)
    val = lambda c, x, y: c[0] + c[1] * x + c[2] * y + c[3] * x * x + c[4] * x * y + c[5] * y * y
    svec = lambda x, y: tuple(sgn(val(c, x, y)) for c in curves)
    # ---- vertices
    verts = {}        # point -> set of curve indices
    def addv(pt, i, j):
        key = None
        for q in verts:
            if cmpn(q[0], pt[0]) == 0 and cmpn(q[1], pt[1]) == 0: key = q; break
        if key is None: key = pt; verts[key] = set()
        verts[key] |= {i, j}
    def addv_fast(pt, i, j):
        k = (fl(pt[0]), fl(pt[1])); kk = (round(k[0], 9), round(k[1], 9))
        for q in bucket.get(kk, []):
            if cmpn(q[0], pt[0]) == 0 and cmpn(q[1], pt[1]) == 0: verts[q] |= {i, j}; return
        # neighbours of the rounding cell
        for dx in (-1e-9, 0, 1e-9):
            for dy in (-1e-9, 0, 1e-9):
                k2 = (round(k[0] + dx, 9), round(k[1] + dy, 9))
                if k2 == kk: continue
                for q in bucket.get(k2, []):
                    if cmpn(q[0], pt[0]) == 0 and cmpn(q[1], pt[1]) == 0: verts[q] |= {i, j}; return
        verts[pt] = {i, j}; bucket.setdefault(kk, []).append(pt)
    bucket = {}
    O = (Fr(0), Fr(0))
    for i, j in itertools.combinations(range(len(curves)), 2):
        a, b = curves[i], curves[j]
        if isline[i] and isline[j]:
            D = a[1] * b[2] - a[2] * b[1]
            if D != 0: addv_fast((Fr(-a[0] * b[2] + a[2] * b[0], D), Fr(-a[1] * b[0] + a[0] * b[1], D)), i, j)
        elif isline[i] != isline[j]:
            l, c = (a, b) if isline[i] else (b, a)
            nn = l[1] * l[1] + l[2] * l[2]; q0 = (Fr(-l[0] * l[1], nn), Fr(-l[0] * l[2], nn)); dr = (-l[2], l[1])
            # c(q0 + t dr) = qa t^2 + qb t + qe
            qe = val(c, q0[0], q0[1]); qa = c[3] * dr[0] * dr[0] + c[4] * dr[0] * dr[1] + c[5] * dr[1] * dr[1]
            qb = c[1] * dr[0] + c[2] * dr[1] + 2 * c[3] * q0[0] * dr[0] + c[4] * (q0[0] * dr[1] + q0[1] * dr[0]) + 2 * c[5] * q0[1] * dr[1]
            D = qb * qb - 4 * qa * qe
            if D < 0: continue
            if D == 0: ts = [Fr(-qb, 2 * qa)]
            else:
                r, d = sqrt_rat(Fr(D))
                ts = [Fr(-qb + s * r, 2 * qa) for s in (1, -1)] if d is None else [QF(Fr(-qb, 2 * qa), s * r / (2 * qa), d) for s in (1, -1)]
            for t in ts: addv_fast((q0[0] + t * dr[0], q0[1] + t * dr[1]), i, j)
        else:
            addv_fast(O, i, j)
            # a / a3 - b / b3 is linear: (a1/a3 - b1/b3) x + (a2/a3 - b2/b3) y = 0
            u, w = Fr(a[1], a[3]) - Fr(b[1], b[3]), Fr(a[2], a[3]) - Fr(b[2], b[3]); d = (-w, u)
            Ad = a[3] * d[0] * d[0] + a[4] * d[0] * d[1] + a[5] * d[1] * d[1]
            lam = -(a[1] * d[0] + a[2] * d[1]) / Ad
            if lam != 0: addv_fast((lam * d[0], lam * d[1]), i, j)
    for q in list(verts):          # every curve through each vertex
        for i, c in enumerate(curves):
            if sgn(val(c, q[0], q[1])) == 0: verts[q].add(i)
    # ---- arcs
    out = {}          # sign vector -> sample (x, y)
    def note(x, y):
        s = svec(x, y)
        if s not in out: out[s] = (x, y)
        return s
    for q in verts:
        if q != O: note(*q)
    for i, c in enumerate(curves):
        on = [q for q, S in verts.items() if i in S and q != O]
        if isline[i]:
            nn = c[1] * c[1] + c[2] * c[2]; q0 = (Fr(-c[0] * c[1], nn), Fr(-c[0] * c[2], nn)); dr = (-c[2], c[1])
            par = lambda q: (dr[0] * (q[0] - q0[0]) + dr[1] * (q[1] - q0[1])) / nn
            pt = lambda t: (q0[0] + t * dr[0], q0[1] + t * dr[1])
            on_par = [par(q) for q in on] + ([par(O)] if c[0] == 0 else [])
        else:
            b = (c[1], c[2]); t_ = (-c[2], c[1])
            par = lambda q: (t_[0] * q[0] + t_[1] * q[1]) / (b[0] * q[0] + b[1] * q[1])
            def pt(t):
                d = (b[0] + t * t_[0], b[1] + t * t_[1]); lam = -(c[1] * d[0] + c[2] * d[1]) / (c[3] * d[0] * d[0] + c[4] * d[0] * d[1] + c[5] * d[1] * d[1])
                return (lam * d[0], lam * d[1])
            on_par = [par(q) for q in on]
        ps = []
        for t in sorted(on_par, key=cmp_to_key(cmpn)):
            if not ps or cmpn(ps[-1], t) != 0: ps.append(t)
        if not ps: mids = [Fr(0)]
        else:
            lo = Fr(math.floor(fl(ps[0]))) - 1; hi = Fr(math.ceil(fl(ps[-1]))) + 1
            assert cmpn(lo, ps[0]) < 0 and cmpn(ps[-1], hi) < 0
            mids = [lo] + [rat_between(ps[k], ps[k + 1]) for k in range(len(ps) - 1)] + [hi]
        for t in mids:
            x, y = pt(t); s = note(x, y)
            assert s[i] == 0 and sum(1 for z in s if z == 0) == 1, 'arc sample on another curve'
            g = (c[1] + 2 * c[3] * x + c[4] * y, c[2] + c[4] * x + 2 * c[5] * y)
            for side in (1, -1):
                eps = Fr(1, 4)
                while True:
                    x2, y2 = x + side * eps * g[0], y + side * eps * g[1]; s2 = svec(x2, y2)
                    if all((a == b_) if k != i else (a != 0) for k, (a, b_) in enumerate(zip(s2, s))): break
                    eps /= 4
                    if eps < Fr(1, 4 ** 60): raise ValueError('side sample')
                if s2 not in out: out[s2] = (x2, y2)
    return [P(x, y) for x, y in out.values()], (len(curves), sum(isline), len(verts))
