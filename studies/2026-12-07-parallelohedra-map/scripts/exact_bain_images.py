# Bain images of fcc's cut rhombic dodecahedron, EXACT (DICTO 8 Dec 2026: proofs more solid). Replaces the 'Bain' columns of
# sheared_hepta.py, whose stretch was not along a cube axis of its stacking (its image at c/a = 1 was not bcc). With Claude (Anthropic).
# Cubic frame: fcc neighbours (+-1, +-1, 0) etc.; Bain stretch diag(1, 1, s) along z; fcc -> bct with c/a = sqrt2 s (bct axes a/sqrt2);
# s = 1/sqrt2 gives bcc. Kinds as in exact_dicto_fcc.py (Gram matrix of the cone tetrahedron's edge vectors up to permutation).
import itertools, sympy as sp
exec(open('exact_dicto_fcc.py').read().split('L = lines()')[0])
C = [sp.Matrix(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]
exec('def faces(Gs):' + open('exact_dicto_fcc.py').read().split('def faces(Gs):')[1].split('def kinds(')[0])
Fc = faces(C)
def count(M):
    K = set()
    for nrm, c, V in Fc:
        S = (M * c).applyfunc(can); W = [(M * v).applyfunc(can) for v in V]
        for k in range(4): K.add(gram_kind(S, W[k], W[(k + 1) % 4]))
    return len(K)
# bcc check: image of the fcc lattice under s = 1/sqrt2 has 8 equal nearest neighbours
s = 1 / sp.sqrt(2); M = sp.diag(1, 1, s)
pts = [M * sp.Matrix(v) for v in itertools.product(range(-2, 3), repeat=3) if sum(v) % 2 == 0 and any(v)]
d2 = sorted(set(can(p.dot(p)) for p in pts), key=float); n1 = sum(1 for p in pts if can(p.dot(p)) == d2[0]); n2 = sum(1 for p in pts if can(p.dot(p)) == d2[1])
print(f'control: Bain image at s = 1/sqrt2 has {n1} nearest and {n2} next-nearest neighbours (bcc: 8 and 6)')
res = {}
for name, sv in (('identity (fcc)', sp.Integer(1)), ('c/a = 1.2', sp.Rational(6, 5) / sp.sqrt(2)), ('bcc (c/a = 1)', 1 / sp.sqrt(2))):
    res[name] = count(sp.diag(1, 1, sv)); print(f'Bain image {name}: 48 heptahedra, {res[name]} kinds (exact)')
print('FINAL ok' if (n1, n2) == (8, 6) and res['identity (fcc)'] == 1 else 'FINAL FAIL')
