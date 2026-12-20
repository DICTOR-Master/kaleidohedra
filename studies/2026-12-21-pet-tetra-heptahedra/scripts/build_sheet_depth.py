# PET build sheet (21 Dec 2026; with Claude (Anthropic)): the regular tetrahedron grown by #126's rule, body + whole shell 1
# (#126 Th 7(b), 8: shell 1 = the piece moved by a1, a2, a3; window piece = the piece point-reflected in the centre of its
# parallelepiped). Node A lattice: integer points, struts = steps along the 12 vectors (±1,±1,0) etc. All exact (integers).
import itertools, json, sys
from fractions import Fraction as Fr
K, P, Q, R = (0,0,0), (3,3,0), (3,0,3), (0,3,3)
add = lambda u, v: tuple(a+b for a, b in zip(u, v)); sub = lambda u, v: tuple(a-b for a, b in zip(u, v))
def cutpiece(T):
    k, others = T[0], T[1:]
    pts = [k]
    for x in others:
        for y in T:
            if y != x: pts.append(tuple(Fr(2,3)*a + Fr(1,3)*b for a, b in zip(x, y)))
    return [tuple(int(c) for c in p) for p in pts]
H = cutpiece((K, P, Q, R))
A = [(2,2,0), (2,0,2), (0,2,2)]
S = tuple(sum(a[i] for a in A) for i in range(3))
DEPTH = int(sys.argv[2]) if len(sys.argv) > 2 else 1
comb = lambda m: tuple(sum(m[i]*A[i][k] for i in range(3)) for k in range(3))
ms = lambda n: [m for m in itertools.product(range(n+1), repeat=3) if sum(m) == n]
pieces = [(f'moved {m}', [add(p, comb(m)) for p in H]) for n in range(DEPTH+1) for m in ms(n)] + [(f'turned {m}', [add(sub(S, p), comb(m)) for p in H]) for n in range(1, DEPTH+1) for m in ms(n-1)]
dot = lambda u, v: sum(a*b for a, b in zip(u, v)); cross = lambda u, v: (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def faces(V):  # convex hull faces by brute force (10 points): planes with all points on one side, >= 3 points on it
    F = {}
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = cross(sub(V[b], V[a]), sub(V[c], V[a]))
        if n == (0,0,0): continue
        d = [dot(n, sub(v, V[a])) for v in V]
        if all(x <= 0 for x in d) or all(x >= 0 for x in d):
            if all(x >= 0 for x in d): n = tuple(-x for x in n)
            g = abs(next(x for x in n if x)); from math import gcd
            gg = 0
            for x in n: gg = gcd(gg, abs(x))
            n = tuple(x//gg for x in n)
            F[n] = frozenset(i for i in range(len(V)) if dot(n, sub(V[i], V[a])) == 0)
    return F
def edges(V, F):
    E = set()
    for n, idx in F.items():
        for i, j in itertools.combinations(sorted(idx), 2):
            # edge if the segment lies on two faces
            if sum(1 for m, jdx in F.items() if i in jdx and j in jdx) >= 2: E.add((i, j))
    return E
info = []
for name, V in pieces:
    F = faces(V); E = edges(V, F); info.append((name, V, F, E))
    assert len(F) == 7 and len(E) == 15, (name, len(F), len(E))
# exact overlap test: separating axis over face normals and edge-edge cross products
def proj(V, n): d = [dot(n, v) for v in V]; return min(d), max(d)
def separated(I, J):
    axes = list(I[2]) + list(J[2])
    for (a, b) in I[3]:
        for (c, d) in J[3]:
            x = cross(sub(I[1][b], I[1][a]), sub(J[1][d], J[1][c]))
            if x != (0,0,0): axes.append(x)
    for n in axes:
        a0, a1 = proj(I[1], n); b0, b1 = proj(J[1], n)
        if a1 <= b0 or b1 <= a0: return True
    return False
bad = [(I[0], J[0]) for I, J in itertools.combinations(info, 2) if not separated(I, J)]
# control: the window piece moved by one lattice step must overlap something
ctrlV = [add(p, (1,1,0)) for p in [V for n_, V, F_, E_ in info if n_.startswith('turned')][0]]; cF = faces(ctrlV); ctrl = ('ctrl', ctrlV, cF, edges(ctrlV, cF))
ctrl_overlaps = sum(1 for I in info if not I[0].startswith('turned (0, 0, 0)') and not separated(I, ctrl))
UNIT = [v for v in itertools.product((-1,0,1), repeat=3) if sorted(map(abs, v)) == [0,1,1]]
bottles = set(); nodes = {}
for name, V, F, E in info:
    for i, j in E:
        d = sub(V[j], V[i]); m = max(map(abs, d)); u = tuple(x//m for x in d)
        assert u in UNIT and tuple(x*m for x in u) == d, (name, d)
        for s in range(m):
            p = add(V[i], tuple(x*s for x in u)); q = add(p, u); bottles.add(frozenset((p, q)))
ports = {}
for b in bottles:
    p, q = tuple(b)
    ports.setdefault(p, set()).add(sub(q, p)); ports.setdefault(q, set()).add(sub(p, q))
ok = not bad and ctrl_overlaps >= 1
res = dict(pieces=[(n, V) for n, V, F, E in info], overlapping_pairs=bad, control_overlaps=ctrl_overlaps, bottles=len(bottles),
           nodes=len(ports), node_ports={str(k): sorted(map(list, v)) for k, v in sorted(ports.items())},
           bottle_list=sorted(sorted(map(list, b)) for b in bottles), max_ports=max(len(v) for v in ports.values()))
json.dump(res, open(sys.argv[1], 'w'), indent=1)
print('pieces', len(info), 'overlaps', bad, 'control overlaps', ctrl_overlaps, 'bottles', len(bottles), 'nodes', len(ports), 'max ports', res['max_ports'])
print('FINAL ok' if ok else 'FINAL FAIL')
