# DICTO · dictospheres.com — step 1 of the keyed DNA kit (DICTO's idea, 9 Dec 2026): the Boerdijk–Coxeter helix (tetrahelix: regular
# tetrahedra face to face; Boerdijk 1952, Coxeter) with each tetrahedron cut as in #126 (three corners cut at a third, one corner kept).
# Question: which choices of the kept corner make a sound column (consecutive pieces meet on the whole shared face, no overlaps)?
# Exact: every vertex in rational affine coordinates of the frame v0; v1 - v0, v2 - v0, v3 - v0 (all squared distances of the helix are
# rational: |v_n - v_m|^2 = (27/50)(1 - cos k theta) + k^2/10, k = |n - m|, cos theta = -2/3, cos k theta by Chebyshev; vertices
# (r cos n theta, r sin n theta, n h), r = 3 sqrt(3)/10, h = 1/sqrt(10), edge 1). With Claude (Anthropic).
from fractions import Fraction as Fr
import itertools, math

N = 40
cos = [Fr(1), Fr(-2, 3)]
for k in range(2, N + 2): cos.append(2 * Fr(-2, 3) * cos[-1] - cos[-2])
D = lambda k: Fr(27, 50) * (1 - cos[abs(k)]) + Fr(k * k, 10)
G = [[(D(i) + D(j) - D(i - j)) / 2 for j in (1, 2, 3)] for i in (1, 2, 3)]          # Gram of e_i = v_i - v0
def solve(M, b):
    M = [r[:] + [x] for r, x in zip(M, b)]
    for c in range(3):
        p = next(r for r in range(c, 3) if M[r][c] != 0); M[c], M[p] = M[p], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [a - f * b_ for a, b_ in zip(M[r], M[c])]
    return [M[i][3] / M[i][i] for i in range(3)]
V = [solve(G, [(D(i) + D(n) - D(n - i)) / 2 for i in (1, 2, 3)]) for n in range(N)]
ip = lambda a, b: sum(a[i] * G[i][j] * b[j] for i in range(3) for j in range(3))
sub = lambda a, b: [x - y for x, y in zip(a, b)]
emb = all(ip(sub(V[n], V[m]), sub(V[n], V[m])) == D(n - m) for n in range(N) for m in range(n))
edges = all(D(k) == 1 for k in (1, 2, 3))
print('embedding: all', N * (N - 1) // 2, 'squared distances equal the helix formula:', emb, '| every tetrahedron regular, edge 1:', edges)

t = lambda P, Q: tuple(P[i] + (Q[i] - P[i]) / 3 for i in range(3))
def face_poly(tet, keep, face):
    """the piece's polygon on a face (3 vertex indices of the tetrahedron) as a frozenset of exact points."""
    O = tet[keep]; idx = [tet.index(f) for f in face]
    if keep in idx:                                                      # pentagon: O, and the two other corners cut
        A, B = [tet[i] for i in idx if i != keep]
        return frozenset([tuple(O), t(A, O), t(A, B), t(B, A), t(B, O)])
    A, B, C = [tet[i] for i in idx]                                      # hexagon
    return frozenset([t(A, B), t(B, A), t(B, C), t(C, B), t(C, A), t(A, C)])
tetv = lambda k: [V[k], V[k + 1], V[k + 2], V[k + 3]]
def shared(k):                                                           # face of T_k and T_{k+1}: v_{k+1}, v_{k+2}, v_{k+3}
    return [V[k + 1], V[k + 2], V[k + 3]]
# compatibility of kept corners (offset c in 0..3 of T_k = v_k..v_{k+3}); the same for every k by the screw symmetry, checked for k < 30
compat = {}
for a, b in itertools.product(range(4), repeat=2):
    res = {face_poly(tetv(k), a, shared(k)) == face_poly(tetv(k + 1), b, shared(k)) for k in range(30)}
    assert len(res) == 1; compat[(a, b)] = res.pop()
good = sorted(p for p, v in compat.items() if v); print('face-to-face pairs (offset in T_k, offset in T_k+1):', good)
# bi-infinite walks in the compatibility graph: every node with exactly one successor and one predecessor, one cycle through all
succ = {a: [b for b in range(4) if compat[(a, b)]] for a in range(4)}
cyc = []; a = 0
while a not in cyc and len(succ[a]) == 1: cyc.append(a); a = succ[a][0]
unique = all(len(succ[a]) == 1 for a in range(4)) and len(cyc) == 4
print('successor of each offset:', succ, '| one cycle through all four offsets (the walk is forced, 4 phases):', unique, cyc)
kept = [V[k + (3 - (k % 4))] for k in range(N - 3)]                     # the forced rule in one phase: offsets 3, 2, 1, 0, 3, ...
groups = sorted({tuple(map(float, p)) for p in map(tuple, kept)})
print('kept corners of T_0..T_%d: v_3, v_7, v_11, ... (every 4th vertex); pieces per kept corner:' % (N - 4),
      [sum(1 for k in range(N - 3) if kept[k] == V[4 * m + 3]) for m in range(4)])
# no overlaps: pieces lie in their tetrahedra; T_0 and T_m (m = 1, 2) separated by a plane through three of their corners; m >= 3 by height
zc = solve(G, [Fr(1), Fr(2), Fr(3)])                                    # height / h as a linear form: z(e_i) = i (in the dual sense)
z = lambda P: sum(P[i] * w for i, w in enumerate([sum(G[i][j] * zc[j] for j in range(3)) for i in range(3)]))
assert all(z(V[n]) == n for n in range(N))
def det3(a, b, c): return a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])
def separated(A, B):
    for p, q, r in itertools.combinations(A + B, 3):
        s = lambda X: det3(sub(q, p), sub(r, p), sub(X, p))
        if all(s(X) == 0 for X in A + B): continue
        sa = [s(X) for X in A]; sb = [s(X) for X in B]
        if (max(sa) <= 0 <= min(sb)) or (max(sb) <= 0 <= min(sa)): return True
    return False
