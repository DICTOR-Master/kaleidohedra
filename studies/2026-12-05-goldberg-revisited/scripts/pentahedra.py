#!/usr/bin/env python3
"""Goldberg Revisited: Knowns and Unknowns -- step 1, first slice: the space-filling pentahedra.

Source: M. Goldberg, The space-filling pentahedra, J. Combin. Theory A 13 (1972) 437-443 (Table II parts 1-2),
and The space-filling pentahedra II, J. Combin. Theory A 17 (1974) 375-378 (Table II part 3).

For every Table II entry this script
  1. builds the piece exactly from Goldberg's construction (free parameters as sympy symbols; one rational representative
     and one second rational point),
  2. checks every printed edge length, dihedral angle and the angle sum against the construction (exact),
  3. builds and verifies a tiling certificate (pieces of one period + period lattice; exact rational arithmetic):
     every piece congruent to the representative (pairwise distances under the metric, plus orientation),
     interiors pairwise disjoint modulo the lattice (separating-axis test with face normals and edge-edge cross products),
     volumes summing to the period volume; and Goldberg's n / p count where his filled region is reproduced,
  4. computes the Dehn invariant exactly (angles grouped by exact linear relations over Q modulo pi).
Prints FINAL ok only if every certificate and every Dehn control passes (table discrepancies are findings, not failures).

Coordinates: points are rational vectors in a basis with rational Gram matrix G (identity, or the equilateral-prism basis
b1 = (1,0,0), b2 = (1/2, sqrt3/2, 0), b3 = (0,0,1)).  Run: python3 pentahedra.py  (needs sympy).
"""
import itertools, functools, json, sys, os
from fractions import Fraction as Fr
import sympy as sp

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, '..', 'data')
X = sp.Symbol('X')

# ------------------------------------------------------------------ exact vector algebra (Fractions)
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def scl(k, a): return tuple(k * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))
def mat_vec(M, v): return tuple(sum(M[i][j]*v[j] for j in range(3)) for i in range(3))

def solve3(rows, rhs):
    d = det3(*rows)
    cols = list(zip(*rows))
    out = []
    for k in range(3):
        cs = [list(c) for c in cols]
        cs[k] = list(rhs)
        m = list(zip(*cs))
        out.append(det3(*m) / d)
    return tuple(out)

def inv3(M):
    d = det3(*M)
    C = [[None]*3 for _ in range(3)]
    for i in range(3):
        for j in range(3):
            m = [[M[r][c] for c in range(3) if c != j] for r in range(3) if r != i]
            C[i][j] = (-1)**(i+j) * (m[0][0]*m[1][1]-m[0][1]*m[1][0])
    return [[C[j][i] / d for j in range(3)] for i in range(3)]

def F(x):
    """sympy Rational / int -> Fraction"""
    x = sp.Rational(x)
    return Fr(int(x.p), int(x.q))

def Fv(v): return tuple(F(x) for x in v)

