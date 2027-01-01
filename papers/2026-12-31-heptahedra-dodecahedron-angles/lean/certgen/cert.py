# Theorem 4(a), Lean certificates: for each ordered pair (j, i) of middle cones, either an emptiness certificate
# (x, y, c) with c >= 0 and M_kl = x a_kl + y b_kl - c d_kl >= 0 for all k, l, where a + b phi = (U_k x V_l).A and
# d = U_k . V_l, and (c > 0 or some M_kl > 0); or a witness pair of positive integer triples in one class.
import sys, json, random, math
sys.path.insert(0, '.')
from common import *
import numpy as np
from scipy.optimize import linprog
random.seed(1)
def mats(j, i):
    U, V = PB[j], PB[i]
    a = [[0]*3 for _ in range(3)]; b = [[0]*3 for _ in range(3)]; d = [[None]*3 for _ in range(3)]
    for k in range(3):
        for l in range(3):
            s = dot(cross(U[k], V[l]), dA); a[k][l], b[k][l] = s; d[k][l] = dot(U[k], V[l])
    return a, b, d
def lp(a, b, d, usec):
    # vars x, y, c, delta ; maximise delta
    A = []; B = []
    for k in range(3):
        for l in range(3):
            if a[k][l] == 0 and b[k][l] == 0 and d[k][l] == (0, 0): continue
            A.append([-a[k][l], -b[k][l], ev(d[k][l]), 1]); B.append(0)
    if usec: A.append([0, 0, -1, 1]); B.append(0)
    bounds = [(-1, 1), (-1, 1), (0, 1) if usec else (0, 0), (None, 1)]
    r = linprog([0, 0, 0, -1], A_ub=A, b_ub=B, bounds=bounds, method='highs')
    return r.x if r.status == 0 else None
def check(a, b, d, x, y, c):
    # exact: M_kl = x a + y b - c d in Q(phi), x, y, c rational; scale to integers
    L = math.lcm(x.denominator, y.denominator, c.denominator)
    X, Y, C = int(x*L), int(y*L), int(c*L)
    anypos = C > 0
    for k in range(3):
        for l in range(3):
            m = (X*a[k][l] + Y*b[k][l] - C*d[k][l][0], -C*d[k][l][1])
            if m != (0, 0) and not pos(m): return None
            if m != (0, 0): anypos = True
    return (X, Y, C) if anypos else None
def rat(v, den):
    return Fr(round(v*den), den)
def witness(j, i, tries):
    U, V = PB[j], PB[i]
    for _ in range(tries):
        R = random.choice([5, 20, 100, 1000])
        t = [random.randint(1, R) for _ in range(3)]
        W = lin(U, t)
        s = [dot(cross(W, V[l]), dA) for l in range(3)]
        ra = [x[0] for x in s]; rb = [x[1] for x in s]
        tp = [ra[1]*rb[2]-ra[2]*rb[1], ra[2]*rb[0]-ra[0]*rb[2], ra[0]*rb[1]-ra[1]*rb[0]]
        g = math.gcd(*tp)
        if g == 0: continue
        tp = [v//g for v in tp]
        if all(v < 0 for v in tp): tp = [-v for v in tp]
        if all(v > 0 for v in tp) and sameDir(W, lin(V, tp)):
            gt = math.gcd(*t); return [v//gt for v in t], tp
    return None
out = {}
stat = {'certA': 0, 'certS': 0, 'wit': 0, 'none': 0}
for j in midI:
    for i in midI:
        if i == j: continue
        a, b, d = mats(j, i)
        res = None
        for usec in (True, False):
            v = lp(a, b, d, usec)
            if v is None or v[3] <= 1e-9: continue
            for den in (1, 2, 3, 4, 6, 8, 12, 16, 24, 30, 60, 120, 360, 720, 5040, 10**6):
                cc = check(a, b, d, rat(v[0], den), rat(v[1], den), rat(v[2], den))
                if cc: res = ('cert', cc); break
            if res: stat['certA' if usec else 'certS'] += 1; break
        if res is None:
            w = witness(j, i, 20000)
            if w: res = ('wit', w); stat['wit'] += 1
            else: stat['none'] += 1
        out[f'{j},{i}'] = res
print(stat)
json.dump(out, open('cert.json', 'w'))
print([k for k, v in out.items() if v is None][:40])