sep = all(separated(tetv(0), tetv(m)) for m in (1, 2)) and all(separated(tetv(k), tetv(k + m)) for k in range(0, 20) for m in (1, 2))
hsep = all(max(z(P) for P in tetv(0)) <= min(z(P) for P in tetv(m)) for m in range(3, 20))
print('T_k, T_k+1 and T_k, T_k+2 separated by a plane (k < 20):', sep, '| T_0 below T_m for m >= 3 (heights 0..3 against m..m+3):', hsep)
# volumes: piece = 8/9 of its tetrahedron (#126), checked through the cut corners' determinant identity
vol = lambda A, B, C, Dd: det3(sub(B, A), sub(C, A), sub(Dd, A))
T = tetv(0); cut = sum(abs(vol(T[i], t(T[i], T[j]), t(T[i], T[k]), t(T[i], T[l]))) for i, j, k, l in [(1, 0, 2, 3), (2, 0, 1, 3), (3, 0, 1, 2)])
print('three cut corners together = 1/9 of the tetrahedron:', abs(cut) == abs(vol(*T)) * Fr(1, 9))
# twist and rise
th = math.degrees(math.acos(-2 / 3)); strand = 3 * th - 360
print(f'per piece: twist arccos(-2/3) = {th:.4f} deg (irrational fraction of a turn: 2 cos = -4/3 is not an algebraic integer, Niven), '
      f'rise h = 1/sqrt(10) = {1 / math.sqrt(10):.4f}, radius r = 3 sqrt(3)/10 = {3 * math.sqrt(3) / 10:.4f} (edge 1)')
print(f'each of the three strands (v_n, v_n+3, ...): twist 3 theta - 360 = {strand:.4f} deg (cos = {cos[3]}), {360 / strand:.4f} steps per turn, '
      f'rise 3h = {3 / math.sqrt(10):.4f}, rise/diameter = {3 / math.sqrt(10) / (2 * 3 * math.sqrt(3) / 10):.3f}')
print(f'B-DNA (Wikipedia table, opened 9 Dec 2026): twist 34.3 deg, 10.5 bp per turn, rise 3.32 A, diameter 20 A, rise/diameter = {3.32 / 20:.3f}')
# controls: the uniform rules (same offset in every tetrahedron) must fail; the forced rule shifted by one in one place must fail
ctrl_uniform = all(not compat[(a, a)] for a in range(4))
ctrl_break = not compat[(3, 3)] and not compat[(0, 2)]
ok = emb and edges and unique and sep and hsep and good == [(0, 3), (1, 0), (2, 1), (3, 2)] and ctrl_uniform and ctrl_break and abs(cut) == abs(vol(*T)) / 9
print('controls: every uniform rule fails:', ctrl_uniform, '| a broken step fails:', ctrl_break)
print('FINAL ok' if ok else 'FINAL FAIL')