class Aff:
    """affine map x -> M x + t (rational)"""
    def __init__(self, M, t): self.M = [[Fr(x) for x in r] for r in M]; self.t = tuple(Fr(x) for x in t)
    def __call__(self, v): return add(mat_vec(self.M, v), self.t)
    def __mul__(self, o):
        M = [[sum(self.M[i][k]*o.M[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
        return Aff(M, self(o.t))
    def det(self): return det3(*self.M)

IDENT = Aff([[1,0,0],[0,1,0],[0,0,1]], (0,0,0))

def aff_from_points(src, dst):
    """affine map sending 4 affinely independent points src[i] -> dst[i]"""
    S = [sub(s, src[0]) for s in src[1:]]
    D = [sub(d, dst[0]) for d in dst[1:]]
    # M S_k = D_k  ->  for each row i of M: M_i . S_k = D_k[i]
    M = [list(solve3(S, [D[k][i] for k in range(3)])) for i in range(3)]
    t = sub(dst[0], mat_vec(M, src[0]))
    A = Aff(M, t)
    for s, d in zip(src, dst): assert A(s) == d
    return A

# ------------------------------------------------------------------ convex polytopes
def uniq(pts):
    out = []
    for p in pts:
        if p not in out: out.append(p)
    return out

def hull(pts):
    n = len(pts); faces = {}
    for i, j, k in itertools.combinations(range(n), 3):
        nv = cross(sub(pts[j], pts[i]), sub(pts[k], pts[i]))
        if nv == (0, 0, 0): continue
        s = [dot(nv, sub(p, pts[i])) for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): nv = tuple(-x for x in nv); s = [-x for x in s]
        else: continue
        key = frozenset(m for m in range(n) if s[m] == 0)
        if key not in faces: faces[key] = (nv, dot(nv, pts[i]))
    out = []
    for key, (nv, c) in faces.items():
        idx = sorted(key); w0 = idx[0]
        def cmp(a, b, w0=w0, nv=nv):
            v = dot(nv, cross(sub(pts[a], pts[w0]), sub(pts[b], pts[w0])))
            return -1 if v > 0 else (1 if v < 0 else 0)
        rest = sorted(idx[1:], key=functools.cmp_to_key(cmp))
        out.append(dict(verts=[w0] + rest, n=nv, c=c))
    return out

def edges_of(faces):
    E = set()
    for f in faces:
        v = f['verts']
        for t in range(len(v)): E.add(frozenset((v[t], v[(t+1) % len(v)])))
    return [tuple(sorted(e)) for e in E]

def volume(pts, faces=None):
    faces = faces or hull(pts)
    g = tuple(sum(p[i] for p in pts) / len(pts) for i in range(3))
    V = Fr(0)
    for f in faces:
        vs = f['verts']
        for t in range(1, len(vs) - 1):
            V += abs(det3(sub(pts[vs[0]], g), sub(pts[vs[t]], g), sub(pts[vs[t+1]], g)))
    return V / 6

def from_halfspaces(H):
    pts = []
    for a, b, c in itertools.combinations(H, 3):
        rows = [a[0], b[0], c[0]]
        if det3(*rows) == 0: continue
        x = solve3(rows, [a[1], b[1], c[1]])
        if all(dot(n, x) <= cc for n, cc in H) and x not in pts: pts.append(x)
    return pts

def hrep(pts): return [(f['n'], f['c']) for f in hull(pts)]

def clip(pts, n, c):
    """pts ∩ {x : n.x <= c}"""
    return from_halfspaces(hrep(pts) + [(tuple(Fr(x) for x in n), Fr(c))])

def plane_through(p, q, r, keep):
    """half-space (n, c) bounded by the plane pqr, containing point keep"""
    n = cross(sub(q, p), sub(r, p)); c = dot(n, p)
    if dot(n, keep) > c: n = tuple(-x for x in n); c = -c
    return n, c

class Piece:
    def __init__(self, pts):
        self.pts = uniq([tuple(Fr(x) for x in p) for p in pts])
        self.faces = hull(self.pts)
        self.edges = edges_of(self.faces)
        self.normals = [f['n'] for f in self.faces]
        self.edirs = [sub(self.pts[j], self.pts[i]) for i, j in self.edges]
        self.vol = volume(self.pts, self.faces)

def disjoint(P, Q, shift=(0, 0, 0)):
    axes = P.normals + Q.normals
    for e1 in P.edirs:
        for e2 in Q.edirs:
            ax = cross(e1, e2)
            if ax != (0, 0, 0): axes.append(ax)
    Qp = [add(q, shift) for q in Q.pts]
    for ax in axes:
        pv = [dot(ax, p) for p in P.pts]; qv = [dot(ax, q) for q in Qp]
        if max(pv) <= min(qv) or max(qv) <= min(pv): return True
    return False

def d2(G, a, b):
    d = sub(a, b)
    return sum(G[i][j] * d[i] * d[j] for i in range(3) for j in range(3))

def congruences(P, Q, G):
    """all vertex bijections P->Q preserving every pairwise distance; returns set of orientation signs (+1 direct, -1 mirror)"""
    p, q = P.pts, Q.pts
    n = len(p)
    if len(q) != n: return set()
    DP = [[d2(G, p[i], p[j]) for j in range(n)] for i in range(n)]
    DQ = [[d2(G, q[i], q[j]) for j in range(n)] for i in range(n)]
    base = None
    for quad in itertools.combinations(range(n), 4):
        if det3(sub(p[quad[1]], p[quad[0]]), sub(p[quad[2]], p[quad[0]]), sub(p[quad[3]], p[quad[0]])) != 0:
            base = quad; break
    s0 = det3(*[sub(p[base[k]], p[base[0]]) for k in (1, 2, 3)]) > 0
    signs = set()
    def bt(f):
        i = len(f)
        if i == n:
            s1 = det3(*[sub(q[f[base[k]]], q[f[base[0]]]) for k in (1, 2, 3)]) > 0
            signs.add(1 if s1 == s0 else -1); return
        for j in range(n):
            if j not in f and all(DP[i][k] == DQ[j][f[k]] for k in range(i)): bt(f + [j])
    bt([])
    return signs

# ------------------------------------------------------------------ certificate verification
def verify_certificate(ref, pieces, lattice, G, containers):
    """ref: Piece; pieces: list of Piece (one period); lattice: 3 vectors; containers: list of (name, container pts, piece idx list, expected count)"""
    out = {}
    ok = True
    # 1 congruence
    hands = []
    for P in pieces:
        s = congruences(ref, P, G)
        if not s: ok = False; hands.append('NOT congruent')
        else: hands.append('direct' if 1 in s else 'mirror')
    out['congruent'] = all(h != 'NOT congruent' for h in hands)
    out['hands'] = sorted(set(hands))
    out['achiral'] = (congruences(ref, ref, G) == {1, -1})
    # 2 volumes
    L = [tuple(Fr(x) for x in v) for v in lattice]
    detL = abs(det3(*L))
    vs = sum(P.vol for P in pieces)
    out['volume_sum_equals_period'] = (vs == detL)
    ok = ok and out['volume_sum_equals_period']
    # 3 disjointness modulo lattice
    Mi = inv3([[L[j][i] for j in range(3)] for i in range(3)])   # columns = lattice vectors
    boxes = []
    for P in pieces:
        lc = [mat_vec(Mi, p) for p in P.pts]
        boxes.append(([min(c[i] for c in lc) for i in range(3)], [max(c[i] for c in lc) for i in range(3)]))
    import math
    npairs = 0; bad = []
    for i, P in enumerate(pieces):
        for j, Q in enumerate(pieces):
            if j < i: continue
            rng = []
            for ax in range(3):
                lo = math.ceil(boxes[i][0][ax] - boxes[j][1][ax]); hi = math.floor(boxes[i][1][ax] - boxes[j][0][ax])
                rng.append(range(lo, hi + 1))
            for m in itertools.product(*rng):
                if i == j and m == (0, 0, 0): continue
                sh = tuple(sum(m[k] * L[k][c] for k in range(3)) for c in range(3))
                npairs += 1
                if not disjoint(P, Q, sh): bad.append((i, j, m))
    out['pairs_tested'] = npairs
    out['overlaps'] = [str(b) for b in bad[:5]]
    ok = ok and not bad
    # 4 containers (Goldberg's filled region with n / p copies)
    cres = []
    for name, cpts, idx, expect in containers:
        C = Piece(cpts)
        H = [(f['n'], f['c']) for f in C.faces]
        inside = all(all(dot(n, p) <= c for n, c in H) for k in idx for p in pieces[k].pts)
        vsum = sum(pieces[k].vol for k in idx)
        disj = all(disjoint(pieces[a], pieces[b]) for a, b in itertools.combinations(idx, 2))
        good = inside and disj and vsum == C.vol and len(idx) == expect
        cres.append(dict(region=name, pieces=len(idx), goldberg_count=expect, inside=inside, disjoint=disj,
                         volume_equal=(vsum == C.vol), ok=good))
    out['containers'] = cres
    out['ok'] = ok and out['congruent']
    out['n_pieces'] = len(pieces)
    out['period_volume'] = str(detL)
    return out

# ------------------------------------------------------------------ angles, lengths, Dehn
DIG = 60
def is_zero(e):
    e = sp.nsimplify(e) if False else e
    if e == 0: return True
    v = sp.N(e, DIG)
    if abs(v) > sp.Float('1e-40'): return False
    return sp.minimal_polynomial(e, X) == X

def sym_len(G, a, b): return sp.sqrt(sp.Rational(str(d2(G, a, b))))

def dihedral_cos(G, Gi, P, i, j):
    fs = [f for f in P.faces if i in f['verts'] and j in f['verts']]
    assert len(fs) == 2, (i, j, len(fs))
    n1, n2 = fs[0]['n'], fs[1]['n']
    def q(a, b): return sum(Gi[r][c] * a[r] * b[c] for r in range(3) for c in range(3))
    num = q(n1, n2); den = q(n1, n1) * q(n2, n2)
    return -sp.Rational(str(num)) / sp.sqrt(sp.Rational(str(den)))

RCOS = {}
for kk in range(1, 12):
    RCOS[kk] = sp.cos(sp.pi * kk / 12)

def classify_angles(coss):
    """coss: list of exact cos values (sympy).  Returns list of (b, q, r): angle = q*T_b + r*pi (b None: rational multiple),
       and basis list of cos values."""
    basis = []; res = []
    for c in coss:
        th = sp.acos(c)
        c2 = sp.nsimplify(c**2)
        assert c2.is_Rational
        r2 = 2*c2 - 1   # cos 2 theta, rational; Niven: theta/pi rational iff r2 in {0, +-1/2, +-1}
        if r2 in (0, sp.Rational(1, 2), sp.Rational(-1, 2), 1, -1):
            hit = None
            for kk in range(1, 12):
                if is_zero(RCOS[kk] - c): hit = kk; break
            assert hit is not None
            res.append(([], sp.Rational(hit, 12))); continue
        found = None
        thn = sp.N(th, DIG)
        for b, cb in enumerate(basis):
            Cb = cb; Sb = sp.sqrt(1 - cb**2); Tb = sp.N(sp.acos(cb), DIG)
            for q in (1, -1, 2, -2, sp.Rational(1, 2), sp.Rational(-1, 2)):
                for kk in range(-36, 37):
                    r = sp.Rational(kk, 12)
                    if abs(thn - (q*Tb + r*sp.N(sp.pi, DIG))) > sp.Float('1e-40'): continue
                    if q == 1: cq, sq = Cb, Sb
                    elif q == -1: cq, sq = Cb, -Sb
                    elif q == 2: cq, sq = 2*Cb**2 - 1, 2*Sb*Cb
                    elif q == -2: cq, sq = 2*Cb**2 - 1, -2*Sb*Cb
                    elif q == sp.Rational(1, 2): cq, sq = sp.sqrt((1+Cb)/2), sp.sqrt((1-Cb)/2)
                    else: cq, sq = sp.sqrt((1+Cb)/2), -sp.sqrt((1-Cb)/2)
                    rhs = cq*sp.cos(r*sp.pi) - sq*sp.sin(r*sp.pi)
                    if is_zero(sp.expand(rhs - c)): found = ([(b, q)], r); break
                if found: break
            if found: break
        if not found:   # two-term relations theta = s1 T_b1 + s2 T_b2 + r pi (e.g. the lateral angles of a prism sum to pi)
            pin = sp.N(sp.pi, DIG)
            for b1, b2 in itertools.combinations(range(len(basis)), 2):
                T1n, T2n = sp.N(sp.acos(basis[b1]), DIG), sp.N(sp.acos(basis[b2]), DIG)
                for s1, s2 in itertools.product((1, -1), repeat=2):
                    for kk in range(-36, 37):
                        r = sp.Rational(kk, 12)
                        if abs(thn - (s1*T1n + s2*T2n + r*pin)) > sp.Float('1e-40'): continue
                        C1, C2 = basis[b1], basis[b2]; S1, S2 = sp.sqrt(1-C1**2), sp.sqrt(1-C2**2)
                        cs = C1*C2 - s1*s2*S1*S2; sn = s1*S1*C2 + s2*S2*C1
                        rhs = cs*sp.cos(r*sp.pi) - sn*sp.sin(r*sp.pi)
                        if is_zero(sp.expand(rhs - c)): found = ([(b1, s1), (b2, s2)], r); break
                    if found: break
                if found: break
        if found: res.append(found)
        else:
            basis.append(c); res.append(([(len(basis) - 1, sp.Integer(1))], sp.Integer(0)))
    return res, basis

# ------------------------------------------------------------------ table data (transcribed from the scans; see README)
E9 = ['AB', 'BC', 'CA', 'DE', 'EF', 'FD', 'AD', 'BE', 'CF']
E8 = ['AB', 'BC', 'CD', 'DA', 'EA', 'EB', 'EC', 'ED']
GOLD = {
 '5-I': dict(name='Triangular prism', page='1972 p. 439 (Table II part 1)', edges=E9,
   L=['c','a','b','c','a','b','s','s','s'],
   A=['beta','alpha','beta','pi-beta','pi-alpha','pi-gamma','xi','eta','pi-xi-eta'],
   S='48*pi/12', n=2, var='Three angles and a length',
   adef=[('beta','AB'),('alpha','BC'),('gamma','FD'),('xi','AD'),('eta','BE')],
   ldef=[('c','AB'),('a','BC'),('b','CA'),('s','AD')]),
 '5-II-1': dict(name='Truncated prism (1/2 of doubly truncated rhombic prism)', page='1972 p. 439', edges=E9,
   L=['c','c','b','b','c','c','u+2*a','u+a','u'],
   A=['gamma','pi-gamma','pi/2','pi-gamma','gamma','pi/2','alpha/2','pi-alpha','alpha/2'],
   S='48*pi/12', n=4, var='Two angles and a length',
   adef=[('gamma','AB'),('alpha','BE')], ldef=[('c','AB'),('b','CA'),('u','CF'),('a','BE')]),
 '5-II-0': dict(name='Trapezoidal pyramid', page='1972 p. 439', edges=E9,
   L=['c','c','b','b','c','c','2*a','a','0'],
   A=['gamma','pi-gamma','pi/2','pi-gamma','gamma','pi/2','alpha/2','pi-alpha',None],
   S='48*pi/12-alpha/2', n=4, var='Two angles',
   adef=[('gamma','AB'),('alpha','BE')], ldef=[('c','AB'),('b','CA'),('a','BE')]),
 '5-III': dict(name='Rhombic pyramid', page='1972 p. 439', edges=E8,
   L=['c','c','c','c','a','b','d','b'],
   A=['pi/4-alpha','pi/4-alpha','pi/4+alpha','pi/4+alpha','2*pi/3','pi-beta','2*beta','pi-beta'],
   S='44*pi/12', n=6, var='One angle',
   adef=[('alpha','AB'),('beta','EB')], ldef=[('c','AB'),('a','EA'),('b','EB'),('d','EC')]),
 '5-IV': dict(name='Rhombic pyramid (1/3 of rhombohedron)', page='1972 p. 439', edges=E8,
   L=['a','a','a','a',None,None,None,None],
   A=['(pi-alpha)/2','alpha','alpha','(pi-alpha)/2','2*pi/3','pi/2','pi-alpha','pi/2'],
   S='44*pi/12', n=3, var='One angle',
   adef=[('alpha','BC')], ldef=[('a','AB')]),
 '5-V': dict(name='Truncated prism (1/2 of regular sphenoid)', page='1972 p. 440 (Table II part 2)', edges=E9,
   L=['sqrt(3)/2','1','sqrt(3)/2','sqrt(3)/2','1','sqrt(3)/2','2','1','1'],
   A=['pi/3','3*pi/4','pi/3','pi/3','3*pi/4','pi/3','pi/2','pi/4','pi/4'],
   S='46*pi/12', n=6, var='None', adef=[], ldef=[]),
 '5-VI-1': dict(name='Truncated prism (1/2 of 5-V)', page='1972 p. 440', edges=E9,
   L=['sqrt(3)/2','1','sqrt(3)/2','sqrt(3)/2','1','sqrt(2)/2','1','1/2+a','1/2-a'],
   A=['pi/3','3*pi/4','pi/3','pi/2-alpha','pi/2','pi/2+alpha','pi/2','pi/4','pi/4'],
   S='47*pi/12', n=12, var='One angle', adef=[('alpha','DE')], ldef=[('a','BE')]),
 '5-VI-0': dict(name='Rhombic pyramid (1/2 of 5-V)', page='1972 p. 440', edges=E9,
   L=['3/2','1','3/2','6/2','2','6/2','1','1','0'],
   Lalt=['sqrt(3)/2','1','sqrt(3)/2','sqrt(6)/2','sqrt(2)','sqrt(6)/2','1','1','0'],
   A=['pi/3','3*pi/4','pi/3','pi/3','pi/2','2*pi/3','pi/2','pi/4',None],
   S='44*pi/12', n=12, var='None', adef=[], ldef=[]),
 '5-VII': dict(name='Truncated prism (1/2 of 5-V)', page='1972 p. 440', edges=E9,
   L=['sqrt(2)/2','1/2','sqrt(3)/2','sqrt(2)/2','1/2','sqrt(3)/2','2','1','1'],
   A=['pi/2','3*pi/4','pi/3','pi/2','3*pi/4','pi/3','pi/4','pi/2','pi/4'],
   S='50*pi/12', n=12, var='None', adef=[], ldef=[]),
 '5-VIII-1': dict(name='Truncated prism (1/4 of trapezoidal prism)', page='1972 p. 440', edges=E9,
   L=['c','sqrt(c**2+d**2)','d','d','sqrt(c**2+d**2)','c','u+a','u+2*a','u'],
   A=['pi/2','beta','pi-alpha','alpha','pi-beta','pi/2','pi/2','pi/4','pi/4'],
   S='48*pi/12', n=8, var='One angle and one length',
   adef=[('beta','BC'),('alpha','DE')], ldef=[('c','AB'),('d','CA'),('u','CF'),('a','AD')]),
 '5-VIII-0': dict(name='Trapezoidal pyramid (1/4 of trapezoidal prism)', page='1972 p. 440', edges=E9,
   L=['c','sqrt(c**2+d**2)','d','d','sqrt(c**2+d**2)','c','u+a','u+2*a','0'],
   A=['pi/2','beta','pi-alpha','alpha','pi-beta','pi/2','pi/2','pi/4',None],
   S='48*pi/12', n=8, var='One angle',
   adef=[('beta','BC'),('alpha','DE')], ldef=[('c','AB'),('d','CA'),('u','=0'),('a','AD')]),
 '5-IX': dict(name='Trapezoidal pyramid (1/2 of special 5-III)', page='1972 p. 440', edges=E9,
   L=['c','b','b','2','sqrt(3)','sqrt(3)','2-a','a','0'],
   A=['pi/2','alpha','pi-alpha','pi/4','2*pi/3','2*pi/3','pi/4','pi/4',None],
   S='43*pi/12', n=12, var='One angle',
   adef=[('alpha','BC')], ldef=[('c','AB'),('b','BC'),('a','BE')]),
 '5-X': dict(name='Trapezoidal pyramid (1/2 of special 5-IV)', page='1972 p. 440', edges=E9,
   L=['c','b','b','sqrt(3)','sqrt(3)','2','sqrt(3)-a','a','0'],
   A=['pi/2','alpha','pi-alpha','pi/3','2*pi/3','pi/2','pi/3','pi/3',None],
   S='44*pi/12', n=6, var='One angle',
   adef=[('alpha','BC')], ldef=[('c','AB'),('b','BC'),('a','BE')]),
 '5-XI': dict(name='Truncated pyramid (1/2 of symmetric tetrahedron)', page='1974 p. 376 (Table II part 3)', edges=E9,
   L=['c-f','g','3*a/2','b/2','h','f','b','h','g'],
   A=['pi/2','beta','pi/3','pi-2*alpha','gamma','pi/2','alpha','pi-gamma','pi-beta'],
   S='52*pi/12-alpha', n=None, var='Two angles',
   adef=[('alpha','AD'),('beta','BC'),('gamma','EF')],
   ldef=[('a','CA'),('b','AD'),('f','FD'),('c','AB'),('g','BC'),('h','EF')],
   extra=[('Fig. 1: b^2 = e^2 + a^2 (e = 1)', 'b**2-(1+a**2)'), ('Fig. 1: c^2 = e^2 + 4a^2 (e = 1)', 'c**2-(1+4*a**2)')]),
 '5-XII': dict(name='Truncated prism (augmented sym. tetrahedron)', page='1974 p. 376', edges=E9,
   L=['b','b','c','b','c','b','3*a+h','h','h'],
   A=['alpha','pi-alpha','pi/2','pi/2','pi-alpha','alpha','pi/3','pi/3','pi/3'],
   S='48*pi/12', n=3, var='One angle and a length',
   adef=[('alpha','AB')], ldef=[('b','AB'),('c','CA'),('h','BE'),('a','AD')],
   extra=[('Fig. 2: b^2 = e^2 + a^2', 'b**2-(1+a**2)'), ('Fig. 2: c^2 = e^2 + 4a^2', 'c**2-(1+4*a**2)')]),
 '5-XIII-1': dict(name='Truncated prism (1/2 of 5-XII)', page='1974 p. 376', edges=E9,
   L=['b','b','c','f','g','f','(3*a+h)/2','h-k','k'],
   A=['alpha','pi-alpha','pi/2','beta','pi/2','pi-beta','pi/3','pi/3','pi/3'],
   S='48*pi/12', n=6, var='Two angles and a length',
   adef=[('alpha','AB'),('beta','DE')], ldef=[('b','AB'),('c','CA'),('f','DE'),('g','EF'),('k','CF'),('h','BE'),('a','AD')],
   extra=[('Fig. 2: b^2 = e^2 + a^2', 'b**2-(1+a**2)'), ('Fig. 2: c^2 = e^2 + 4a^2', 'c**2-(1+4*a**2)')]),
 '5-XIII-0': dict(name='Trapezoidal pyramid', page='1974 p. 376', edges=E9,
   L=['b','b','c','f','g','f','(3*a+h)/2','h','0'],
   A=['alpha','pi-alpha','pi/2','beta','pi/2','pi-beta','pi/3','pi/3',None],
   S='44*pi/12', n=6, var='Two angles',
   adef=[('alpha','AB'),('beta','DE')], ldef=[('b','AB'),('c','CA'),('f','DE'),('g','EF'),('h','BE'),('a','AD')],
   extra=[('Fig. 2: b^2 = e^2 + a^2', 'b**2-(1+a**2)'), ('Fig. 2: c^2 = e^2 + 4a^2', 'c**2-(1+4*a**2)')]),
 '5-XIV-1': dict(name='Truncated prism', page='1974 p. 376', edges=E9,
   L=['a','b','c','b','c','a','g','h','f'],
   A=['alpha','beta','gamma','pi-beta','pi-gamma','pi-alpha','pi/3','pi/3','pi/3'],
   S='48*pi/12', n=3, var='Three lengths',
   adef=[('alpha','AB'),('beta','BC'),('gamma','CA')], ldef=[('a','AB'),('b','BC'),('c','CA'),('g','AD'),('h','BE'),('f','CF')],
   extra=[('Fig. 3: sqrt(a^2-e^2)+sqrt(b^2-e^2) = sqrt(c^2-e^2)', 'sqrt(a**2-1)+sqrt(b**2-1)-sqrt(c**2-1)'),
          ('Fig. 3: g = 2 sqrt(a^2-e^2) + sqrt(b^2-e^2) + f', 'g-(2*sqrt(a**2-1)+sqrt(b**2-1)+f)'),
          ('Fig. 3: h = sqrt(a^2-e^2) + 2 sqrt(b^2-e^2) + f', 'h-(sqrt(a**2-1)+2*sqrt(b**2-1)+f)')]),
 '5-XIV-0': dict(name='Trapezoidal pyramid', page='1974 p. 376', edges=E9,
   L=['a','b','c','b','c','a','g','h','0'],
   A=['alpha','beta','gamma','pi-beta','pi-gamma','pi-alpha','pi/3','pi/3',None],
   S='44*pi/12', n=3, var='Two lengths',
   adef=[('alpha','AB'),('beta','BC'),('gamma','CA')], ldef=[('a','AB'),('b','BC'),('c','CA'),('g','AD'),('h','BE')],
   extra=[('Fig. 3 with f = 0: g = 2 sqrt(a^2-e^2) + sqrt(b^2-e^2)', 'g-(2*sqrt(a**2-1)+sqrt(b**2-1))'),
          ('Fig. 3 with f = 0: h = sqrt(a^2-e^2) + 2 sqrt(b^2-e^2)', 'h-(sqrt(a**2-1)+2*sqrt(b**2-1))')]),
}
NAMES = ['alpha','beta','gamma','xi','eta','a','b','c','d','s','u','f','g','h','k']
LOC = {n: sp.Symbol(n) for n in NAMES}
LOC['pi'] = sp.pi; LOC['sqrt'] = sp.sqrt
def S_(s): return sp.sympify(s, locals=LOC)

# ------------------------------------------------------------------ constructions
def symargs(f):
    @functools.wraps(f)
    def w(*a): return f(*[sp.sympify(x) for x in a])
    return w

R = sp.Rational
I3 = [[1,0,0],[0,1,0],[0,0,1]]
GP = [[R(1),R(1,2),0],[R(1,2),R(1),0],[0,0,R(1)]]     # equilateral-prism basis, e = 1

@symargs
def c_5I(b1, c1, c2, d1, d2, d3):
    A = (0,0,0); B = (b1,0,0); C = (c1,c2,0); d = (d1,d2,d3)
    return dict(A=A, B=B, C=C, D=tuple(A[i]+d[i] for i in range(3)), E=tuple(B[i]+d[i] for i in range(3)), F=tuple(C[i]+d[i] for i in range(3)))

@symargs
def c_5II(p, q, s, h0):
    return dict(A=(-p,0,-s*p), B=(0,q,0), C=(p,0,s*p), D=(-p,0,2*h0+s*p), E=(0,q,2*h0), F=(p,0,2*h0-s*p))

def rh_vectors(r, s): return (r,s,s), (s,r,s), (s,s,r)
def vadd(*vs): return tuple(sum(v[i] for v in vs) for i in range(3))

@symargs
def c_5III(r, s):
    u, v, w = rh_vectors(r, s); c = vadd(u, v, w)
    return dict(E=tuple(x/2 for x in c), A=(0,0,0), B=u, C=vadd(u, v), D=v)

@symargs
def c_5IV(r, s):
    u, v, w = rh_vectors(r, s)
    return dict(E=(0,0,0), A=vadd(u, v, w), B=vadd(w, u), C=w, D=vadd(w, v))

V5 = dict(A=(-1,0,0), B=(R(-1,2),R(1,2),R(1,2)), C=(R(-1,2),R(-1,2),R(1,2)), D=(1,0,0), E=(R(1,2),R(1,2),R(1,2)), F=(R(1,2),R(-1,2),R(1,2)))
@symargs
def c_5V(): return dict(V5)
@symargs
def c_5VI(k): return dict(A=V5['A'], B=V5['B'], C=V5['C'], D=(0,0,0), E=(k/2,R(1,2),R(1,2)), F=(-k/2,R(-1,2),R(1,2)))
@symargs
def c_5VII(): return dict(A=(-1,0,0), B=(R(-1,2),0,R(1,2)), C=(R(-1,2),R(1,2),R(1,2)), D=(1,0,0), E=(R(1,2),0,R(1,2)), F=(R(1,2),R(1,2),R(1,2)))

@symargs
def c_5VIII(h, cp, W):
    return dict(A=(0,0,0), B=(0,h,0), C=(h*cp,0,h), D=(W/2-h*cp/2,0,0), E=(W/2+h*cp/2,h,0), F=(W/2-h*cp/2,0,h))

@symargs
def c_5IX(a):
    return dict(A=(-1,1-a,-1), B=(1,-1+a,-1), C=(0,0,0), D=(-1,-1,-1), E=(1,-1,-1), F=(0,0,0))

U10, V10, W10 = (-1,1,1), (1,-1,1), (1,1,-1)
@symargs
def c_5X(t):
    D = vadd(W10, U10); E = W10
    return dict(A=tuple(D[i] + (1-t)*V10[i] for i in range(3)), B=tuple(E[i] + t*V10[i] for i in range(3)), C=(0,0,0), D=D, E=E, F=(0,0,0))

@symargs
def tetra1(a): return dict(A=(0,0,0), D=(1,0,a), Cp=(0,1,2*a), Dp=(0,0,3*a))
@symargs
def c_5XI(a, lam):
    T = tetra1(a)
    B = tuple(T['Cp'][i] + lam*(T['A'][i]-T['Cp'][i]) for i in range(3))
    F_ = tuple(T['D'][i] + lam*(T['Dp'][i]-T['D'][i]) for i in range(3))
    return dict(A=T['A'], B=B, C=(0,0,3*a/2), D=T['D'], E=tuple((T['D'][i]+T['Cp'][i])/2 for i in range(3)), F=F_)

@symargs
def c_5XII(a, h): return dict(A=(0,0,0), B=(1,0,a), C=(0,1,2*a), D=(0,0,3*a+h), E=(1,0,a+h), F=(0,1,2*a+h))
@symargs
def c_5XIII(a, h, k): return dict(A=(0,0,0), B=(1,0,a), C=(0,1,2*a), D=(0,0,(3*a+h)/2), E=(1,0,a+h-k), F=(0,1,2*a+k))
@symargs
def c_5XIV(p, q, f): return dict(A=(0,0,0), B=(1,0,p), C=(0,1,p+q), D=(0,0,2*p+q+f), E=(1,0,2*p+2*q+f), F=(0,1,p+q+f))

# ------------------------------------------------------------------ certificates
def lab_pts(L): return [Fv(L[k]) for k in sorted(L)]
def piece_from(L): return Piece([Fv(v) for v in L.values()])
def mapP(A, P): return Piece([A(p) for p in P.pts])

def rhombo_container(u, v, w):
    pts = []
    for e in itertools.product((0, 1), repeat=3):
        pts.append(tuple(e[0]*u[i] + e[1]*v[i] + e[2]*w[i] for i in range(3)))
    return pts

def prism_container(base, T):
    return list(base) + [add(b, (0, 0, T)) for b in base]

def cert_5I(par):
    L = c_5I(*par); P = piece_from(L)
    A, B, C, D = [Fv(L[k]) for k in 'ABCD']; d = sub(D, A)
    dd = dot(d, d)
    M = [[2*d[i]*d[j]/dd - (1 if i == j else 0) for j in range(3)] for i in range(3)]
    Rt = Aff(M, add(B, C))        # half-turn about an axis parallel to the lateral edges
    pieces = [P, mapP(Rt, P)]
    lat = [sub(B, A), sub(C, A), d]
    ctr2 = add(add(B, C), sub(D, A))   # point reflection x -> (A + B + C + d) - x ... with A = 0
    Pr = Aff([[-1,0,0],[0,-1,0],[0,0,-1]], ctr2)
    pieces_g = [P, mapP(Pr, P)]
    cont = rhombo_container(sub(B, A), sub(C, A), d)
    return dict(ref=P, pieces=pieces, lattice=lat, G=I3, containers=[],
                extra_cert=dict(name="Goldberg's n = 2: prism + its point reflection fill the parallelepiped",
                                pieces=pieces_g, container=cont),
                text='period = 2 prisms: P and its half-turn about an axis parallel to the lateral edges (columns of directly congruent prisms)')

def cert_5II(par):
    p, q, s, h0 = [F(x) for x in par]
    L = c_5II(*par); P = piece_from(L)
    Hh = Aff([[1,0,0],[0,-1,0],[0,0,-1]], (0,0,2*h0))
    Sc = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,2*h0))
    pieces = [P, mapP(Hh, P), mapP(Sc, P), mapP(Sc*Hh, P)]
    lat = [(p,q,0), (p,-q,0), (0,0,4*h0)]
    base = [(-p,0,-s*p), (0,q,0), (p,0,s*p), (0,-q,0)]
    cont = prism_container(base, 4*h0)
    return dict(ref=P, pieces=pieces, lattice=lat, G=I3, containers=[('parallelepiped (rhombic prism, parallel slanted ends)', cont, [0,1,2,3], 4)],
                text='doubly truncated rhombic prism Q = P + half-turn H(P); Q + its 180-degree screw image fill a rhombic parallelepiped')

def rot_cyc(): return Aff([[0,0,1],[1,0,0],[0,1,0]], (0,0,0))

def cert_5III(par):
    r, s = par; u, v, w = [Fv(x) for x in rh_vectors(r, s)]; c = add(add(u, v), w)
    P = piece_from(c_5III(r, s))
    Ro = rot_cyc(); Hh = Aff([[0,-1,0],[-1,0,0],[0,0,-1]], c)
    G_ = [IDENT, Ro, Ro*Ro, Hh, Hh*Ro, Hh*Ro*Ro]
    pieces = [mapP(g, P) for g in G_]
    return dict(ref=P, pieces=pieces, lattice=[u, v, w], G=I3, containers=[('rhombohedron', rhombo_container(u, v, w), list(range(6)), 6)],
                text='rhombohedron exploded from its centre into 6 face pyramids')

def cert_5IV(par):
    r, s = par; u, v, w = [Fv(x) for x in rh_vectors(r, s)]
    P = piece_from(c_5IV(r, s)); Ro = rot_cyc()
    pieces = [P, mapP(Ro, P), mapP(Ro*Ro, P)]
    return dict(ref=P, pieces=pieces, lattice=[u, v, w], G=I3, containers=[('rhombohedron', rhombo_container(u, v, w), [0,1,2], 3)],
                text='rhombohedron = 3 pyramids from one 3-fold vertex to the 3 faces at the other')

T0 = [(-1,0,0), (1,0,0), (0,-1,1), (0,1,1)]
T0F = [Fv(x) for x in T0]
BCC_LAT = [(2,0,0), (0,2,0), (1,1,1)]

def bcc_tetra():
    """the Sommerville No. 1 (disphenoid) honeycomb: tetrahedra of one period of the BCC lattice, as affine images of T0"""
    a0 = Fv((-1,0,0)); ex = [Fv(e) for e in [(1,0,0),(0,1,0),(0,0,1)]]
    tets = []
    for i in range(3):
        for j in range(3):
            if j == i: continue
            k = 3 - i - j
            for sg in (1, -1):
                m = add(a0, ex[i])
                b = add(m, scl(sg, ex[j]))
                tets.append([a0, add(a0, scl(2, ex[i])), sub(b, ex[k]), add(b, ex[k])])
    Lm = [[Fr(BCC_LAT[c][r]) for c in range(3)] for r in range(3)]
    Mi = inv3(Lm)
    seen = {}; out = []
    import math
    for t in tets:
        g = tuple(sum(p[c] for p in t) / 4 for c in range(3))
        lc = mat_vec(Mi, g); m = [math.floor(x) for x in lc]
        sh = tuple(sum(m[q] * BCC_LAT[q][c] for q in range(3)) for c in range(3))
        tt = [sub(p, sh) for p in t]
        key = frozenset(tt)
        if key in seen: continue
        seen[key] = 1
        A = aff_from_points(T0F, tt)
        if A.det() < 0:
            tt = [tt[0], tt[1], tt[3], tt[2]]; A = aff_from_points(T0F, tt)
        out.append(A)
    return out

HT0 = Aff([[0,1,0],[1,0,0],[0,0,-1]], (0,0,1))    # half-turn of T0 exchanging its two edges of length 2

def cert_sphenoid(subpieces, P, text):
    maps = bcc_tetra()
    assert len(maps) == 6
    pieces = [mapP(A, S) for A in maps for S in subpieces]
    return dict(ref=P, pieces=pieces, lattice=[Fv(v) for v in BCC_LAT], G=I3, containers=[], text=text)

def cert_5V(par):
    P = piece_from(c_5V())
    return cert_sphenoid([P, mapP(HT0, P)], P, 'Sommerville No. 1 honeycomb (BCC); each sphenoid halved by the plane midway between its two edges of length 2')

def cert_5VI(par):
    k, = par
    P = piece_from(c_5VI(k))
    V = Piece([Fv(x) for x in V5.values()])
    chk = Piece(clip(V.pts, (1, -F(k), 0), 0))
    assert set(chk.pts) == set(P.pts), 'piece is not 5-V cut by x = k y'
    Rz = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,0))
    sub_ = [P, mapP(Rz, P)]
    sub_ = sub_ + [mapP(HT0, S) for S in sub_]
    return cert_sphenoid(sub_, P, 'Sommerville No. 1 honeycomb; each 5-V halved by a plane through its 2-fold axis (x = k y)')

