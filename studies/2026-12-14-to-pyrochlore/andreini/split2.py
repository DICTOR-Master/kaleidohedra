"""Andreini step 3, corrected (DICTO 14 Dec 2026): diamond splits with tetrahedral links. Reads cache/<G>.pkl (build_cache.py).
For each kind of face, cells linked through those faces; a cell may join a split only with 4 links whose vectors (between exact cell
centres, independent of the cell shapes) are the corners of a REGULAR TETRAHEDRON (equal lengths, equal mutual distances, exact).
Every consistent selection, periodic under the doubled lattice 2L, is found by exhaustive backtracking on the quotient graph.
Each component is then PROVED: if every cell in it uses one tetrahedron T or its opposite -T, its cells sit exactly on the diamond
point set with the diamond's links, so it IS the cubic diamond (and its links' midpoints, its line graph, the pyrochlore). Otherwise
the component is named by its coordination sequence (lonsdaleite A008264, or other). Reports the splits, and whether all links of
that face kind share out among diamonds (exact cover), as in Kelvin's honeycomb. With Claude (Anthropic)."""
import sys, pickle, itertools
from collections import defaultdict, deque
import sympy
sys.setrecursionlimit(20000)
def dot(a, b): return sum(x*y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def neg(a): return tuple(-x for x in a)
DIA = [1, 4, 12, 24, 42, 64, 92, 124, 162, 204]; LON = [1, 4, 12, 25, 44, 67, 96, 130, 170, 214]
def regular_tet(vs):
    L = {dot(v, v) for v in vs}; D = {dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(vs, 2)}
    return len(L) == 1 and len(D) == 1 and next(iter(D)) * 3 == 8 * next(iter(L))     # edge^2 = 8/3 r^2 for a regular tetrahedron
def run(G, REP=4):
    d = pickle.load(open(f'cache/{G}.pkl', 'rb')); info, B = d['info'], d['B']
    global dot
    if 'gram' in d:                                              # layer coordinates (layers.py): metric by Gram matrix, exact
        g = d['gram']; dot = lambda a, b: sum(a[i] * g[i][j] * b[j] for i in range(3) for j in range(3))
    Mi = sympy.Matrix([[sympy.Rational(B[j][i]) for j in range(3)] for i in range(3)]).inv()
    def ckey(c):
        co = Mi * sympy.Matrix([sympy.Rational(x) for x in c['P']]); return (c['k'], c['kind'], tuple((x / 2) - sympy.floor(x / 2) for x in co))
    fmap = defaultdict(list)
    for i, c in enumerate(info):
        for n, dd, on in c['faces']: fmap[on].append(i)
    keys = [ckey(c) for c in info]; reps = {}
    for i, c in enumerate(info):
        if max(map(abs, c['P'])) <= REP and (keys[i] not in reps or max(map(abs, c['P'])) < max(map(abs, info[reps[keys[i]]]['P']))): reps[keys[i]] = i
    assert set(reps) == set(keys), f'{G}: representatives missing {len(set(keys) - set(reps))}'
    cls = sorted(reps, key=str); cid = {k: n for n, k in enumerate(cls)}
    links = defaultdict(list)                                    # fk -> list of (a, b, t, vec)
    for kk in cls:
        a = reps[kk]
        for n, dd, on in info[a]['faces']:
            nb = [j for j in fmap[on] if j != a]; assert len(nb) == 1, f'{G}: open face at a representative'
            b = nb[0]; t = sub(info[b]['P'], info[reps[keys[b]]]['P']); vec = sub(info[b]['P'], info[a]['P'])
            fk = tuple(sorted((info[a]['kind'], info[b]['kind']))) + (len(on),)
            links[fk].append((cid[kk], cid[keys[b]], t, vec))
    out = {}
    for fk, E in sorted(links.items()):
        und = {}; inc = defaultdict(list)
        for (a, b, t, vec) in E:
            key = min((a, b, t), (b, a, neg(t)))
            if key not in und: und[key] = len(und)
            inc[a].append((und[key], vec))
        nodes = sorted(inc); opts = {}
        byedge = defaultdict(list)                                # visit cells neighbour by neighbour (BFS over shared links):
        for v in nodes:                                           # same exhaustive search, conflicts caught at once
            for e, _ in inc[v]: byedge[e].append(v)
        order, seen = [], set()
        for r in nodes:
            if r in seen: continue
            dq = deque([r]); seen.add(r)
            while dq:
                v = dq.popleft(); order.append(v)
                for e, _ in inc[v]:
                    for w in byedge[e]:
                        if w not in seen: seen.add(w); dq.append(w)
        assert sorted(order) == nodes; nodes = order
        for v in nodes:
            opts[v] = [frozenset(e for e, _ in S) for S in itertools.combinations(inc[v], 4) if regular_tet([x for _, x in S])]
        vecof = {(v, e): x for v in nodes for e, x in inc[v]}
        sols = []; state = {}
        def go(i):
            if len(sols) > 20000: return
            if i == len(nodes):
                D = frozenset(e for e, s in state.items() if s)
                if D: sols.append(D)
                return
            v = nodes[i]; mine = [e for e, _ in inc[v]]
            choices = [frozenset()] + opts[v]
            for S in choices:
                if any(state.get(e) is not None and state[e] != (e in S) for e in mine): continue
                saved = {e: state.get(e) for e in mine}
                for e in mine: state[e] = e in S
                go(i + 1)
                for e, s in saved.items():
                    if s is None: state.pop(e, None)
                    else: state[e] = s
        go(0)
        # classify components
        def comps(D):
            adj = defaultdict(list)
            for (a, b, t), e in und.items():
                if e in D: adj[a].append((b, t)); adj[b].append((a, neg(t)))
            seen = set(); C = []
            for v in adj:
                if v in seen: continue
                q = deque([v]); seen.add(v); comp = [v]
                while q:
                    u = q.popleft()
                    for w, _ in adj[u]:
                        if w not in seen: seen.add(w); comp.append(w); q.append(w)
                C.append(comp)
            return adj, C
        def cs(adj, v0, N=9):
            seen = {(v0, (0, 0, 0)): 0}; q = deque([(v0, (0, 0, 0))]); cnt = [0]*(N + 1)
            while q:
                u = q.popleft(); dd = seen[u]; cnt[dd] += 1
                if dd == N: continue
                for w, t in adj[u[0]]:
                    x = (w, add(u[1], t))
                    if x not in seen: seen[x] = dd + 1; q.append(x)
            return cnt
        dia_sets = []; kinds = []
        for D in sols:
            adj, C = comps(D); allproved = True; names = []
            for comp in C:
                tets = [frozenset(vecof[(v, e)] for e, _ in inc[v] if e in D) for v in comp]
                T0 = tets[0]; proved = all(T == T0 or T == frozenset(neg(x) for x in T0) for T in tets)
                if proved: names.append('diamond')
                else:
                    c = cs(adj, comp[0]); names.append('lonsdaleite' if c == LON else ('diamond?' if c == DIA else 'other ' + str(c[:6])))
                    allproved = False
            kinds.append(tuple(sorted(set(names))))
            if allproved: dia_sets.append(D)
        allE = frozenset(und.values()); cover = None
        def cov(left, ch):
            nonlocal cover
            if cover is not None: return
            if not left: cover = list(ch); return
            e = min(left)
            for D in dia_sets:
                if e in D and D <= left: cov(left - D, ch + [D])
        cov(allE, [])
        from collections import Counter
        kc = Counter(kinds)
        out[fk] = dict(links=len(und), tet_options=sum(len(o) for o in opts.values()), selections=len(sols), kinds=dict(kc), diamond_sets=len(dia_sets),
                       cover=len(cover) if cover else 0, capped=len(sols) > 20000)
        r = out[fk]
        print(f'  {fk[0]} - {fk[1]} by {fk[2]}-gons: {r["links"]} link classes; tetrahedral choices {r["tet_options"]}; selections {r["selections"]}'
              f'{" (CAPPED)" if r["capped"] else ""}; kinds {r["kinds"]}; all links shared among diamonds: {"yes (" + str(r["cover"]) + " diamonds)" if r["cover"] else "no"}', flush=True)
    return out
if __name__ == '__main__':
    R = {}
    for G in sys.argv[1:]:
        print('==', G, flush=True); R[G] = run(G)
    # controls (when present): cubic none; Kelvin hexagons share out into 4 diamonds; truncated octet TO-TT and CO-TT into 2 each
    ctrl = True
    if 'G22' in R: ctrl &= all(r['selections'] == 0 for r in R['G22'].values())
    if 'G28' in R: ctrl &= R['G28'][('truncated octahedron', 'truncated octahedron', 6)]['cover'] == 4
    if 'G10' in R: ctrl &= R['G10'][('truncated octahedron', 'truncated tetrahedron', 6)]['cover'] == 2 and R['G10'][('cuboctahedron', 'truncated tetrahedron', 3)]['cover'] == 2
    pickle.dump(R, open('andreini_results_wythoff.pkl', 'wb'))
    print('FINAL ok' if ctrl else 'FINAL FAIL (a control failed)', flush=True)
