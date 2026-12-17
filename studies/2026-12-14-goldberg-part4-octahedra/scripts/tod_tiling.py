import itertools, sys, io, contextlib
from fractions import Fraction as R
with contextlib.redirect_stdout(io.StringIO()):
    import exact_parts
h = R(1, 2)
T = [(1, 0, 0), (-1, 0, 0), (0, 1, 1), (0, -1, 1)]
T0 = [(v[0] - 1, v[1], v[2]) for v in T]
def symc():
    for p in itertools.permutations(range(3)):
        for s in itertools.product((1, -1), repeat=3): yield p, s
tets = set()
for p, s in symc():
    f = lambda v: tuple(s[i] * v[p[i]] for i in range(3))
    for t in itertools.product(range(-3, 4), repeat=3):
        for off in ((0, 0, 0), (1, 1, 1)):
            sh = tuple(2 * t[i] + off[i] + (1, 0, 0)[i] for i in range(3))
            tets.add(frozenset(tuple(f(v)[i] + sh[i] for i in range(3)) for v in T0))
tets = list(tets); idx = {t: k for k, t in enumerate(tets)}
byface = {}
for k, tt in enumerate(tets):
    for fc in itertools.combinations(sorted(tt), 3): byface.setdefault(frozenset(fc), []).append(k)
adj = {k: [] for k in range(len(tets))}
for fc, L in byface.items():
    if len(L) == 2: adj[L[0]].append(L[1]); adj[L[1]].append(L[0])
t0 = idx[frozenset(T)]; col = {t0: 0}; Q = [t0]
while Q:
    x = Q.pop()
    for y in adj[x]:
        if y not in col: col[y] = 1 - col[x]; Q.append(y)
cen = lambda t: tuple(R(sum(v[i] for v in t), 4) for i in range(3))
for v in ((2, 0, 0), (0, 2, 0), (0, 0, 2), (1, 1, 1), (1, 1, -1)):
    same = all(col.get(idx.get(frozenset(tuple(a[i] + v[i] for i in range(3)) for a in t)), col[k]) == col[k] for k, t in enumerate(tets) if k in col)
    print('translation', v, 'keeps the colours:', same)
# the D cells: first-class tetrahedra with their four neighbours' centres
def Dcell(k):
    t = tets[k]; return frozenset(list(t) + [cen(tets[j]) for j in adj[k]])
D0 = Dcell(t0)
fund = [k for k in col if col[k] == 0 and len(adj[k]) == 4 and all(0 <= c < 2 for c in cen(tets[k]))]
print(len(fund), 'first-class tetrahedra with centre in [0, 2)^3')
mot = []
for k in fund:
    Dk = Dcell(k); found = None
    for p, s in symc():
        f = lambda v: tuple(s[i] * v[p[i]] for i in range(3))
        img = [f(v) for v in D0]
        # translation from the centroid
        c0 = tuple(sum(v[i] for v in img) / 8 for i in range(3)); ck = tuple(sum(v[i] for v in Dk) / 8 for i in range(3))
        tr = tuple(ck[i] - c0[i] for i in range(3))
        if frozenset(tuple(img_v[i] + tr[i] for i in range(3)) for img_v in img) == Dk: found = (p, s, tr); break
    mot.append(found)
    print('tet centre', tuple(str(c) for c in cen(tets[k])), 'motion', found[0], found[1], tuple(str(x) for x in found[2]))
def app(m, v):
    p, s, tr = m; return tuple(s[i] * v[p[i]] + tr[i] for i in range(3))
cells = [[app(m, v) for v in sorted(D0)] for m in mot]
for c in cells: print('box', [(str(min(v[i] for v in c)), str(max(v[i] for v in c))) for i in range(3)])
F0 = exact_parts  # facets
def facets(V):
    out = []
    for a, b, c in itertools.combinations(V, 3):
        u = [b[i] - a[i] for i in range(3)]; w = [c[i] - a[i] for i in range(3)]
        n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
        if not any(n): continue
        d = sum(n[i] * a[i] for i in range(3)); s = [sum(n[i] * v[i] for i in range(3)) - d for v in V]
        if all(x <= 0 for x in s): out.append((n, d))
        elif all(x >= 0 for x in s): out.append((tuple(-x for x in n), -d))
    return list(set(out))
FAC = [facets(c) for c in cells]
kinds = {'coord': 0, 'faceA': 0, 'faceB': 0, 'none': 0}
for k, k2 in itertools.product(range(6), repeat=2):
    for x in itertools.product((-1, 0, 1), repeat=3):
        if k == k2 and x == (0, 0, 0): continue
        A = cells[k]; B = [tuple(v[i] + 2 * x[i] for i in range(3)) for v in cells[k2]]
        done = False
        for i in range(3):
            if max(v[i] for v in A) <= min(v[i] for v in B) or max(v[i] for v in B) <= min(v[i] for v in A): kinds['coord'] += 1; done = True; break
        if done: continue
        for n, d in FAC[k]:
            if all(sum(n[i] * v[i] for i in range(3)) >= d for v in B): kinds['faceA'] += 1; done = True; break
        if done: continue
        FB = [(n, d + sum(n[i] * 2 * x[i] for i in range(3))) for n, d in FAC[k2]]
        for n, d in FB:
            if all(sum(n[i] * v[i] for i in range(3)) >= d for v in A): kinds['faceB'] += 1; done = True; break
        if not done: kinds['none'] += 1; print('NO PLANE', k, k2, x)
print(kinds)