def cert_5VII(par):
    P = piece_from(c_5VII())
    V = Piece([Fv(x) for x in V5.values()])
    chk = Piece(clip(V.pts, (0, -1, 0), 0))
    assert set(chk.pts) == set(P.pts)
    Rz = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,0))
    sub_ = [P, mapP(Rz, P)]
    sub_ = sub_ + [mapP(HT0, S) for S in sub_]
    return cert_sphenoid(sub_, P, 'Sommerville No. 1 honeycomb; each 5-V halved by its mirror plane y = 0 (the halves are also directly congruent)')

def cert_5VIII(par):
    h, cp, W = [F(x) for x in par]
    L = c_5VIII(*par); P = piece_from(L)
    Z = [((-1,0,cp),0), ((1,0,cp),W), ((0,-1,0),0), ((0,1,0),h), ((0,0,-1),0), ((0,0,1),h)]
    ab = ((1,-cp,0), W/2 - h*cp/2)
    HL = Z + [ab]; HR = Z + [(scl(-1, ab[0]), -ab[1])]
    p1 = Piece(from_halfspaces(HL + [((0,1,1),h)]))
    p2 = Piece(from_halfspaces(HL + [((0,-1,-1),-h)]))
    p3 = Piece(from_halfspaces(HR + [((0,1,-1),0)]))
    p4 = Piece(from_halfspaces(HR + [((0,-1,1),0)]))
    assert set(p1.pts) == set(P.pts), 'labelled piece differs from the cut'
    Rt = Aff([[-1,0,0],[0,1,0],[0,0,-1]], (2*W - h*cp, 0, h))
    pieces = [p1, p2, p3, p4] + [mapP(Rt, q) for q in (p1, p2, p3, p4)]
    lat = [(2*W-2*h*cp,0,0), (h*cp,0,h), (0,h,0)]
    cont = [(0,0,0),(2*W-2*h*cp,0,0),(h*cp,0,h),(2*W-h*cp,0,h),(0,h,0),(2*W-2*h*cp,h,0),(h*cp,h,h),(2*W-h*cp,h,h)]
    return dict(ref=P, pieces=pieces, lattice=lat, G=I3, containers=[('parallelogram prism (2 trapezoidal prisms)', cont, list(range(8)), 8)],
                text='isosceles-trapezoid prism with square end view; AB cut (vertical, through the centre, at angle theta) gives 2 congruent hexahedra; each hexahedron halved through its own 2-fold axis by a diagonal plane of the end square')

