#!/usr/bin/env python3
"""GoldenDecomp U-steps, study: partner parametrisation of every (wall, middle cone) position and every pair of
walls, exact (Z[phi] as pairs, sympy polynomials).  Purpose: the data for the Lean bound of the remainder
R'(n) (wall-interior, axis-interior and wall-wall coincidences).  Usage: gd_walls_study.py <DodBound.lean> <out.json>"""
import re, sys, json
from math import gcd
from sympy import symbols, Poly, gcd as pgcd, resultant, factor_list, ZZ, expand

src = open(sys.argv[1]).read()
def lit(name):
    m = re.search(r'def ' + name + r'[^:]*:[^=]*:=\s*(\[.*?\])\n\n', src, re.S)
    return eval(m.group(1).replace('(', '[').replace(')', ']'))
pb = lit('pbData')
def dz(r, k): return r[k] - 16
def rowT(r):
    return tuple(tuple((dz(r, 6*c + 2*k), dz(r, 6*c + 2*k + 1)) for k in range(3)) for c in range(3))
PB = [rowT(r) for r in pb]
def cor(i, j): return PB[i][j]
axisIdx, bdIdx, edgeIdx = lit('axisIdx'), lit('bdIdx'), lit('edgeIdx')
regIdx, midIdx, fullIdx, halfIdx = lit('regIdx'), lit('midIdx'), lit('fullIdx'), lit('halfIdx')
# Z[phi]
def zm(x, y): return (x[0]*y[0] + x[1]*y[1], x[0]*y[1] + x[1]*y[0] + x[1]*y[1])
def za(x, y): return (x[0]+y[0], x[1]+y[1])
def zs(x, y): return (x[0]-y[0], x[1]-y[1])
def cross(u, v):
    return (zs(zm(u[1], v[2]), zm(u[2], v[1])), zs(zm(u[2], v[0]), zm(u[0], v[2])), zs(zm(u[0], v[1]), zm(u[1], v[0])))
def dot(u, v): return za(za(zm(u[0], v[0]), zm(u[1], v[1])), zm(u[2], v[2]))
# axis vector: HeptaAngles.dodecahedron.axis; recover as the common normal: cross of two axis-cone generators
g0 = (cor(1, 0), cor(1, 1))
walls = []
for (i, a, b) in axisIdx: walls.append(('axis', i, a, b, cor(i, a), cor(i, b)))
for (i, a, b) in regIdx: walls.append(('reg', i, a, b, cor(i, a), cor(i, b)))
for (i, a, b) in midIdx: walls.append(('mid', i, a, b, cor(i, a), cor(i, b)))
full = [(i, PB[i]) for i in fullIdx]
half = [(x[0], (cor(x[0], x[2]), cor(x[0], x[1]), cor(x[0], x[3]))) for x in halfIdx]
cones = full + half
A = cross(g0[0], g0[1])   # parallel to the axis (projected vectors lie in the plane orthogonal to it)
p, q = symbols('p q')

def sA(u, v):
    d = dot(cross(u, v), A); return d
def pos_zp(x):
    # a + b phi > 0, phi = (1+sqrt5)/2 ; exact
    a, b = x
    # 2a + b + b sqrt5 > 0
    s = 2*a + b
    if b == 0: return s > 0
    if b > 0: return s > 0 or s*s < 5*b*b
    return s > 0 and s*s > 5*b*b

def rows(W, T):
    """a_l(p,q), b_l(p,q): (v x T_l).A = a_l + b_l phi, v = pA + qB."""
    _, _, _, _, Aw, Bw = W
    ra, rb = [], []
    for l in range(3):
        x = sA(Aw, T[l]); y = sA(Bw, T[l])
        ra.append(x[0]*p + y[0]*q); rb.append(x[1]*p + y[1]*q)
    return ra, rb

def vcross(a, b):
    return [expand(a[1]*b[2]-a[2]*b[1]), expand(a[2]*b[0]-a[0]*b[2]), expand(a[0]*b[1]-a[1]*b[0])]

def lin(T, u): 
    r = ((0,0),(0,0),(0,0))
    for l in range(3):
        r = tuple(za(r[k], (T[l][k][0]*u[l], T[l][k][1]*u[l])) for k in range(3))
    return r

def study_pos(W, T, N=40):
    ra, rb = rows(W, T)
    R = vcross(ra, rb)
    if all(e == 0 for e in R): return {'deg': 'zero'}
    P = [Poly(e, p, q, domain=ZZ) for e in R]
    nz = [x for x in P if not x.is_zero]
    h = nz[0]
    for x in nz[1:]: h = h.gcd(x)
    if h.LC() < 0: h = -h
    Rp = [x.exquo(h).as_expr() if not x.is_zero else 0 for x in P]
    h = h.as_expr()
    def coeffs(e):
        if e == 0: return {}
        return {m: int(c) for m, c in Poly(e, p, q).terms()}
    cf = [coeffs(e) for e in Rp]
    def ev(c, pp, qq): return sum(v * pp**m[0] * qq**m[1] for m, v in c.items())
    hits = []
    for pp in range(1, N):
        for qq in range(1, N):
            if gcd(pp, qq) != 1: continue
            u = [ev(c, pp, qq) for c in cf]
            for sg in (1, -1):
                us = [sg*x for x in u]
                if all(x > 0 for x in us):
                    v = za_vec(W, pp, qq)
                    w = lin(T, us)
                    if cross(v, w) == ((0,0),(0,0),(0,0)) and pos_zp(dot(v, w)):
                        hits.append((pp, qq, us))
    return {'R': [str(e) for e in R], 'h': str(h), 'Rp': [str(e) for e in Rp], 'cf': [[[m[0], m[1], v] for m, v in c.items()] for c in cf], 'hits': len(hits), 'ex': hits[:3]}

def za_vec(W, pp, qq):
    _, _, _, _, Aw, Bw = W
    return tuple(za((Aw[k][0]*pp, Aw[k][1]*pp), (Bw[k][0]*qq, Bw[k][1]*qq)) for k in range(3))

out = {'pos': [], 'ww': []}
for wi, W in enumerate(walls):
    for ci, (cidx, T) in enumerate(cones):
        r = study_pos(W, T)
        r.update({'wall': wi, 'wkind': W[0], 'wcone': W[1], 'wc': [W[2], W[3]], 'cone': cidx, 'half': ci >= 36})
        out['pos'].append(r)
# wall-wall: det of the 2x2 system in (p', q')
for i, W1 in enumerate(walls):
    for j, W2 in enumerate(walls):
        if i == j: continue
        A1, B1, A2, B2 = W1[4], W1[5], W2[4], W2[5]
        m = [[None, None], [None, None]]
        cols = []
        for V in (A2, B2):
            x = sA(A1, V); y = sA(B1, V)
            cols.append((x[0]*p + y[0]*q, x[1]*p + y[1]*q))
        det = expand(cols[0][0]*cols[1][1] - cols[1][0]*cols[0][1])
        out['ww'].append({'w1': i, 'w2': j, 'det': str(det), 'zero': det == 0})
json.dump(out, open(sys.argv[2], 'w'))
ne = [x for x in out['pos'] if x.get('hits', 0) > 0]
print('positions', len(out['pos']), 'nonempty', len(ne), 'zeroR', sum(1 for x in out['pos'] if x.get('deg') == 'zero'))
from collections import Counter
print(Counter((x['wkind'], x['h'] != '1') for x in ne))
print('ww pairs', len(out['ww']), 'det identically 0:', sum(1 for x in out['ww'] if x['zero']))
