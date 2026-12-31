"""Exact corner-surround search for an affine octahedron with corners in a multiquadratic field (generalises the
yangma study's xcorner.py, which needs dihedral angles in 15 degree steps and the field Q(sqrt2, sqrt3)).

Necessary condition for a tiling by congruent copies (no face-to-face or lattice assumption; the octahedron is centrally
symmetric, so mirror copies are proper copies): the germs at a point p of the copies containing p (corner cones, edge
lunes, half-spaces) tile the sphere of directions.  Branching rule (as xcorner.py): at a ray r of a placed germ whose
angular gap g admits no decomposition into dihedral angles that uses a straight angle pi, the germ next to the sector end
e around r has an edge along r starting flush at e: a lune or a corner cone, every placement enumerated.  A state where
every open gap admits pi is FLEX (not refuted).  A state with every ray closed is COMPLETE.

Exactness: coordinates are MQ numbers (mq.py); zero tests are exact; signs of nonzero numbers come from exact rational
intervals (math.isqrt), refined until they exclude 0.  Gap decompositions are enumerated with floats (margin 1e-7) and
each one is accepted only if rotating the sector end by the summed angle gives the next sector start EXACTLY.
Overlap = failure of an exact separating-plane test.  No float decides any verdict."""
import math, itertools, functools, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction as F
from mq import MQ, cmul

# ---------------------------------------------------------------- exact sign
def sign(x):
    if x.iszero(): return 0
    k = 20
    while True:
        lo = hi = F(0); s = 1 << k
        for m, c in x.d.items():
            r = math.isqrt(m * s * s); a, b = F(r, s), F(r + 1, s) if r * r != m * s * s else F(r, s)
            if c > 0: lo += c * a; hi += c * b
            else: lo += c * b; hi += c * a
        if lo > 0: return 1
        if hi < 0: return -1
        k *= 2

Z = MQ(); ONE = MQ.rat(1)
def vdot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def vcross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def vsc(k, u): return tuple(k * x for x in u)
def vadd(u, v): return tuple(x + y for x, y in zip(u, v))
def vsub(u, v): return tuple(x - y for x, y in zip(u, v))
def vneg(u): return tuple(-x for x in u)
def viszero(u): return all(x.iszero() for x in u)
def veq(u, v): return viszero(vsub(u, v))
def vkey(u): return tuple(tuple(sorted(x.d.items())) for x in u)
def vf(u): return [x.f() for x in u]
def unit(u):
    n2 = vdot(u, u); assert n2.isrational(), 'squared norm not rational'
    inv = MQ.sqrt(1 / n2.d[1])            # 1/|u| = sqrt(1/n2)
    return vsc(inv, u)

class Angle:
    """an exact angle in (0, 2pi]: cos, sin as MQ, and a float value"""
    def __init__(s, c, sn, val): s.c, s.s, s.v = c, sn, val
PI = Angle(-ONE, Z, math.pi)
def rot(e, f, A): return vadd(vsc(A.c, e), vsc(A.s, f))

# ---------------------------------------------------------------- octahedron germs
def octa(u, v, w):
    """corners and faces of conv{+-u, +-v, +-w} (centre 0); u, v, w MQ triples"""
    C = {}
    for nm, x in (('u', u), ('v', v), ('w', w)):
        C[nm + '+'] = x; C[nm + '-'] = vneg(x)
    faces = [(a, b, c) for a in ('u+', 'u-') for b in ('v+', 'v-') for c in ('w+', 'w-')]
    return C, faces

