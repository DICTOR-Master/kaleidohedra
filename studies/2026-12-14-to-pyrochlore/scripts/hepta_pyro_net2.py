"""Reading 2, step 3 (DICTO 14 Dec 2026: "pyrochlore heptahedra could form icosahedral networks"; with Claude (Anthropic)).
Contact graph of the DICTO Heptahedra network (20 cones over the icosahedron's / folded cuboctahedron's 20 triangles; H_n in cone
coordinates n >= 0). Every axis O-X has the frame vector (2/3)X in each cone containing it, so on a wall (shared triangle edge X, Y)
both cones use the same wall coordinates (y_X, y_Y) and their wall faces are the same pentagons {square n + [0,1]^2, y_X + y_Y <=
|n| + 3/2}. Hence (exact): inside a cone, touching = the fcc offsets (hepta_contacts.py); across a wall, pieces with 0 at the third
coordinate touch iff their wall positions differ by 0 (face) or one step along X or Y (edge); cones sharing only the axis X: pieces
k e_X touch at equal k (edge); cones sharing only O: corner only. The same for the cuboctahedral and icosahedral networks.
Spot check: SPOT pairs across cones recomputed by exact geometry (cuboctahedral network, rationals) via hepta_pyro_net.meet.
Search: each cone one of its 8 pyrochlore selections; whole-network pyrochlore = every chosen heptahedron with |n| <= L-1 touches
exactly 6 chosen, in two groups of three each making with it 4 mutually touching pieces, the groups not touching. Exhaustive
backtracking over 8^20. python hepta_pyro_net2.py L"""
import sys, itertools, math
L = int(sys.argv[1])
phi = (1 + 5 ** .5) / 2
Pf = [(0, a, b * phi) for a in (1, -1) for b in (1, -1)]; Pf = [p for v in Pf for p in (v, (v[1], v[2], v[0]), (v[2], v[0], v[1]))]
TRI = [t for t in itertools.combinations(range(12), 3) if all(abs(math.dist(Pf[a], Pf[b]) - 2) < 1e-9 for a, b in itertools.combinations(t, 2))]
assert len(TRI) == 20
pieces = [(c, n) for c in range(20) for n in itertools.product(range(L + 1), repeat=3) if sum(n) <= L]
idx = {p: i for i, p in enumerate(pieces)}
touch = {i: set() for i in range(len(pieces))}; kind = {}
def link(a, b, k):
    i, j = idx[a], idx[b]; touch[i].add(j); touch[j].add(i); kind[frozenset((i, j))] = k
FCC = [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, -1, 0), (1, 0, -1), (0, 1, -1)]
for (c, n) in pieces:
    for d in FCC:
        for s in (1, -1):
            m = tuple(x + s * y for x, y in zip(n, d))
            if (c, m) in idx: link((c, n), (c, m), 'face' if sum(map(abs, d)) == 1 else 'edge')
for c1, c2 in itertools.combinations(range(20), 2):
    sh = sorted(set(TRI[c1]) & set(TRI[c2]))
    if len(sh) == 2:
        X, Y = sh
        def wallp(c):
            iX, iY = TRI[c].index(X), TRI[c].index(Y); iZ = 3 - iX - iY
            out = {}
            for (cc, n) in pieces:
                if cc == c and n[iZ] == 0: out[(n[iX], n[iY])] = (cc, n)
            return out
        W1, W2 = wallp(c1), wallp(c2)
        for w, p1 in W1.items():
            for dw, k in (((0, 0), 'face'), ((1, 0), 'edge'), ((-1, 0), 'edge'), ((0, 1), 'edge'), ((0, -1), 'edge')):
                w2 = (w[0] + dw[0], w[1] + dw[1])
                if w2 in W2: link(p1, W2[w2], k)
    elif len(sh) == 1:
        X = sh[0]
        for k_ in range(L + 1):
            n1 = [0, 0, 0]; n1[TRI[c1].index(X)] = k_; n2 = [0, 0, 0]; n2[TRI[c2].index(X)] = k_
            link((c1, tuple(n1)), (c2, tuple(n2)), 'edge')