def rotations_to_faces():
    mats = []
    for perm in itertools.permutations(range(3)):
        for sg in itertools.product((1, -1), repeat=3):
            M = [[0]*3 for _ in range(3)]
            for i in range(3): M[i][perm[i]] = sg[i]
            if det3(*M) == 1: mats.append(M)
    out = {}
    for M in mats:
        img = tuple(M[i][2] * -1 for i in range(3))
        if img not in out: out[img] = Aff(M, (0,0,0))
    assert len(out) == 6
    return list(out.values())

def cert_5IX(par):
    a, = par
    L = c_5IX(a); P = piece_from(L)
    pyr = [Fv(x) for x in [(0,0,0),(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1)]]
    n, c = plane_through(Fv(L['C']), Fv(L['A']), Fv(L['B']), Fv(L['D']))
    h1 = Piece(clip(pyr, n, c)); assert set(h1.pts) == set(P.pts)
    h2 = Piece(clip(pyr, scl(-1, n), -c))
    pieces = [mapP(Rm, q) for Rm in rotations_to_faces() for q in (h1, h2)]
    cont = [Fv(x) for x in itertools.product((-1, 1), repeat=3)]
    return dict(ref=P, pieces=pieces, lattice=[(2,0,0),(0,2,0),(0,0,2)], G=I3, containers=[('cube', cont, list(range(12)), 12)],
                text='cube exploded from its centre into 6 square pyramids, each cut through apex and altitude')

