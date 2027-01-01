# Exact model of the dodecahedron cones, read from HeptaFormula/DodBound.lean (pbData, axisIdx) of the Lean tree.
import re, os
from fractions import Fraction as Fr
SRC = os.environ.get('DODBOUND', 'HeptaFormula/DodBound.lean')   # DodBound.lean of the Lean tree (effb858)
txt = open(SRC).read()
blk = txt[txt.index('def pbData'):txt.index('def axisIdx')]
rows = [list(map(int, r.split(','))) for r in re.findall(r'\[([0-9, ]+)\]', blk)]
assert len(rows) == 60
ax = re.search(r'def axisIdx[^=]*:= \[(.*?)\]\n', txt).group(1)
axI = [int(m) for m in re.findall(r'\((\d+),', ax)]
midI = [i for i in range(60) if i not in axI]
assert len(midI) == 48
def rowT(r):
    d = [x - 16 for x in r]
    return [((d[0], d[1]), (d[2], d[3]), (d[4], d[5])), ((d[6], d[7]), (d[8], d[9]), (d[10], d[11])),
            ((d[12], d[13]), (d[14], d[15]), (d[16], d[17]))]
PB = [rowT(r) for r in rows]
dA = ((0, 1), (0, 0), (-1, 1))
def mul(x, y): return (x[0]*y[0] + x[1]*y[1], x[0]*y[1] + x[1]*y[0] + x[1]*y[1])
def add(x, y): return (x[0]+y[0], x[1]+y[1])
def sub(x, y): return (x[0]-y[0], x[1]-y[1])
def sm(k, x): return (k*x[0], k*x[1])
def dot(u, v): return add(add(mul(u[0], v[0]), mul(u[1], v[1])), mul(u[2], v[2]))
def cross(u, v): return (sub(mul(u[1], v[2]), mul(u[2], v[1])), sub(mul(u[2], v[0]), mul(u[0], v[2])), sub(mul(u[0], v[1]), mul(u[1], v[0])))
def vadd(u, v): return tuple(add(a, b) for a, b in zip(u, v))
def vsm(k, u): return tuple(sm(k, a) for a in u)
def lin(T, t):
    r = ((0, 0),)*3
    for k in range(3): r = vadd(r, vsm(t[k], T[k]))
    return r
def norm(x): return x[0]*x[0] + x[0]*x[1] - x[1]*x[1]
def pos(x):  # exact a + b phi > 0 (as zpPos of the Lean tree)
    a, b = x
    return (a >= 0 and b >= 0 and a + b > 0) or (a > 0 and b < 0 and norm(x) > 0) or (a < 0 and b > 0 and norm(x) < 0)
def sameDir(p, q): return cross(p, q) == ((0, 0),)*3 and pos(dot(p, q))
PHI = (1 + 5 ** 0.5) / 2
def ev(x): return x[0] + x[1]*PHI
