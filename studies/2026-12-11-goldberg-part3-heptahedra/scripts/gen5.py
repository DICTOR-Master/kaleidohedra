# any 5 Dec entry: motions read off its construction (signed permutations), then the exact certificate
import sys, itertools
sys.path.insert(0, sys.argv[2])
import heptahedra as hp
from fractions import Fraction as F
which = sys.argv[1]; rep = tuple(F(x) for x in sys.argv[3:])
d = getattr(hp, 'cert_7' + which)(rep)
ref = [tuple(F(str(x)) for x in p) for p in d['ref'].pts]
pieces = [[tuple(F(str(x)) for x in p) for p in q.pts] for q in d['pieces']]
lat = [tuple(F(str(x)) for x in v) for v in d['lattice']]
def ap(A, t, v): return tuple(sum(A[i][j] * v[j] for j in range(3)) + t[i] for i in range(3))
signed = []
for p in itertools.permutations(range(3)):
    for s in itertools.product((1, -1), repeat=3):
        A = [[0] * 3 for _ in range(3)]
        for i in range(3): A[i][p[i]] = s[i]
        signed.append(A)
mots = []
for q in pieces:
    found = None
    for A in signed:
        img0 = ap(A, (0, 0, 0), ref[0])
        for target in q:
            t = tuple(target[i] - img0[i] for i in range(3))
            if set(ap(A, t, v) for v in ref) == set(q): found = (tuple(tuple(r) for r in A), t); break
        if found: break
    assert found, 'no motion'
    mots.append(found)
print('pieces', len(pieces), 'lattice', lat)
# half-spaces of the reference piece from its corners
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
H = []
for a, b, c in itertools.combinations(ref, 3):
    n = cross(sub(b, a), sub(c, a))
    if not any(n): continue
    l = dot(n, a); vals = [dot(n, v) for v in ref]
    if all(x <= l for x in vals): h = (n, l)
    elif all(x >= l for x in vals): h = (tuple(-x for x in n), -l)
    else: continue
    if not any(all(h[0][i] * k == g[0][i] for i in range(3)) and h[1] * k == g[1] for g in H for k in [g[0][j] / h[0][j] for j in range(3) if h[0][j] != 0][:1]):
        H.append(h)
basis = lat
PFX = 't' + which.lower()
OUT = '/tmp/%scert.lean' % PFX
exec(open(__file__.replace('gen_td.py', 'gencert_core.py')).read())
def circok(A):
    rs = [sum(r) for r in A]; cs = [sum(A[i][j] for i in range(3)) for j in range(3)]
    return len(set(rs + cs)) == 1
print('circOK all', all(circok(A) for A, t in mots), 'diagOK all', all(all(A[i][j] == 0 for i in range(3) for j in range(3) if i != j) for A, t in mots))