def cert_5X(par):
    t, = par
    L = c_5X(t); P = piece_from(L)
    u, v, w = [Fv(x) for x in (U10, V10, W10)]
    pyr = [Fv((0,0,0)), w, add(w, u), add(add(w, u), v), add(w, v)]
    n, c = plane_through(Fv(L['C']), Fv(L['A']), Fv(L['B']), Fv(L['D']))
    h1 = Piece(clip(pyr, n, c)); assert set(h1.pts) == set(P.pts)
    h2 = Piece(clip(pyr, scl(-1, n), -c))
    Ro = rot_cyc()
    pieces = [mapP(g, q) for g in (IDENT, Ro, Ro*Ro) for q in (h1, h2)]
    return dict(ref=P, pieces=pieces, lattice=[u, v, w], G=I3, containers=[('rhombohedron', rhombo_container(u, v, w), list(range(6)), 6)],
                text='special 5-IV (rhombohedron of edge sqrt3, two Sommerville No. 1) cut through apex and altitude')

PREF = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (1,1,0))    # half-turn about the vertical line through the midpoint of O2 O3

def column_cert(P, subs, S, T, base, p_expect, text, G=GP):
    up = [mapP(IDENT, q) for q in subs]
    k1 = [mapP(S, q) for q in subs]; k2 = [mapP(S*S, q) for q in subs]
    up = up + k1 + k2
    pieces = up + [mapP(PREF, q) for q in up]
    lat = [(1,0,0), (0,1,0), (0,0,T)]
    cont = prism_container(base, T)
    cs = [('triangular prism (one screw period of the column)', cont, list(range(len(up))), p_expect)] if p_expect else []
    return dict(ref=P, pieces=pieces, lattice=lat, G=G, containers=cs, text=text)

def cert_5XI(par):
    a, lam = [F(x) for x in par]
    L = c_5XI(*par); P = piece_from(L)
    T = tetra1(par[0]); Tp = [Fv(T[k]) for k in ('A','D','Cp','Dp')]
    n, c = plane_through(Fv(L['C']), Fv(L['E']), Fv(L['B']), Fv(L['A']))
    assert dot(n, Fv(L['F'])) == c, 'F not on the cut plane'
    h1 = Piece(clip(Tp, n, c)); assert set(h1.pts) == set(P.pts)
    Hx = aff_from_points(Tp, [Tp[3], Tp[2], Tp[1], Tp[0]])
    h2 = mapP(Hx, h1)
    S = Aff([[-1,-1,0],[1,0,0],[0,0,1]], (1,0,a))
    out = column_cert(P, [h1, h2], S, 3*a, Tp[:3], 6,
                      'family-1 tetrahedra (Goldberg 1974a) in screw columns of an equilateral prism; each tetrahedron halved through its 2-fold axis X-X')
    return out

