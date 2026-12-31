import sympy as sp
import itertools
def graph(V, F):
    E = set()
    for (n1, d1, a), (n2, d2, b) in itertools.combinations(F, 2):
        c = [p for p in a & b if p in V]
        if len(c) == 2: E.add(tuple(sorted(c)))
    return E
def formula(V, F, E):
    fs = [len([p for p in on if p in V]) for n, d, on in F]
    deg = {v: sum(1 for e in E if v in e) for v in V}
    form = lambda L: ''.join(str(L.count(k)) for k in range(max(L), 2, -1))
    return form(fs) + '-' + form(list(deg.values()))
def isos(VA, EA, VB, EB):
    A = {v: set() for v in VA}; B = {v: set() for v in VB}
    for a, b in EA: A[a].add(b); A[b].add(a)
    for a, b in EB: B[a].add(b); B[b].add(a)
    order = list(VA)
    def ext(m):
        k = len(m)
        if k == len(order): yield dict(zip(order, m)); return
        v = order[k]
        for w in VB:
            if w in m or len(A[v]) != len(B[w]): continue
            if all((order[i] in A[v]) == (m[i] in B[w]) for i in range(k)): yield from ext(m + [w])
    yield from ext([])
def d2(G, a, b):
    d = [a[i] - b[i] for i in range(3)]
    return sp.expand(sum(d[i] * G[i][j] * d[j] for i in range(3) for j in range(3)))


from fractions import Fraction as _Fr
def _d2(a, b): return sum((x - y) ** 2 for x, y in zip(a, b))
def similar(P, Q):
    """squared similarity ratio r if a bijection of corners scales every squared distance by r, else None (exact)"""
    if len(P) != len(Q): return None
    n = len(P)
    sP = sorted(_d2(a, b) for a, b in itertools.combinations(P, 2)); sQ = sorted(_d2(a, b) for a, b in itertools.combinations(Q, 2))
    r = _Fr(sQ[0], sP[0])
    if any(_Fr(q) != r * p for p, q in zip(sP, sQ)): return None
    def ext(m):
        k = len(m)
        if k == n: return m
        for j in range(n):
            if j in m: continue
            if all(_Fr(_d2(Q[j], Q[m[i]])) == r * _d2(P[k], P[i]) for i in range(k)):
                res = ext(m + [j])
                if res: return res
        return None
    return r if ext([]) else None
