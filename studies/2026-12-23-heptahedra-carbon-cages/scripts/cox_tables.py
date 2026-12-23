"""Tables for the Lean module CoxNet (class-(m,m) proof): for each half (s, sigma) of a dodecahedron-build triangle the
permutation code k with icoO(face) o pm k = (X, Y, Z), and for each (face, k) the half. Lean re-checks every table."""
import sys, os, json
from fractions import Fraction
sys.path.insert(0, os.path.dirname(__file__))
from leandata import load
D = load(sys.argv[1])
import math
PHI = (1 + math.sqrt(5)) / 2
def zp(a, b): return (a, b)
def mul(x, y): a, b = x; c, d = y; return (a*c + b*d, a*d + b*c + b*d)
def add(x, y): return (x[0]+y[0], x[1]+y[1])
def sub(x, y): return (x[0]-y[0], x[1]-y[1])
def pos(x):  # a + b phi > 0, exact
    a, b = x
    # a + b phi > 0  <=>  2a + b > -b sqrt5
    l, r = 2*a + b, -b
    if r >= 0: return l > 0 and l*l > 5*r*r
    return l >= 0 or l*l < 5*r*r
def det(u, v, w):
    def m(p, q): return mul(p, q)
    t1 = mul(u[0], sub(mul(v[1], w[2]), mul(v[2], w[1])))
    t2 = mul(u[1], sub(mul(v[0], w[2]), mul(v[2], w[0])))
    t3 = mul(u[2], sub(mul(v[0], w[1]), mul(v[1], w[0])))
    return add(sub(t1, t2), t3)
dirs = D['icoDirs']; tri = D['icoTri']; dtri = D['dodTri']
icoL = [tuple(x % 12 for x in t) for t in tri]
def icoO(f):
    t = tri[f]
    if pos(det(dirs[t[0]], dirs[t[1]], dirs[t[2]])): return icoL[f]
    return (icoL[f][0], icoL[f][2], icoL[f][1])
cd = json.load(open(os.path.join(os.path.dirname(__file__), '../results/cox_data.json')))
vx, fc = cd['vx'], cd['fc']
pm = [[0,1,2],[1,2,0],[2,0,1],[0,2,1],[2,1,0],[1,0,2]]
sw = [[0,1,2],[0,2,1]]
def pA(s, g): return [dtri[s][sw[g][i]] % 32 for i in range(3)]
def pB(s, g):
    A = pA(s, g); X = vx[A[0]]; f1, f2 = set(icoL[fc[A[1]]]), set(icoL[fc[A[2]]])
    Y = [z for z in range(12) if z in f1 and z in f2 and z != X][0]
    Z = [z for z in range(12) if z in f1 and z not in f2][0]
    return (X, Y, Z)
sk = []
for s in range(60):
    for g in range(2):
        O = icoO(fc[pA(s, g)[1]]); B = pB(s, g)
        sk.append([k for k in range(6) if all(O[pm[k][i]] == B[i] for i in range(3))][0])
skF = []
for f in range(20):
    O = icoO(f)
    for k in range(6):
        hits = [2*s + g for s in range(60) for g in range(2) if pB(s, g) == tuple(O[pm[k][i]] for i in range(3))]
        assert len(hits) == 1, (f, k, hits); skF.append(hits[0])
print(json.dumps({'sk': sk, 'skF': skF}))
