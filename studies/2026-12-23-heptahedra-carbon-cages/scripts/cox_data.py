"""Label maps for the Lean proof GC(m,0)[C60] = GP(m,m): the pentakis dodecahedron of the dodecahedron build as the class-(1,1)
triangulation of the icosahedron icoL. Dodecahedron face centres (labels 20..31) -> icosahedron vertices, dodecahedron
vertices (0..19) -> icosahedron faces, such that the faces around each dodecahedron vertex go to the corners of one face.
Found by backtracking; Lean checks every property it uses."""
import sys, os, json, itertools
sys.path.insert(0, os.path.dirname(__file__))
from leandata import load
D = load(sys.argv[1])
ico = [tuple(t) for t in D['icoTri']]
icoset = {frozenset(t) for t in ico}
around = {v: set() for v in range(20)}
for (F, a, b) in D['dodTri']:
    around[a].add(F); around[b].add(F)
assert all(len(s) == 3 for s in around.values())
Fs = list(range(20, 32))
def bt(beta, i):
    if i == len(Fs):
        return dict(beta)
    F = Fs[i]
    for z in range(12):
        if z in beta.values(): continue
        beta[F] = z
        ok = all(frozenset(beta[G] for G in around[v]) in icoset
                 for v in range(20) if all(G in beta for G in around[v]))
        if ok:
            r = bt(beta, i + 1)
            if r: return r
        del beta[F]
    return None
beta = bt({}, 0)
vx = [0]*32; fc = [0]*32; vlab = [0]*12; flab = [0]*20
for F, z in beta.items(): vx[F] = z; vlab[z] = F
for v in range(20):
    f = ico.index(next(t for t in ico if frozenset(t) == frozenset(beta[G] for G in around[v])))
    fc[v] = f; flab[f] = v
edges = sorted((f, g) for f, g in itertools.combinations(range(20), 2) if len(set(ico[f]) & set(ico[g])) == 2)
assert len(edges) == 30
out = {'vx': vx, 'fc': fc, 'vlab': vlab, 'flab': flab, 'edges': edges}
print(json.dumps(out))