def cert_5XII(par):
    a, h = [F(x) for x in par]
    P = piece_from(c_5XII(*par))
    S = Aff([[-1,-1,0],[1,0,0],[0,0,1]], (1,0,a+h))
    base = [Fv(x) for x in [(0,0,0),(1,0,par[0]),(0,1,2*par[0])]]
    return column_cert(P, [P], S, 3*(a+h), base, 3, 'three 5-XII in each screw period (120 degrees, a + h) of an equilateral prism column')

def cert_5XIII(par):
    a, h, k = [F(x) for x in par]
    L = c_5XIII(*par); P = piece_from(L)
    big = [Fv(v) for v in c_5XII(par[0], par[1]).values()]
    bl = c_5XII(par[0], par[1])
    n, c = plane_through(Fv(L['D']), Fv(L['E']), Fv(L['F']) if k != 0 else Fv(L['C']), Fv(L['A']))
    if k == 0:   # plane through D, E and C
        n, c = plane_through(Fv(L['D']), Fv(L['E']), Fv(L['C']), Fv(L['A']))
        # A lies on no ambiguity: choose side containing A
    h1 = Piece(clip(big, n, c)); assert set(h1.pts) == set(P.pts), (h1.pts, P.pts)
    src = [Fv(bl[x]) for x in 'ABCD']; dst = [Fv(bl[x]) for x in 'DFEA']
    Hy = aff_from_points(src, dst)
    assert set(mapP(Hy, Piece(big)).pts) == set(Piece(big).pts)
    h2 = mapP(Hy, h1)
    S = Aff([[-1,-1,0],[1,0,0],[0,0,1]], (1,0,a+h))
    base = [Fv(x) for x in [(0,0,0),(1,0,par[0]),(0,1,2*par[0])]]
    return column_cert(P, [h1, h2], S, 3*(a+h), base, 6, '5-XII columns; each 5-XII halved through its 2-fold axis Y-Y')

def cert_5XIV(par):
    p, q, f = [F(x) for x in par]
    P = piece_from(c_5XIV(*par))
    S = Aff([[0,1,0],[-1,-1,0],[0,0,1]], (0,1,p+q+f))
    base = [Fv(x) for x in [(0,0,0),(1,0,par[0]),(0,1,par[0]+par[1])]]
    return column_cert(P, [P], S, 3*(p+q+f), base, 3, 'three congruent truncated prisms per screw period of an equilateral prism column (Goldberg 1974 Sec. 4)')

# ------------------------------------------------------------------ entry list: construction, symbols, representatives
sy = sp.symbols
ENTRIES = [
 ('5-I', c_5I, sy('b1 c1 c2 d1 d2 d3', positive=True), [(4,1,3,1,1,3), (5,2,2,-1,2,5)], cert_5I, I3,
   'oblique triangular prism ABC-DEF, lateral vector d; A = 0, B = (b1,0,0), C = (c1,c2,0)'),
 ('5-II-1', c_5II, sy('p q s h0', positive=True), [(2,1,R(1,4),R(3,2)), (3,2,R(1,3),2)], cert_5II, I3,
   'rhombic prism (half-diagonals p, q), bottom plane z = s x, top plane z = 2 h0 - s x (image of the bottom under the half-turn H); halved by the diagonal plane y = 0'),
 ('5-II-0', lambda p, q, s: c_5II(p, q, s, s*p), sy('p q s', positive=True), [(2,1,R(1,4)), (3,2,R(1,3))],
   lambda par: cert_5II((par[0], par[1], par[2], par[2]*par[0])), I3, '5-II-1 with u = 0 (h0 = s p)'),
 ('5-III', c_5III, sy('r s'), [(3,1), (3,-1)], cert_5III, I3,
   'rhombohedron u = (r,s,s), v = (s,r,s), w = (s,s,r); apex E = centre, base = face at the 3-fold vertex A = O'),
 ('5-IV', c_5IV, sy('r s'), [(3,1), (3,-1)], cert_5IV, I3,
   'same rhombohedron; apex E = O, base = face w + span(u,v) at the opposite 3-fold vertex A = u+v+w'),
 ('5-V', c_5V, (), [(), ()], cert_5V, I3, 'Sommerville No. 1 (-1,0,0),(1,0,0),(0,+-1,1) cut by z = 1/2; the half with the edge of length 2 along x'),
 ('5-VI-1', c_5VI, (sy('k', positive=True),), [(R(1,3),), (R(3,5),)], cert_5VI, I3, '5-V cut by the plane x = k y through its 2-fold axis; a = k/2'),
 ('5-VI-0', lambda: c_5VI(1), (), [(), ()], lambda par: cert_5VI((1,)), I3, '5-VI-1 with k = 1 (a = 1/2)'),
 ('5-VII', c_5VII, (), [(), ()], cert_5VII, I3, '5-V cut by its mirror plane y = 0'),
 ('5-VIII-1', c_5VIII, sy('h cp W', positive=True), [(1,R(1,2),4), (2,R(1,3),5)], cert_5VIII, I3,
   'trapezoid prism: 0<=y<=h, 0<=z<=h, z cp <= x <= W - z cp (cp = cot theta); piece = {x <= W/2 + (y-h/2) cp, y + z <= h}'),
 ('5-VIII-0', lambda h, cp: c_5VIII(h, cp, 3*h*cp), sy('h cp', positive=True), [(1,R(1,2)), (2,R(1,3))],
   lambda par: cert_5VIII((par[0], par[1], 3*par[0]*par[1])), I3, '5-VIII-1 with u = 0 (W = 3 h cp)'),
 ('5-IX', c_5IX, (sy('a', positive=True),), [(R(1,2),), (R(1,3),)], cert_5IX, I3,
   'cube [-1,1]^3, pyramid apex 0 over the face z = -1, cut by the vertical plane through 0, A, B'),
 ('5-X', c_5X, (sy('t', positive=True),), [(R(1,4),), (R(2,5),)], cert_5X, I3,
   'rhombohedron u = (-1,1,1), v = (1,-1,1), w = (1,1,-1); pyramid apex 0 over the face w + span(u,v); cut through apex and altitude; a = t sqrt3'),
 ('5-XI', c_5XI, sy('a lam', positive=True), [(R(1,2),R(1,3)), (R(2,3),R(3,5))], cert_5XI, GP,
   'family-1 tetrahedron A(O1,0), D(O2,a), C\'(O3,2a), D\'(O1,3a) in the equilateral prism (e = 1); cut by the plane through its axis X-X meeting AC\' at B (C\'B = lam c)'),
 ('5-XII', c_5XII, sy('a h', positive=True), [(R(1,2),1), (R(1,3),R(1,2))], cert_5XII, GP,
   'family-1 tetrahedron with AD\' lengthened by h and BE\', CF\' of length h added'),
 ('5-XIII-1', c_5XIII, sy('a h k', positive=True), [(R(1,2),1,R(1,3)), (R(1,3),R(1,2),R(1,8))], cert_5XIII, GP,
   '5-XII cut by the plane through its axis Y-Y meeting BE\' at E (BE = h - k) and CF\' at F (CF = k)'),
 ('5-XIII-0', lambda a, h: c_5XIII(a, h, 0), sy('a h', positive=True), [(R(1,2),1), (R(1,3),R(1,2))],
   lambda par: cert_5XIII((par[0], par[1], 0)), GP, '5-XIII-1 with k = 0'),
 ('5-XIV-1', c_5XIV, sy('p q f', positive=True), [(R(1,2),1,R(1,3)), (R(1,3),R(1,2),R(1,4))], cert_5XIV, GP,
   'equilateral prism e = 1; A(O1,0), B(O2,p), C(O3,p+q), F(O3,p+q+f), D(O1,2p+q+f), E(O2,2p+2q+f); p = sqrt(a^2-e^2), q = sqrt(b^2-e^2)'),
 ('5-XIV-0', lambda p, q: c_5XIV(p, q, 0), sy('p q', positive=True), [(R(1,2),1), (R(1,3),R(1,2))],
   lambda par: cert_5XIV((par[0], par[1], 0)), GP, '5-XIV-1 with f = 0'),
]

