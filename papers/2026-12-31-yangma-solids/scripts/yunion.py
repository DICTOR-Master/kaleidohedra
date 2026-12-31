# Is a given convex solid (integer corners) a union of grid yangmas / grid bienao?  Exact: the 24 cells of each unit
# cube (cube centre, a face centre, two adjacent corners of that face) refine every grid yangma (8 cells) and bienao (4);
# the solid must be a union of cells, and an exact cover of its cells by grid pieces is searched (pysat).
import sys, json, itertools
from fractions import Fraction as Fr
sys.path.insert(0, '.')
from yenum import hull_exact, ORI as YORI, hull_volume_exact
from pysat.solvers import Cadical153
from pysat.card import CardEnc, EncType
import yenum
def inside(p, F): return all(sum(n[i] * p[i] for i in range(3)) <= d for n, d, on in F)
def cube_cells(t):
    c = tuple(Fr(2 * t[i] + 1, 2) for i in range(3)); out = []
    for ax in range(3):
        for s in (0, 1):
            o = [i for i in range(3) if i != ax]
            fc = list(c); fc[ax] = Fr(t[ax] + s); fc = tuple(fc)
            cs = [(0, 0), (0, 1), (1, 1), (1, 0)]
            for kq in range(4):
                q = []
                for cc in (cs[kq], cs[(kq + 1) % 4]):
                    p = [0, 0, 0]; p[ax] = t[ax] + s; p[o[0]] = t[o[0]] + cc[0]; p[o[1]] = t[o[1]] + cc[1]; q.append(tuple(Fr(x) for x in p))
                out.append((c, fc, q[0], q[1]))
    return out
def centroid(T): return tuple(sum(p[i] for p in T) / 4 for i in range(3))
BI = sorted({yenum.normalise([yenum.act(g, p) for p in ((0,0,0),(1,0,0),(1,1,0),(1,1,1))])[0] for g in yenum.G48})
TPK = sorted({yenum.normalise([yenum.act(g, p) for p in ((0,0,1),(0,2,1),(1,1,0),(1,1,2))])[0] for g in yenum.G48})
def pieces_of(kind):
    return {'yangma': (YORI, 8), 'bienao': (BI, 4), 'tetrapak': (TPK, 16)}[kind]
def decompose(corners, kind):
    V, F = hull_exact([tuple(p) for p in corners]); vol = hull_volume_exact(V, F)
    lo = [min(p[i] for p in V) for i in range(3)]; hi = [max(p[i] for p in V) for i in range(3)]
    cells = [T for t in itertools.product(*[range(lo[i], hi[i]) for i in range(3)]) for T in cube_cells(t) if all(inside(p, F) for p in T)]
    if Fr(len(cells), 24) != vol: return 'not a union of cells (%s of %s)' % (Fr(len(cells), 24), vol)
    idx = {centroid(T): i + 1 for i, T in enumerate(cells)}
    oris, ncell = pieces_of(kind); pl = []
    for t in itertools.product(*[range(lo[i], hi[i]) for i in range(3)]):
        for o in oris:
            P = [tuple(o[j][i] + t[i] for i in range(3)) for j in range(len(o))]
            if not all(inside(p, F) for p in P): continue
            PV, PF = hull_exact(P)
            cs = [idx[centroid(T)] for tt in itertools.product(*[range(t[i], t[i] + 2) for i in range(3)]) for T in cube_cells(tt) if centroid(T) in idx and inside(centroid(T), PF)]
            assert len(cs) == ncell; pl.append((P, cs))
    s = Cadical153(); top = len(cells) + len(pl); cover = {i: [] for i in range(1, len(cells) + 1)}
    for j, (P, cs) in enumerate(pl): 
        for c in cs: cover[c].append(len(cells) + 1 + j)
    for c, L in cover.items():
        if not L: return 'cell not coverable'
        E = CardEnc.equals(L, 1, top_id=top, encoding=EncType.seqcounter); top = max(top, E.nv)
        for cl in E.clauses: s.add_clause(cl)
    if not s.solve(): return 'no exact cover by grid %s' % kind
    M = set(x for x in s.get_model() if x > 0)
    return [P for j, (P, cs) in enumerate(pl) if len(cells) + 1 + j in M]
if __name__ == '__main__':
    TP = json.load(open(sys.argv[1]))
    T = lambda p: (p[0], p[2], p[1] + 1)          # tetrapak coordinates -> integer grid of the yangma (an isometry)
    for n, d in TP.items():
        for row in d['rows']:
            C = [T(p) for p in row['corners']]
            for kind in ('yangma', 'bienao'):
                r = decompose(C, kind)
                print('tetrapak complex', n, len(C), 'corners:', kind, '->', ('union of %d' % len(r)) if isinstance(r, list) else r, flush=True)
