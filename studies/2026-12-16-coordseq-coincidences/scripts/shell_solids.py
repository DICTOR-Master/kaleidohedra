"""DICTO 16 Dec 2026 (confirmed): use the shell counts across diamond stackings to find parent structures from which the Platonic
solids are derived. Step 1: give every shell of every atom kind its SHAPE, not only its count. Atoms of the stacking (coordseq
convention of coinc.py: u = 0 lower, 1 upper; the single intra-bilayer bond vertical, length 1; the three inter-bilayer bonds oblique,
rise 1/3, run sqrt(8)/3) placed in space; shell n = atoms at bond distance n; report the convex hull of each shell (vertices on the
hull, faces by number of sides, regular-face test, edge lengths) and name it when it is a known solid. Also: whether the shell
contains regular tetrahedra / octahedra / cubes among its own atoms (Platonic subsets). Float geometry for the survey; exact by
construction (coordinates in Z[sqrt2]/3) for any claim. With Claude (Anthropic)."""
import itertools, os, numpy as np
from collections import Counter
from scipy.spatial import ConvexHull
def hc(s):
    p = len(s); return ''.join('h' if s[(i - 1) % p] == s[(i + 1) % p] else 'c' for i in range(p))
r = 8 ** .5 / 3
M = np.linalg.solve(np.array([[1, 1], [-2, 1]], float), np.array([[r, 0], [r * np.cos(2 * np.pi / 3), r * np.sin(2 * np.pi / 3)]]))
def pos(v):
    k, x, y, u = v; xy = np.array([x, y], float) @ M; return np.array([xy[0], xy[1], k * 4 / 3 + u])
def shells(stack, k0, u0, N):
    p = len(stack); L = ['ABC'.index(c) for c in stack]; D = [(1, 1), (-2, 1), (1, -2)]
    eps = lambda k: 1 if (L[(k + 1) % p] - L[k % p]) % 3 == 1 else -1
    def nbrs(v):
        k, x, y, u = v
        if u: e = eps(k); return [(k, x, y, 0)] + [(k + 1, x + e * a, y + e * b, 0) for a, b in D]
        e = eps(k - 1); return [(k, x, y, 1)] + [(k - 1, x - e * a, y - e * b, 1) for a, b in D]
    s = (k0, 0, 0, u0); seen = {s}; fr = [s]; out = [[s]]
    for n in range(N):
        nx = []
        for v in fr:
            for w in nbrs(v):
                if w not in seen: seen.add(w); nx.append(w)
        out.append(nx); fr = nx
    return out
def hull_name(P):
    P = np.array(P); c = P.mean(0); h = ConvexHull(P); F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 5)), set()).update(sm)
    on = sorted({i for f in F.values() for i in f}); fs = Counter(len(f) for f in F.values())
    E = sorted({round(float(np.linalg.norm(P[a] - P[b])), 4) for f in F.values() for a, b in itertools.combinations(f, 2)})
    sig = ' '.join(f'{fs[k]}x{k}' for k in sorted(fs))
    known = {('4x3', 4): 'tetrahedron', ('8x3', 6): 'octahedron', ('6x4', 8): 'cube', ('8x3 6x4', 12): 'cuboctahedron or triangular orthobicupola',
             ('20x3', 12): 'icosahedron', ('12x5', 20): 'dodecahedron'}
    cs = all(min(np.linalg.norm(P - (2 * c - q), axis=1)) < 1e-6 for q in P)
    if (sig, len(on)) == ('8x3 6x4', 12): known[(sig, 12)] = 'cuboctahedron' if cs else 'triangular orthobicupola'
    return f'{len(P)} atoms, {len(on)} on hull, faces {sig}{" centrosymmetric" if cs else ""}' + (f' = {known[(sig, len(on))]}' if (sig, len(on)) in known else '')
def platonic_subsets(P, d):
    P = np.array(P); n = len(P); cnt = Counter()
    Dm = np.linalg.norm(P[:, None] - P[None], axis=2)
    adj = [set(np.where(abs(Dm[i] - d) < 1e-6)[0]) for i in range(n)]
    for a in range(n):
        for b in adj[a]:
            if b <= a: continue
            for c in adj[a] & adj[b]:
                if c <= b: continue
                for e in adj[a] & adj[b] & adj[c]:
                    if e > c: cnt['regular tetrahedron'] += 1
    # regular octahedra: three mutually perpendicular pairs at distance d*sqrt2 with one common midpoint
    far = [(a, b) for a in range(n) for b in range(a + 1, n) if abs(Dm[a, b] - d * 2 ** .5) < 1e-6]
    mids = {}
    for a, b in far: mids.setdefault(tuple(np.round((P[a] + P[b]) / 2, 5)), []).append(P[b] - P[a])
    for m, vs in mids.items():
        for x, y, z in itertools.combinations(vs, 3):
            if abs(x @ y) < 1e-6 and abs(x @ z) < 1e-6 and abs(y @ z) < 1e-6: cnt['regular octahedron'] += 1
    return dict(cnt)
def shape_key(P):
    P = np.array(P); return tuple(np.round(np.sort(np.linalg.norm(P[:, None] - P[None], axis=2).ravel()), 4))
DCP = 2 * (2 / 3) ** .5   # distance between neighbouring atoms of one close-packed layer
WORDS = os.environ.get('WORDS', 'AB,ABC,ABAC,ABCACB').split(','); N = int(os.environ.get('N', '4'))
for st in WORDS:
    lab = hc(st)
    for k in range(len(st)):
        for u in (0, 1):
            S = shells(st, k, u, N); print(f'{st} ({lab}) bilayer {k} [{lab[k]}] {"upper" if u else "lower"}:')
            for n in range(1, N + 1):
                P = [pos(v) for v in S[n]]
                U = [pos(v) for m in range(n + 1) for v in S[m]]
                print(f'   shell {n}: {hull_name(P)}; regular tetrahedra (edge = layer spacing) in shells 0..{n}: {platonic_subsets(U, DCP)}', flush=True)
PAIRS = [(('ABAC', 0, 0), ('ABACBABC', 2, 0)), (('ABAC', 0, 1), ('ABACBABC', 2, 1))]   # 4H h vs 8H middle c (coincidence)
for A, B in PAIRS:
    SA, SB = shells(*A, N), shells(*B, N)
    same = [n for n in range(1, N + 1) if shape_key([pos(v) for v in SA[n]]) == shape_key([pos(v) for v in SB[n]])]
    print(f'coincidence pair {A} vs {B}: shells with the same SHAPE (pairwise distances): {same} of 1..{N}')
print('survey report (no claim)')
