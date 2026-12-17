"""Q5 (DICTO 18 Dec 2026: "did you ever try HexOct pieces with atom counts to see if they matched; they seem similar in so many
ways to Heptahedra"). Purpose: count HexOct pieces outward through shared faces and compare with the atom counts of the diamond
stackings (Hägg sum rule), the atomic-cell contact counts (Theorem 4) and the sphere-packing counts (Conway-Sloane).
Pilot: weight lambda = 3/8, stackings ABC (c), AB (h), ABCB (4H), ABCACB (6H); two levels: (P) the tile pieces (half octahedral
pieces and tetrahedral pieces, as tiles.py cuts them), (T) the whole layer tiles (one per ball). Adjacency = sharing a face of
positive area, tested exactly (Fractions) in lattice coordinates (face sharing is affine, no metric needed). With Claude (Anthropic).
Usage: q5_counts.py N"""
import sys, os, itertools
from fractions import Fraction as Fr
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-10-29-hexoct-cover/scripts'))
from tiles import tile
from stackings import POS
N = int(sys.argv[1]) if len(sys.argv) > 1 else 8
LAM = Fr(3, 8)
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def facets(V):
    """outward facet planes (n, d) with n.x <= d, and the corners on each"""
    V = list(set(V)); F = {}
    for a, b, c in itertools.combinations(V, 3):
        n = cross(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, v) - d for v in V]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d
        else: continue
        g = max(abs(x) for x in n); n = tuple(x / g for x in n); d = d / g
        if (n, d) not in F: F[(n, d)] = [v for v in V if dot(n, v) == d]
    return F
def area2(P, ax):   # twice the signed area of a polygon projected along axis ax
    i, j = [k for k in range(3) if k != ax]
    return sum(P[k][i] * P[(k + 1) % len(P)][j] - P[(k + 1) % len(P)][i] * P[k][j] for k in range(len(P)))
def hull2(P, ax):
    i, j = [k for k in range(3) if k != ax]; P = sorted(set(P), key=lambda p: (p[i], p[j]))
    if len(P) < 3: return P
    def cr(o, a, b): return (a[i] - o[i]) * (b[j] - o[j]) - (a[j] - o[j]) * (b[i] - o[i])
    lo, hi = [], []
    for p in P:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(P):
        while len(hi) >= 2 and cr(hi[-2], hi[-1], p) <= 0: hi.pop()
        hi.append(p)
    return lo[:-1] + hi[:-1]
def clip(P, Q, ax):
    """intersection of convex polygons P, Q (ccw in the projection), Sutherland-Hodgman"""
    i, j = [k for k in range(3) if k != ax]
    def side(a, b, p): return (b[i] - a[i]) * (p[j] - a[j]) - (b[j] - a[j]) * (p[i] - a[i])
    out = P
    for k in range(len(Q)):
        a, b = Q[k], Q[(k + 1) % len(Q)]; inp = out; out = []
        for m in range(len(inp)):
            p, q = inp[m], inp[(m + 1) % len(inp)]; sp, sq = side(a, b, p), side(a, b, q)
            if sp >= 0: out.append(p)
            if (sp > 0 > sq) or (sp < 0 < sq):
                t = sp / (sp - sq); out.append(tuple(p[r] + t * (q[r] - p[r]) for r in range(3)))
        if not out: return []
    return out
def share_face(FA, VB):
    for (n, d), onA in FA.items():
        s = [dot(n, v) - d for v in VB]
        if any(x > 0 for x in s) and all(x >= 0 for x in s):
            onB = [v for v, x in zip(VB, s) if x == 0]
            if len(onB) < 3: continue
            ax = max(range(3), key=lambda k: abs(n[k]))
            P, Q = hull2(onA, ax), hull2(onB, ax)
            if len(P) < 3 or len(Q) < 3: continue
            if area2(P, ax) < 0: P = P[::-1]
            if area2(Q, ax) < 0: Q = Q[::-1]
            I = clip(P, Q, ax)
            if len(I) >= 3 and area2(hull2(I, ax), ax) != 0: return True
    return False
def pieces_of(word):
    n = len(word); P = []
    for L in range(n):
        ball = (*POS[word[L]], Fr(L))
        for kind, up, site, X, _ in tile(word, L, LAM)[0]:
            # the engine gives each piece at some lattice translate; take the one whose site is nearest layer L's ball
            q = lambda i, j: (site[0] + i) ** 2 + (site[0] + i) * (site[1] + j) + (site[1] + j) ** 2
            i, j = min(itertools.product(range(-3, 4), repeat=2), key=lambda t: q(*t))
            P.append((L, kind, up, [(x[0] + i + ball[0], x[1] + j + ball[1], x[2] + ball[2]) for x in X]))
    return P
def adjacency(base, n):
    """for each base cell b: list of (b2, (di, dj, dk)) with b2 shifted by lattice (di, dj) and period dk sharing a face"""
    F = [facets(V) for V in base]; adj = []
    for a in range(len(base)):
        out = []
        for b in range(len(base)):
            for di, dj, dk in itertools.product(range(-2, 3), range(-2, 3), range(-1, 2)):
                if a == b and (di, dj, dk) == (0, 0, 0): continue
                VB = [(v[0] + di, v[1] + dj, v[2] + dk * n) for v in base[b]]
                if share_face(F[a], VB): out.append((b, (di, dj, dk)))
        adj.append(out)
    return adj
def shells(adj, start, N):
    s0 = (start, (0, 0, 0)); seen = {s0}; front = [s0]; out = [1]
    for _ in range(N):
        nxt = set()
        for b, t in front:
            for b2, d in adj[b]:
                w = (b2, (t[0] + d[0], t[1] + d[1], t[2] + d[2]))
                if w not in seen: nxt.add(w)
        seen |= nxt; front = list(nxt); out.append(len(nxt))
    return out
for word, name in (('ABC', 'c (fcc / cubic diamond)'), ('AB', 'h (hcp / lonsdaleite)'), ('ABCB', '4H'), ('ABCACB', '6H')):
    n = len(word); P = pieces_of(word)
    base = [V for _, _, _, V in P]; adj = adjacency(base, n)
    print(f'{name}, {word}: {len(base)} tile pieces per period', flush=True)
    for k, (L, kind, up, V) in enumerate(P):
        print(f'  piece {k}: layer {L} {kind}{"" if up is None else (" upper half" if up else " lower half")}, {len(set(V))} corners, '
              f'{len(adj[k])} face neighbours; outward: {shells(adj, k, N)}', flush=True)
    # whole tiles: merge the pieces of one layer (cells = layers L with translations)
    tadj = []
    for L in range(n):
        ks = [k for k, p in enumerate(P) if p[0] == L]; out = set()
        for k in ks:
            for b2, d in adj[k]:
                if P[b2][0] != L or d != (0, 0, 0): out.add((P[b2][0], d))
        tadj.append(sorted(out))
    for L in range(n):
        print(f'  tile of layer {L}: {len(tadj[L])} face neighbours; outward: {shells(tadj, L, N)}', flush=True)
print('Reference: cubic diamond atoms 1, 4, 12, 24, 42, 64, 92, 124; lonsdaleite 1, 4, 12, 25, 44, 67, 96, 130; fcc 1, 12, 42, 92, '
      '162, 252; hcp 1, 12, 44, 96, 170, 264; diamond atomic cells (Theorem 4) 1, 16, 66, 156, 286; lonsdaleite cells 1, 11, 41, 95, 173')
print('FINAL ok (pilot: counts printed for comparison)')