print(f'L={L}: {len(pieces)} heptahedra, {sum(len(v) for v in touch.values()) // 2} touching pairs')
# spot check against exact geometry (cuboctahedral network): sample cross pairs, both touching and not
SPOT = int(sys.argv[2]) if len(sys.argv) > 2 else 0
if SPOT:
    sys.argv = [sys.argv[0], '1', '2']
    import random; random.seed(1)
    src = open('/tmp/hnet/hepta_pyro_net.py').read(); src = src[:src.index('t0 = time.time()')]
    g = {}; exec(src, g)
    gidx = {(p[0], p[1]): p for p in g['pieces']}
    cand = [(i, j) for i in range(len(pieces)) for j in range(i + 1, len(pieces)) if pieces[i][0] != pieces[j][0]
            and sum(pieces[i][1]) <= 2 and sum(pieces[j][1]) <= 2 and 0 in pieces[i][1] and 0 in pieces[j][1]]
    tp = [p for p in cand if p[1] in touch[p[0]]]; nt = [p for p in cand if p[1] not in touch[p[0]]]
    sample = random.sample(tp, min(SPOT, len(tp))) + random.sample(nt, min(SPOT, len(nt)))
    bad = 0
    for i, j in sample:
        dgeo = g['meet'](gidx[pieces[i]], gidx[pieces[j]])
        pred = (2 if kind[frozenset((i, j))] == 'face' else 1) if j in touch[i] else None
        if (pred is None and dgeo >= 1) or (pred is not None and dgeo != pred): bad += 1; print('  MISMATCH', pieces[i], pieces[j], dgeo, pred)
    print(f'spot check: {len(sample)} cross-cone pairs by exact geometry, mismatches {bad}', flush=True)
    if bad: print('FINAL FAIL'); sys.exit()
CL = list(itertools.product((0, 1), repeat=3))
PAT = [frozenset(s) for s in ([(0, 0, 0), (0, 0, 1), (0, 1, 0), (1, 0, 0)], [(0, 0, 0), (0, 0, 1), (0, 1, 1), (1, 0, 1)],
       [(0, 0, 0), (0, 1, 0), (0, 1, 1), (1, 1, 0)], [(0, 0, 0), (1, 0, 0), (1, 0, 1), (1, 1, 0)])]
PAT += [frozenset(CL) - p for p in PAT]
test = [i for i, p in enumerate(pieces) if sum(p[1]) <= L - 1]
def chosen(i, asg): return tuple(x % 2 for x in pieces[i][1]) in PAT[asg[pieces[i][0]]]
def ok_cell(i, asg):
    if not chosen(i, asg): return True
    ch = [j for j in touch[i] if chosen(j, asg)]
    if len(ch) != 6: return False
    tets = [qq for qq in itertools.combinations(ch, 3) if all(b in touch[a] for a, b in itertools.combinations(qq, 2))]
    if len(tets) != 2 or set(tets[0]) & set(tets[1]): return False
    return not any(b in touch[a] for a in tets[0] for b in tets[1])
deps = {i: {pieces[i][0]} | {pieces[j][0] for j in touch[i]} | {pieces[k][0] for j in touch[i] for k in touch[j]} for i in test}
by = {}
for i in test: by.setdefault(max(deps[i]), []).append(i)
sols = []; deepest = [0]
def bt(k, asg):
    if len(sols) >= 3: return
    deepest[0] = max(deepest[0], k)
    if k == 20: sols.append(dict(asg)); return
    for s in range(8):
        asg[k] = s
        if all(ok_cell(i, asg) for i in by.get(k, [])): bt(k + 1, asg)
        del asg[k]
bt(0, {})
print('whole-network pyrochlore choices found (stops at 3):', len(sols), '| deepest cone reached in the search:', deepest[0])
# where the rule fails, centre region excluded: chosen heptahedra at least 2 steps from O (|n| >= 2)
place = lambda n: ['inside', 'wall', 'axis', 'centre'][sum(1 for x in n if x == 0)]
for excl in (0, 1, 2):
    sols2 = []
    test2 = [i for i in test if sum(pieces[i][1]) > excl]
    by2 = {}
    for i in test2: by2.setdefault(max(deps[i]), []).append(i)
    def bt2(k, asg):
        if sols2: return
        if k == 20: sols2.append(dict(asg)); return
        for s in range(8):
            asg[k] = s
            if all(ok_cell(i, asg) for i in by2.get(k, [])): bt2(k + 1, asg)
            del asg[k]
    bt2(0, {})
    print(f'  pyrochlore everywhere except |n| <= {excl}: {"possible" if sols2 else "impossible"}')
fails = {}
asg = {c: 0 for c in range(20)}
for i in test:
    if chosen(i, asg) and not ok_cell(i, asg): fails[place(pieces[i][1])] = fails.get(place(pieces[i][1]), 0) + 1
print('  with selection 0 in every cone, failing chosen heptahedra by place:', fails)
deg = {}
for i, (c, n) in enumerate(pieces):
    if 1 <= sum(n) <= L - 2 and all(x <= L - 3 for x in n) or (sum(n) <= L - 2 and 0 in n):
        deg.setdefault(place(n), set()).add(len(touch[i]))
print('  touching heptahedra per piece, by place (away from the outer layer):', {k: sorted(v) for k, v in deg.items()})
done = deepest[0] >= 1
print('FINAL ok' if done else 'FINAL FAIL: search did not run')
