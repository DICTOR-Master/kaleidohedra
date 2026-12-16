"""DICTO 16 Dec 2026: "cubes can form when two heptahedra meet at hexagons?!" In #127's one-piece tilings, every pair of pieces
sharing a whole hexagon (= a bond of the atom network): is the union convex, and is it a cube / a parallelepiped? Split by the bond
kind (letter of the plane the hexagon lies in, h eclipsed or c). Uses contacts.py unchanged. With Claude (Anthropic)."""
import os, sys, numpy as np, itertools
from collections import Counter
from scipy.spatial import ConvexHull
RAD = float(os.environ.get('RAD', '4'))
sys.argv = [sys.argv[0], '3', str(RAD), '4']
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
def kind(V):
    V = np.array(V, float); h = ConvexHull(V); vol = h.volume
    on = sorted(set(h.vertices)); W = V[on]
    F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 6)), set()).update(sm)
    nf = len(F)
    if len(on) == 8 and nf == 6:
        E = sorted(round(float(np.linalg.norm(W[a] - W[b])), 5) for a, b in itertools.combinations(range(8), 2))
        return 'CUBE' if len(set(E[:12])) == 1 and abs(E[12] / E[0] - 2 ** .5) < 1e-4 else 'parallelepiped (6 faces, 8 corners)'
    fs = Counter(len(f) for f in F.values()); deg = Counter()
    edges = {frozenset(e) for f in F.values() for e in itertools.combinations(f, 2) if sum(1 for g in F.values() if set(e) <= g) == 2}
    for e in edges:
        for v in e: deg[v] += 1
    dg = Counter(deg.values()); fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
    return f'{len(on)} corners, {nf} faces, {len(edges)} edges, {fmt(fs)}-{fmt(dg)}'
pieces_total = {}
for name, unit in (('3C', 'ccc'), ('2H', 'hh'), ('4H', 'hc')):
    p = len(unit); L = 6 * p + 5; w = (unit * L)[:L - 1]
    P = apply_word(build(L, RAD), w); E = contacts_exact(P)
    hexE = [(i, j) for i, j in E if len(set(P[i]['C']) & set(P[j]['C'])) == 6]
    pv = lambda q: [tuple(float(x) for x in v) for v in q['C']]
    c = Counter()
    for i, j in hexE:
        V = list(set(pv(P[i])) | set(pv(P[j]))); vi = abs(ConvexHull(np.array(pv(P[i]))).volume) * 2
        conv = abs(ConvexHull(np.array(V)).volume - vi) < 1e-6
        c[(kind(V) if conv else 'not convex')] += 1
    hexcount = Counter(x for e in hexE for x in e)
    print(f'{name}: {len(P)} pieces; hexagons shared per piece: {dict(Counter(hexcount.values()))}')
    print(f'{name} ({unit}): {len(hexE)} hexagon pairs: {dict(c)}', flush=True)
