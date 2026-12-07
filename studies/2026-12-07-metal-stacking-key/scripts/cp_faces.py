# Close-packed (metal) stackings: the RD / TRD cells, their faces and contacts (DICTO 7 Dec 2026: "new results from previous builds";
# the ice keep/swap method turned on close packing, DICTO's RD/TRD aim). With Claude (Anthropic). Float.
# Layers on A/B/C, in-plane spacing 1, layer spacing sqrt(2/3). Each face of an atom's cell is classed IN-PLANE (towards a neighbour in
# the same layer) or BETWEEN layers; shapes by sorted corner distances. Reports: the cells (by the layer's h/c letter), face classes, the
# contacts that occur in a random stacking, and those that face shape alone would allow.
import itertools, random, numpy as np
from scipy.spatial import HalfspaceIntersection
a1, a2 = np.array([1, 0, 0.]), np.array([.5, 3 ** .5 / 2, 0.]); POS = {'A': np.zeros(3), 'B': (a1 + a2) / 3, 'C': 2 * (a1 + a2) / 3}; dz = (2 / 3) ** .5
random.seed(5); seq = ['A', 'B']
while len(seq) < 40: seq.append(random.choice([x for x in 'ABC' if x != seq[-1]]))
pts, lab = [], []
for i, X in enumerate(seq):
    for m, n in itertools.product(range(-4, 5), repeat=2): pts.append(POS[X] + m * a1 + n * a2 + np.array([0, 0, i * dz])); lab.append((i, m, n))
P = np.array(pts); idx = {l: j for j, l in enumerate(lab)}
hc = lambda i: 'h' if seq[i - 1] == seq[i + 1] else 'c'
def faces(j):
    c = P[j]; sel = np.where((np.linalg.norm(P - c, axis=1) < 1.9) & (np.linalg.norm(P - c, axis=1) > 1e-9))[0]
    Q = P[sel] - c; nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; out = []
    for t, (n, h) in enumerate(zip(N, d)):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-8], 9), axis=0)
        if len(on) < 3: continue
        shape = tuple(np.round(sorted(np.linalg.norm(x - y) for x, y in itertools.combinations(on, 2)), 5))
        out.append((sel[t], 'in-plane' if abs(Q[t][2]) < 1e-9 else 'between', shape))
    return out
obs, cat, cells = set(), {}, {}
for i in range(5, 35):
    j = idx[(i, 0, 0)]; A = hc(i); F = faces(j); cells.setdefault(A, sorted(len(s) for _, _, s in F))
    for nb, kind, shape in F:
        li = lab[nb][0]
        if not 3 <= li <= 37: continue
        B = hc(li); key = (kind, shape); obs.add(tuple(sorted([(A, key), (B, key)]))); cat.setdefault(shape, set()).add((A, kind))
corners = {k: v for k, v in cells.items()}
print('cells by letter (face corner-pair counts):', {k: len(v) for k, v in cells.items()})
for s, who in cat.items(): print(f'face with {int((1 + (1 + 8 * len(s)) ** .5) / 2)} corners occurs as', sorted(who))
allowed = set()
for s, who in cat.items():
    for (A, ka), (B, kb) in itertools.combinations_with_replacement(sorted(who), 2): allowed.add(tuple(sorted([(A, s), (B, s)])))
obs_s = {tuple(sorted([(a, k[1]), (b, k[1])])) for (a, k), (b, _) in obs}
extra = allowed - obs_s
print(f'contacts observed: {len(obs_s)}; allowed by face shape alone: {len(allowed)}; shape-allowed but never seen: {len(extra)}')
for (a, s), (b, _) in sorted(extra): print(f'   never seen: {a} | {b} on a {int((1 + (1 + 8 * len(s)) ** .5) / 2)}-corner face')
print('FINAL ok' if set(cells) == {'h', 'c'} else 'FINAL FAIL')