def germs_of(C, faces):
    G = {}; angles = []
    def aid(cs, sn):
        for i, A in enumerate(angles):
            if (A.c - cs).iszero() and (A.s - sn).iszero(): return i
        angles.append(Angle(cs, sn, math.atan2(sn.f(), cs.f()) % (2 * math.pi))); return len(angles) - 1
    for p in C:
        fs = [f for f in faces if p in f]
        nb = sorted({q for f in fs for q in f if q != p})
        rays = {q: unit(vsub(C[q], C[p])) for q in nb}
        inner = {}
        for f in fs:
            a, b, c = [C[q] for q in f]; n = vcross(vsub(b, a), vsub(c, a))
            if sign(vdot(n, vneg(a))) < 0: n = vneg(n)            # inward: towards the centre 0
            inner[f] = unit(n)
        edges = []
        for q in nb:
            two = [f for f in fs if q in f]; assert len(two) == 2
            ws = []
            for f in two:
                nu = inner[f]; t = vcross(nu, rays[q])
                other = [x for x in f if x not in (p, q)][0]
                if sign(vdot(t, vsub(C[other], C[p]))) < 0: t = vneg(t)
                ws.append((t, nu))
            cd = vdot(ws[0][0], ws[1][0]); sd = vdot(vcross(ws[0][0], ws[1][0]), rays[q])
            if sign(sd) < 0: sd = -sd
            edges.append((rays[q], ws[0], ws[1], aid(cd, sd)))
        G[p] = dict(v=p, rays=list(rays.values()), normals=list(inner.values()), edges=edges)
    return G, angles

# ---------------------------------------------------------------- placements
def make_cone(g, edge, first, r, e, f, angles):
    u, wa, wb, k = edge
    w1, w2 = (wa, wb) if first == 0 else (wb, wa)
    tau = 1 if sign(vdot(vcross(w1[0], w2[0]), u)) > 0 else -1
    A = [u, w1[0], vcross(u, w1[0])]; B = [r, e, vsc(MQ.rat(tau), f)]
    def Q(x):
        c_ = [vdot(a, x) for a in A]
        return tuple(B[0][i] * c_[0] + B[1][i] * c_[1] + B[2][i] * c_[2] for i in range(3))
    pe = [(Q(uu), Q(x1[0]), Q(x2[0]), kk) for uu, x1, x2, kk in g['edges']]
    return dict(kind='cone', v=g['v'], normals=[Q(n) for n in g['normals']], gens=[Q(x) for x in g['rays']],
                rays=[Q(x) for x in g['rays']], edges_placed=pe, A=A, B=B, tau=tau, mirror=(tau < 0))

def place_lune(r, e, f, k, angles):
    A = angles[k]; ed = rot(e, f, A)
    n1 = f; n2 = vadd(vsc(A.s, e), vsc(-A.c, f))
    return dict(kind='lune', normals=[n1, n2], gens=[r, vneg(r), e, ed], rays=[r, vneg(r)], k=k, mirror=False)

def separated(A, B):
    cands = list(A['normals']) + list(B['normals'])
    for x in A['gens']:
        for y in B['gens']:
            c = vcross(x, y)
            if not viszero(c): cands.append(c)
    for y in cands:
        sa = [sign(vdot(y, g)) for g in A['gens']]; sb = [sign(vdot(y, g)) for g in B['gens']]
        if all(t <= 0 for t in sa) and all(t >= 0 for t in sb): return True
        if all(t >= 0 for t in sa) and all(t <= 0 for t in sb): return True
    return False

def sector(piece, r, angles):
    act = []
    for n in piece['normals']:
        s = sign(vdot(n, r))
        if s < 0: return None
        if s == 0: act.append(n)
    if not act: return 'in'
    if len(act) == 1:
        return (vneg(vcross(r, act[0])), PI)
    if piece['kind'] == 'lune':
        if veq(r, piece['gens'][0]): return (piece['gens'][2], angles[piece['k']])
        return (piece['gens'][3], angles[piece['k']])
    for u, w1, w2, k in piece['edges_placed']:
        if veq(u, r):
            if sign(vdot(vcross(w1, w2), r)) > 0: return (w1, angles[k])
            return (w2, angles[k])
    raise RuntimeError('ray on several faces but not an edge')

def decomps(phi, parts):
    """all multisets of part indices (index -1 = pi) with float sum within 1e-7 of phi"""
    vals = [(i, A.v) for i, A in enumerate(parts)] + [(-1, math.pi)]
    out = []
    def rec(j, s, acc):
        if j == len(vals):
            if abs(s - phi) < 1e-7 and acc: out.append(tuple(acc))
            return
        i, x = vals[j]; k = 0
        while s + k * x <= phi + 1e-7:
            rec(j + 1, s + k * x, acc + [i] * k); k += 1
    rec(0, 0.0, [])
    return out

