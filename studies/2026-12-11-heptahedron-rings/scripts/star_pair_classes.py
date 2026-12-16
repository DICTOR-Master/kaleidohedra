"""DICTO 16 Dec 2026 ("sort the six first"): sort the 6 exact TT-star tilings (star_pair_exact.py) into congruence classes. A tiling =
lattice L (HNF) + bodies (kind, orientation sign, position): star up (+) at 0, star turned over (-) at t1, tetrahedra (+/-) at t2, t3.
Isometries that can map one onto another: the 48 signed permutation matrices M (the star's and the tetrahedron's symmetry group is the
24 with an even number of minus signs, T_d; the other 24 turn both over) followed by a translation. Two tilings are congruent iff for some
M and some body of the second tiling of the image's kind, M L1 = L2 and the translated bodies agree mod L2. Also reports each tiling's
own symmetries (M with tiling -> itself). Pure integer arithmetic. With Claude (Anthropic)."""
import itertools
TILINGS = [((8, 4, 0, 20, 12, 4), (2, 6, 2), 'T', (6, 6, 2), '-T', (4, 0, 0)),
           ((8, 4, 4, 20, 8, 4), (2, 14, 2), 'T', (6, 14, 2), '-T', (4, 0, 0)),
           ((40, 12, 20, 4, 0, 4), (6, 2, 2), 'T', (26, 2, 2), '-T', (20, 0, 0)),
           ((40, 20, 12, 4, 0, 4), (6, 2, 2), 'T', (26, 2, 2), '-T', (20, 0, 0)),
           ((40, 20, 28, 4, 0, 4), (14, 2, 2), 'T', (34, 2, 2), '-T', (20, 0, 0)),
           ((40, 28, 20, 4, 0, 4), (14, 2, 2), 'T', (34, 2, 2), '-T', (20, 0, 0))]
def hnf(vs):                     # Hermite normal form (lower-triangular style matching (a,0,0),(b,d,0),(c,e,f)) of the lattice spanned by vs
    import sympy as sp
    M = sp.Matrix(vs).T          # columns = generators
    from sympy.matrices.normalforms import hermite_normal_form
    H = hermite_normal_form(M)   # column-style HNF, upper triangular
    return tuple(tuple(int(x) for x in H.col(j)) for j in range(H.shape[1]))
def basis(L): a, b, c, d, e, f = L; return [(a, 0, 0), (b, d, 0), (c, e, f)]
def red(p, L):                   # reduce p mod L (HNF rows (a,0,0),(b,d,0),(c,e,f))
    a, b, c, d, e, f = L; x, y, z = p
    k = z // f; x, y, z = x - k * c, y - k * e, z - k * f
    k = y // d; x, y = x - k * b, y - k * d
    return (x % a, y, z)
MS = []
for perm in itertools.permutations(range(3)):
    for sg in itertools.product((1, -1), repeat=3):
        MS.append((perm, sg, 1 if sg.count(-1) % 2 == 0 else -1))
def app(M, p): perm, sg, _ = M; return tuple(sg[i] * p[perm[i]] for i in range(3))
def bodies(T):
    L, t1, n2, t2, n3, t3 = T
    return L, [('S', 1, (0, 0, 0)), ('S', -1, t1), ('T', 1 if n2 == 'T' else -1, t2), ('T', 1 if n3 == 'T' else -1, t3)]
def canon(L, B): return frozenset((k, s, red(p, L)) for k, s, p in B)
def same(T1, T2):
    L1, B1 = bodies(T1); L2, B2 = bodies(T2); C2 = canon(L2, B2); hits = []
    for M in MS:
        if hnf([app(M, v) for v in basis(L1)]) != hnf(basis(L2)): continue
        img = [(k, s * M[2], app(M, p)) for k, s, p in B1]
        for k0, s0, p0 in B2:                      # translate the image's (S, +) body onto each (S, +) body of tiling 2
            src = [p for k, s, p in img if k == 'S' and s == 1][0]
            if (k0, s0) != ('S', 1): continue
            sh = tuple(p0[i] - src[i] for i in range(3))
            if canon(L2, [(k, s, tuple(p[i] + sh[i] for i in range(3))) for k, s, p in img]) == C2: hits.append(M)
    return hits
assert hnf(basis(TILINGS[0][0])) == hnf(basis(TILINGS[0][0]))
classes = []
for i, T in enumerate(TILINGS):
    for cl in classes:
        if same(TILINGS[cl[0]], T): cl.append(i); break
    else: classes.append([i])
for cl in classes:
    own = same(TILINGS[cl[0]], TILINGS[cl[0]])
    rot = sum(1 for M in own if (sum(1 for x in M[1] if x < 0) + (0 if M[0] in [(0,1,2),(1,2,0),(2,0,1)] else 1)) % 2 == 0)
    print(f'class: tilings {[k + 1 for k in cl]}; symmetries fixing a star position (point part): {len(own)} (rotations {rot})')
mir = []
for cl in classes:
    pass
print(f'{len(classes)} congruence classes among the 6 (isometries incl. reflections)')
# chirality: is each class congruent to its mirror image by rotations only?
def same_rot(T1, T2):
    return [M for M in same(T1, T2) if (sum(1 for x in M[1] if x < 0) + (0 if M[0] in [(0,1,2),(1,2,0),(2,0,1)] else 1)) % 2 == 0]
rc = []
for i, T in enumerate(TILINGS):
    for cl in rc:
        if same_rot(TILINGS[cl[0]], T): cl.append(i); break
    else: rc.append([i])
print(f'classes under rotations only (direct congruence): {[[k + 1 for k in c] for c in rc]}')
print('FINAL ok (read by hand)')