# ------------------------------------------------------------------ table check
def table_check(key, labels, G):
    g = GOLD[key]
    P = Piece([Fv(v) for v in labels.values()])
    idx = {k: P.pts.index(Fv(v)) for k, v in labels.items()}
    Gf = [[Fr(str(x)) for x in r] for r in G]
    Gi = inv3(Gf)
    ours_L, ours_c = {}, {}
    for e in g['edges']:
        i, j = idx[e[0]], idx[e[1]]
        ours_L[e] = sym_len(Gf, P.pts[i], P.pts[j])
        ours_c[e] = None if i == j else dihedral_cos(Gf, Gi, P, i, j)
    ed = [e for e in g['edges'] if ours_c[e] is not None]
    cls, basis = classify_angles([ours_c[e] for e in ed])
    Tsym = [sp.Symbol('T%d' % (b+1)) for b in range(len(basis))]
    lin = {}
    for e, (terms, r) in zip(ed, cls):
        lin[e] = sum(q*Tsym[b] for b, q in terms) + r*sp.pi
    # symbols from defining cells
    sub_a = {}
    for s, cell in g['adef']:
        expr = S_(g['A'][g['edges'].index(cell)]).subs(sub_a)
        sol = sp.solve(sp.Eq(expr, lin[cell]), LOC[s]); assert len(sol) == 1
        sub_a[LOC[s]] = sol[0]
    sub_l = {}
    for s, cell in g['ldef']:
        if cell.startswith('='):
            sub_l[LOC[s]] = S_(cell[1:]); continue
        expr = S_(g['L'][g['edges'].index(cell)]).subs(sub_l)
        sol = sp.solve(sp.Eq(expr, ours_L[cell]), LOC[s])
        sol = [x for x in sol if sp.N(x) == sp.N(x)]
        assert len(sol) >= 1, (key, s, cell)
        sub_l[LOC[s]] = sol[0]
    defA = {c for _, c in g['adef']}; defL = {c for _, c in g['ldef']}
    rows = []
    nmatch = nmis = 0
    def chk_len(row):
        out = []
        for e, ls in zip(g['edges'], row):
            if ls is None: out.append(('not given', None)); continue
            ex = S_(ls).subs(sub_l)
            ok = is_zero(sp.simplify(ex - ours_L[e]))
            out.append(('MATCH' if ok else 'DIFFERS', ex))
        return out
    lres = chk_len(g['L'])
    lalt = chk_len(g['Lalt']) if 'Lalt' in g else None
    for t, e in enumerate(g['edges']):
        a_s = g['A'][t]
        if a_s is None:
            av = 'MATCH (no edge)' if ours_c[e] is None else 'DIFFERS (edge exists)'
            aex = None
        else:
            aex = sp.expand(S_(a_s).subs(sub_a))
            ok = sp.expand(aex - lin[e]) == 0 if ours_c[e] is not None else False
            if ok: av = 'MATCH'
            else:
                num_ok = abs(sp.N(aex.subs({Tsym[b]: sp.acos(basis[b]) for b in range(len(basis))}) - sp.acos(ours_c[e]), 30)) < 1e-20 if ours_c[e] is not None else False
                av = 'DIFFERS' + (' (numerically equal: unrecognised relation)' if num_ok else '')
        lv = lres[t][0]
        for v in (av, lv):
            if v.startswith('MATCH'): nmatch += 1
            elif v.startswith('DIFFERS'): nmis += 1
        rows.append(dict(edge=e, printed_length=g['L'][t], length_ours=str(sp.nsimplify(ours_L[e])), length_verdict=lv + (' (defining cell)' if e in defL else ''),
                         length_alt=(lalt[t][0] if lalt else None),
                         printed_angle=a_s, angle_ours=('-' if ours_c[e] is None else str(lin[e])), angle_ours_cos=(None if ours_c[e] is None else str(ours_c[e])),
                         angle_verdict=av + (' (defining cell)' if e in defA else '')))
    # angle sums
    printed_S = sp.expand(S_(g['S']).subs(sub_a))
    row_sum = sp.expand(sum(S_(a) for a in g['A'] if a is not None))
    row_vs_printed = sp.simplify(row_sum - S_(g['S'])) == 0
    our_sum = sp.expand(sum(lin[e] for e in ed))
    sum_ok = sp.expand(our_sum - printed_S) == 0
    # extra relations
    extras = []
    for desc, ex in g.get('extra', []):
        z = S_(ex).subs(sub_l)
        extras.append(dict(relation=desc, verdict='MATCH' if is_zero(sp.simplify(z)) else 'DIFFERS', value=str(sp.nsimplify(sp.simplify(z)))))
    # Dehn invariant
    coeff = [sp.Integer(0)] * len(basis)
    for e, (terms, r) in zip(ed, cls):
        for b, q in terms: coeff[b] += q * ours_L[e]
    coeff = [sp.nsimplify(sp.simplify(c)) for c in coeff]
    dehn_zero = all(is_zero(c) for c in coeff)
    return dict(rows=rows, n_match=nmatch, n_differ=nmis,
                basis={str(Tsym[b]): 'acos(%s)' % basis[b] for b in range(len(basis))},
                symbols_angles={str(k): str(v) for k, v in sub_a.items()}, symbols_lengths={str(k): str(sp.nsimplify(v)) for k, v in sub_l.items()},
                sum_printed=g['S'], sum_ours=str(our_sum), sum_verdict='MATCH' if sum_ok else 'DIFFERS',
                his_row_adds_to_printed_sum=row_vs_printed, his_row_sum=str(row_sum),
                extras=extras,
                dehn=dict(classes={str(Tsym[b]): str(coeff[b]) for b in range(len(basis))}, zero=dehn_zero,
                          text=' + '.join('(%s) (x) %s' % (coeff[b], Tsym[b]) for b in range(len(basis))) or '0 (all dihedral angles rational multiples of pi)'),
                n_faces=len(P.faces), face_sizes=sorted(len(f['verts']) for f in P.faces), n_vertices=len(P.pts))

def symbolic_check(key, cfun, syms, rep, G):
    """construction with free parameters as symbols: every face planar identically; equal-letter lengths equal identically"""
    g = GOLD[key]
    Ls = cfun(*syms) if syms else cfun()
    Ln = cfun(*rep) if syms else cfun()
    P = Piece([Fv(v) for v in Ln.values()])
    labs = {}
    for k, v in Ln.items():
        labs.setdefault(Fv(v), []).append(k)
    faces_ok = True
    for f in P.faces:
        ks = [labs[P.pts[i]][0] for i in f['verts']]
        if len(ks) > 3:
            p0 = Ls[ks[0]]
            for extra in ks[3:]:
                M = sp.Matrix([[Ls[ks[t]][i] - p0[i] for i in range(3)] for t in (1, 2)] + [[Ls[extra][i] - p0[i] for i in range(3)]])
                if sp.simplify(M.det()) != 0: faces_ok = False
    Gs = sp.Matrix(G)
    def L2(e):
        d = sp.Matrix([Ls[e[0]][i] - Ls[e[1]][i] for i in range(3)])
        return sp.expand((d.T * Gs * d)[0])
    groups = {}
    for e, ls in zip(g['edges'], g['L']):
        if ls is None or ls == '0': continue
        groups.setdefault(ls, []).append(e)
    eq = []
    for ls, es in groups.items():
        if len(es) > 1:
            same = all(sp.simplify(L2(es[0]) - L2(e)) == 0 for e in es[1:])
            eq.append(dict(letter=ls, edges=es, identically_equal=same))
    return dict(faces_planar_for_all_parameters=faces_ok, equal_letter_lengths=eq,
                coords={k: [str(sp.simplify(x)) for x in v] for k, v in Ls.items()})

# ------------------------------------------------------------------ claims in Goldberg's text (1972 p. 441)
def text_claims():
    out = []
    # (1) "The trapezoid base of 5-II-0 can be made into a square": the base ABED has parallel sides AD = 2a, BE = a (table and construction)
    p, q, s = sp.symbols('p q s', positive=True)
    L = c_5II(p, q, s, s*p)
    AD = sp.simplify(L['D'][2] - L['A'][2]); BE = sp.simplify(L['E'][2] - L['B'][2])
    out.append(dict(claim='1972 p. 441: "The trapezoid base of 5-II-0 can be made into a square"',
                    check='parallel sides of the base ABED for every member: AD = %s, BE = %s, ratio %s' % (AD, BE, sp.simplify(AD/BE)),
                    verdict='NOT POSSIBLE (ratio 2 : 1 for all parameters)'))
    # (2) cube-centre square pyramid (base 2, apex edges sqrt3) is the member r = 2, s = 0 of 5-III
    L = c_5III(2, 0); P = piece_from(L)
    d = lambda a, b: sp.sqrt(sum((sp.sympify(L[a][i]) - sp.sympify(L[b][i]))**2 for i in range(3)))
    out.append(dict(claim='1972 p. 441: square pyramid of type 5-III, base edges 2, edges from the apex sqrt3',
                    check='5-III with u, v, w = 2 e1, 2 e2, 2 e3: base %s, apex edges %s' % ([str(d(x, y)) for x, y in ('AB','BC','CD','DA')], [str(d('E', x)) for x in 'ABCD']),
                    verdict='MATCH'))
    # (3) special 5-IV: base edges sqrt3, apex edges 2, sqrt3, 2, sqrt3, made of two Sommerville No. 1
    L = c_5IV(-1, 1)
    d = lambda a, b: sp.sqrt(sum((sp.sympify(L[a][i]) - sp.sympify(L[b][i]))**2 for i in range(3)))
    tet = ['E', 'C', 'B', 'A']   # O, w, w+u, u+v+w
    el = sorted([str(d(x, y)) for x, y in itertools.combinations(tet, 2)])
    tet2 = ['E', 'C', 'D', 'A']
    el2 = sorted([str(d(x, y)) for x, y in itertools.combinations(tet2, 2)])
    out.append(dict(claim='1972 p. 441: rhombic pyramid 5-IV from two Sommerville No. 1, base sqrt3, apex edges 2, sqrt3, 2, sqrt3',
                    check='rhombohedron (-1,1,1),(1,-1,1),(1,1,-1): base %s, apex edges %s; split by the base diagonal C-A: tetrahedra edges %s and %s (Sommerville No. 1: 2, 2 opposite, four sqrt3)' % (
                        [str(d(x, y)) for x, y in ('AB','BC','CD','DA')], [str(d('E', x)) for x in 'ABCD'], el, el2),
                    verdict='MATCH' if el == el2 == sorted(['2', '2', 'sqrt(3)', 'sqrt(3)', 'sqrt(3)', 'sqrt(3)']) else 'DIFFERS'))
    # (4) 5-VI-0 named "Rhombic pyramid": its only quadrilateral face ABED
    L = c_5VI(1)
    d = lambda a, b: sp.sqrt(sum((sp.sympify(L[a][i]) - sp.sympify(L[b][i]))**2 for i in range(3)))
    sides = [str(d(x, y)) for x, y in ('AB', 'BE', 'ED', 'DA')]
    out.append(dict(claim='1972 p. 440: 5-VI-0 "Rhombic pyramid"; p. 441 "the rhombic base of 5-VI can be made into a square"',
                    check='quadrilateral face ABED of 5-VI-0 has sides %s (a parallelogram); 5-VI-0 has no free parameter, so it cannot be made into anything; 5-VI-1 is a truncated prism, not a pyramid' % sides,
                    verdict='NOT A RHOMBUS'))
    out.append(trd_trapezoid_pyramid_check())
    return out

