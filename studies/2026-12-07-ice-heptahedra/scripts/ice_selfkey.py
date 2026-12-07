# Are the 4 oxygen cells of ice self-keying? (DICTO 7 Dec 2026: "but we already have the 4 oxygen cells"). With Claude (Anthropic).
# Face level (necessary condition): in a 40-layer random stacking, record every shared face as (cell type, face shape) | (cell type,
# face shape). Then list every pairing that face SHAPE alone would allow (congruent faces of any two cell types). If the allowed set
# equals the observed set, face shapes admit no illegal face contact. Cell types: two letters (own layer, next layer on the bonded
# side) as in ice_mixed.py. Face shape: sorted corner-distance list (congruence up to mirror). Float.
import itertools, random, numpy as np
exec(open('ice_mixed.py').read().split('random.seed(7)')[0])
random.seed(11); seq = ['A', 'B']
while len(seq) < 40: seq.append(random.choice([x for x in 'ABC' if x != seq[-1]]))
P, lab = build(seq); idx = {l: j for j, l in enumerate(lab)}
hc = lambda j: 'h' if seq[j - 1] == seq[j + 1] else 'c'
def ctype(i, k): return hc(i) + hc(i - 1 if k == 0 else i + 1)
def faces_with_neighbours(j):
    ctr = P[j]; sel = np.where((np.linalg.norm(P - ctr, axis=1) < 2.4) & (np.linalg.norm(P - ctr, axis=1) > 1e-9))[0]
    Q = P[sel] - ctr; nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; out = []
    for t, (n, h) in enumerate(zip(N, d)):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-7], 9), axis=0) if len(V) else []
        if len(on) < 3: continue
        shape = tuple(np.round(sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(on, 2)), 5))
        out.append((sel[t], shape))
    return out
obs = set(); catalogue = {}
for i in range(6, 34):
    for k in (0, 1):
        j = idx[(i, k, 0, 0)]; A = ctype(i, k)
        for nb, shape in faces_with_neighbours(j):
            li, lk, m, n = lab[nb]
            if not (3 <= li <= 36): continue
            B = ctype(li, lk); obs.add(tuple(sorted([(A, shape), (B, shape)]))); catalogue.setdefault(shape, set()).add(A)
allowed = set()
for shape, types in catalogue.items():
    for A, B in itertools.combinations_with_replacement(sorted(types), 2): allowed.add(tuple(sorted([(A, shape), (B, shape)])))
extra = allowed - obs
print(f'face shapes: {len(catalogue)}; observed face contacts: {len(obs)}; contacts allowed by shape alone: {len(allowed)}; ILLEGAL but shape-allowed: {len(extra)}')
for (a, s), (b, _) in sorted(extra): print(f'   shape-allowed but never seen: {a} | {b} on a face with {len(s)} distances')
for shape, types in sorted(catalogue.items(), key=lambda x: len(x[0])): print(f'   face ({int((1 + (1 + 8 * len(shape)) ** .5) / 2)} corners) occurs on cells {sorted(types)}')
print('FINAL ok' if len(obs) > 0 else 'FINAL FAIL')