def exact_sum_ok(endd, nxt, r, combo, angles):
    f = vcross(r, endd); z = (ONE, Z)
    for i in combo:
        A = PI if i == -1 else angles[i]; z = cmul(z, (A.c, A.s))
    return veq(vadd(vsc(z[0], endd), vsc(z[1], f)), nxt)

def search(G, angles, start, cap=10 ** 5, keep=True):
    """start: list of placed pieces (pairwise separated).  Returns dict with complete (lists of pieces), flex, status."""
    out = dict(complete=[], flex=[], states=0, dead_gap=0, dead_overlap=0)
    def rec(T):
        out['states'] += 1
        if out['states'] > cap: raise RuntimeError('cap')
        rays = []
        for t in T:
            for r in t['rays']:
                if not any(veq(r, q) for q in rays): rays.append(r)
        best = None; anyopen = False
        for r in rays:
            secs = []; closed = False
            for t in T:
                s = sector(t, r, angles)
                if s is None: continue
                if s == 'in': closed = True; break
                secs.append(s)
            if closed: continue
            e0 = secs[0][0]; f0 = vcross(r, e0)
            def half(d):
                c, s_ = sign(vdot(d, e0)), sign(vdot(d, f0))
                return 0 if (s_ > 0 or (s_ == 0 and c > 0)) else 1
            def cmp(d1, d2):
                h1, h2 = half(d1), half(d2)
                if h1 != h2: return h1 - h2
                return -sign(vdot(vcross(d1, d2), r))
            order = sorted(range(len(secs)), key=functools.cmp_to_key(lambda i, j: cmp(secs[i][0], secs[j][0])))
            gaps = []
            for idx, i in enumerate(order):
                s, A = secs[i]; f = vcross(r, s); endd = rot(s, f, A)
                nxt = secs[order[(idx + 1) % len(order)]][0]
                if veq(endd, nxt): continue
                phi = math.atan2(vdot(vcross(endd, nxt), r).f(), vdot(endd, nxt).f()) % (2 * math.pi)
                if phi < 1e-9: phi = 2 * math.pi
                gaps.append((endd, nxt, phi))
            if not gaps: continue
            anyopen = True
            for endd, nxt, phi in gaps:
                D = [c for c in decomps(phi, angles) if exact_sum_ok(endd, nxt, r, c, angles)]
                if not D: out['dead_gap'] += 1; return
                if any(-1 in d for d in D): continue
                firsts = sorted({p for d in D for p in d})
                if best is None or len(firsts) < len(best[3]): best = (r, endd, phi, firsts)
        if not anyopen:
            out['complete'].append(list(T) if keep else len(T)); return
        if best is None:
            out['flex'].append(len(T)); return
        r, e, phi, firsts = best; f = vcross(r, e)
        for k in firsts:
            cands = [place_lune(r, e, f, k, angles)]
            for g in G.values():
                for edge in g['edges']:
                    if edge[3] != k: continue
                    for first in (0, 1): cands.append(make_cone(g, edge, first, r, e, f, angles))
            seen = set()
            for c in cands:
                key = frozenset(vkey(n) for n in c['normals'])
                if key in seen: continue
                seen.add(key)
                if all(separated(c, t) for t in T): rec(T + [c])
                else: out['dead_overlap'] += 1
    try:
        rec(list(start)); out['status'] = 'done'
    except RuntimeError as ex:
        out['status'] = str(ex)
    return out

def start_piece(g):
    return dict(kind='cone', v=g['v'], normals=g['normals'], gens=g['rays'], rays=g['rays'],
                edges_placed=[(u, w1[0], w2[0], k) for u, w1, w2, k in g['edges']], mirror=False,
                A=None, B=None, tau=1)

def solid_angle(g, angles):
    return sum(angles[e[3]].v for e in g['edges']) - 2 * math.pi