def trd_trapezoid_pyramid_check():
    """Our TRD trapezoid pyramid (study 2026-12-04-torus-sat-batch, half of shape (c) by its mirror plane through A, F, G) against
    the true 5-II-0 construction with alpha = 120 degrees.  TRD frame Gram matrix: e1.e1 = e2.e2 = 1/9, e1.e2 = 1/18, e3.e3 = 1/24
    (read off the 'true' coordinates printed in that study's shape_table.txt)."""
    Gt = [[Fr(1,9), Fr(1,18), 0], [Fr(1,18), Fr(1,9), 0], [0, 0, Fr(1,24)]]
    trd = {'A': (0,0,0), 'B': (1,-2,-1), 'C': (1,-2,1), 'F': (2,-1,-2), 'G': (2,-1,2)}
    T = Piece([tuple(Fr(x) for x in v) for v in trd.values()])
    # 5-II-0 with rhombus angle alpha = 2 pi/3 at A0, C0 (q = sqrt3 p) in the metric diag(1, 3, 1) (second coordinate = y / sqrt3),
    # p^2 = 1/12, s^2 = 1/2: the coordinates are irrational, so compare squared distances exactly in sympy
    p = sp.sqrt(sp.Rational(1, 12)); s_ = sp.sqrt(sp.Rational(1, 2)); q = sp.sqrt(3)*p
    L = c_5II(p, q, s_, s_*p)
    pts = uniq([tuple(sp.nsimplify(x) for x in L[k]) for k in 'ABCDE'])
    Dg = sorted([sp.nsimplify(sp.expand(sum((a[i]-b[i])**2 for i in range(3)))) for a, b in itertools.combinations(pts, 2)])
    Dt = sorted([sp.Rational(str(d2(Gt, a, b))) for a, b in itertools.combinations(T.pts, 2)])
    # full bijection test (distance-preserving vertex map)
    names_g = 'ABCDE'; P5 = [tuple(sp.nsimplify(x) for x in L[k]) for k in names_g]
    names_t = list(trd)
    found = None
    for perm in itertools.permutations(range(5)):
        if all(sp.expand(sum((P5[i][c]-P5[j][c])**2 for c in range(3)) - sp.Rational(str(d2(Gt, trd[names_t[perm[i]]], trd[names_t[perm[j]]])))) == 0
               for i, j in itertools.combinations(range(5), 2)):
            found = {names_g[i]: names_t[perm[i]] for i in range(5)}; break
    return dict(claim='step 2a (2026-12-05-residual-goldberg) said the TRD trapezoid pyramid is not one of the tabulated pentahedra, reading the printed 5-II-0 cells DE, EF, FD',
                check='true 5-II-0 (alpha = 120 deg, p^2 = 1/12, s^2 = 1/2) squared distances %s; TRD pyramid %s; vertex map %s' % ([str(x) for x in Dg], [str(x) for x in Dt], found),
                verdict='CONGRUENT: the TRD trapezoid pyramid is Goldberg 5-II-0 with alpha = 120 deg' if found else 'NOT CONGRUENT')

# ------------------------------------------------------------------ main
def main():
    os.makedirs(DATA, exist_ok=True)
    results = {}
    final = True
    only = sys.argv[1:]
    for key, cfun, syms, reps, cfn, G, desc in ENTRIES:
        if only and key not in only: continue
        print('=' * 100); print(key, GOLD[key]['name'], '|', desc); sys.stdout.flush()
        rec = dict(symbol=key, goldberg_name=GOLD[key]['name'], source=GOLD[key]['page'], construction=desc,
                   parameters=[str(s) for s in syms], independent_variables_printed=GOLD[key]['var'], metric_G=[[str(x) for x in r] for r in G])
        rec['symbolic'] = symbolic_check(key, cfun, syms, reps[0], G)
        print('  symbolic: faces planar for all parameters:', rec['symbolic']['faces_planar_for_all_parameters'],
              '| equal-letter lengths:', [(d['letter'], d['identically_equal']) for d in rec['symbolic']['equal_letter_lengths']])
        tcs = []
        for rep in reps:
            labels = cfun(*rep) if syms else cfun()
            tc = table_check(key, labels, G)
            tc['parameters'] = [str(x) for x in rep]
            tc['coordinates'] = {k: [str(sp.Rational(x)) for x in v] for k, v in labels.items()}
            tcs.append(tc)
        rec['table_check'] = tcs
        t0 = tcs[0]
        print('  representative', t0['parameters'], ' faces', t0['face_sizes'], ' vertices', t0['n_vertices'])
        for r in t0['rows']:
            print('   %-3s  L printed %-14s ours %-22s %-28s | A printed %-14s ours %-22s %s%s' % (
                r['edge'], r['printed_length'], r['length_ours'], r['length_verdict'], r['printed_angle'], r['angle_ours'], r['angle_verdict'],
                ('' if r['length_alt'] is None else '  [radical-restored reading: %s]' % r['length_alt'])))
        print('  angle basis:', t0['basis'])
        print('  symbols:', t0['symbols_angles'], t0['symbols_lengths'])
        print('  sum printed %s | ours %s | %s | his row adds to printed sum: %s (%s)' % (t0['sum_printed'], t0['sum_ours'], t0['sum_verdict'],
              t0['his_row_adds_to_printed_sum'], t0['his_row_sum']))
        for x in t0['extras']: print('  extra:', x)
        same = [(a['length_verdict'].split(' ')[0], a['angle_verdict'].split(' ')[0]) for a in t0['rows']] == \
               [(a['length_verdict'].split(' ')[0], a['angle_verdict'].split(' ')[0]) for a in tcs[1]['rows']] and \
               t0['sum_verdict'] == tcs[1]['sum_verdict']
        rec['second_point_same_verdicts'] = same
        print('  second parameter point gives the same verdicts:', same)
        dz = all(tc['dehn']['zero'] for tc in tcs)
        print('  Dehn invariant:', t0['dehn']['text'], '->', 'ZERO' if dz else 'NOT SHOWN ZERO')
        rec['dehn_ok'] = dz
        cert = cfn(reps[0])
        v = verify_certificate(cert['ref'], cert['pieces'], cert['lattice'], [[Fr(str(x)) for x in r] for r in cert['G']], cert['containers'])
        v['description'] = cert['text']
        if 'extra_cert' in cert:
            ec = cert['extra_cert']
            C = Piece(ec['container'])
            Hc = [(f['n'], f['c']) for f in C.faces]
            inside = all(all(dot(n, p) <= c for n, c in Hc) for q in ec['pieces'] for p in q.pts)
            disj = disjoint(ec['pieces'][0], ec['pieces'][1])
            hands = [congruences(cert['ref'], q, [[Fr(str(x)) for x in r] for r in cert['G']]) for q in ec['pieces']]
            v['containers'].append(dict(region=ec['name'], pieces=2, goldberg_count=2, inside=inside, disjoint=disj,
                                        volume_equal=sum(q.vol for q in ec['pieces']) == C.vol,
                                        hands=['direct' if 1 in h else ('mirror' if h else 'NOT congruent') for h in hands],
                                        ok=inside and disj and sum(q.vol for q in ec['pieces']) == C.vol and all(hands)))
        rec['certificate'] = v
        rec['certificate_data'] = dict(lattice=[[str(x) for x in vv] for vv in cert['lattice']],
                                       pieces=[[[str(x) for x in p] for p in q.pts] for q in cert['pieces']])
        print('  certificate: %d pieces, congruent %s (%s; piece achiral: %s), volumes sum to period %s, pairs tested %d, overlaps %s -> %s' % (
            v['n_pieces'], v['congruent'], ','.join(v['hands']), v['achiral'], v['volume_sum_equals_period'], v['pairs_tested'],
            v['overlaps'] or 'none', 'ok' if v['ok'] else 'FAIL'))
        for c in v['containers']: print('   region check:', c)
        final = final and v['ok'] and dz
        results[key] = rec
        sys.stdout.flush()
    if not only:
        results['_text_claims'] = text_claims()
        for c in results['_text_claims']: print('TEXT CLAIM:', c['claim'], '|', c['check'], '|', c['verdict'])
    with open(os.path.join(DATA, 'pentahedra.json' if not only else 'pentahedra-partial.json'), 'w') as fh:
        json.dump(results, fh, indent=1, default=str)
    print('=' * 100)
    print('FINAL ok' if final else 'FINAL FAIL')

if __name__ == '__main__':
    main()
