"""The achiral set of Goldberg's 5-I (the general triangular prism), exactly.

usage:  achiral_5I.py            (needs sympy)

Corners  q_i = B u_i  with  B = (b | c | d),  b = (b1,0,0), c = (c1,c2,0), d = (d1,d2,d3),  b1 c2 d3 != 0,  and
u_0..u_5 = 000, 100, 010, 001, 101, 011.  An isometry of the prism onto itself is affine and permutes the corners,
q_i -> q_pi(i).  For each of the 720 corner maps pi:
 1. an affine map with that action exists only if  u_pi(4) + u_pi(0) = u_pi(1) + u_pi(3)  and
    u_pi(5) + u_pi(0) = u_pi(2) + u_pi(3)  (b, c, d are independent, so the relations hold in the lattice);
 2. its linear part is  B M B^-1  with the integer matrix  M = (u_pi(1) - u_pi(0) | u_pi(2) - u_pi(0) | u_pi(3) - u_pi(0)),
    of determinant det M;
 3. it is an isometry exactly when  M^T G M = G,  G = B^T B  the Gram matrix: polynomial conditions on the parameters.
The achiral set is the union of the solution sets of 3 over the maps with det M = -1.
"""
import itertools, sympy as sp

b1, c1, c2, d1, d2, d3 = sp.symbols("b1 c1 c2 d1 d2 d3", real=True)
U = [sp.Matrix(v) for v in [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 0, 1), (0, 1, 1)]]
B = sp.Matrix([[b1, c1, d1], [0, c2, d2], [0, 0, d3]])
G = (B.T * B).applyfunc(sp.expand)
names = {(0, 1): "|b|^2", (0, 2): "b.c", (0, 3): "b.d", (1, 2): "|c|^2", (1, 3): "c.d", (2, 3): "|d|^2"}

affine = []
for pi in itertools.permutations(range(6)):
    if U[pi[4]] + U[pi[0]] != U[pi[1]] + U[pi[3]] or U[pi[5]] + U[pi[0]] != U[pi[2]] + U[pi[3]]:
        continue
    M = sp.Matrix.hstack(U[pi[1]] - U[pi[0]], U[pi[2]] - U[pi[0]], U[pi[3]] - U[pi[0]])
    affine.append((pi, M))
print("corner maps induced by affine maps: %d of 720" % len(affine))
for pi, M in affine:
    det = M.det()
    E = (M.T * G * M - G).applyfunc(sp.expand)
    eqs = sorted({sp.factor(E[i, j]) for i in range(3) for j in range(i, 3)} - {0}, key=str)
    gb = sp.groebner(eqs, d1, d2, c1, b1, c2, d3, order="lex") if eqs else None
    print("pi = %s  det M = %2d  isometry iff: %s" % (pi, det, "always" if not eqs else "; ".join("%s = 0" % e for e in eqs)))
    if det == -1:
        print("      reduced (b1 c2 d3 != 0):", [sp.factor(g) for g in gb.exprs])
