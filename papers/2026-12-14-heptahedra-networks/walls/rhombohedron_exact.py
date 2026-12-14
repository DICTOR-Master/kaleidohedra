"""#136 v3 (DICTO 15 Dec 2026): the projected unit cube of each of the twenty cones is the prolate (acute) golden rhombohedron.
Exact (sympy): for every face, the three signed corner vectors have equal length and pairwise cos = 1/sqrt5 (> 0, so all
three angles at the corner are acute), and each rhombus face has diagonals in the ratio phi. With Claude (Anthropic)."""
import sympy as sp, itertools
r5 = sp.sqrt(5); f = (1 + r5) / 2
v = [sp.Matrix(x) for x in [(0, 1, f), (0, -1, f), (1, f, 0), (-1, f, 0), (f, 0, 1), (f, 0, -1)]]
T, F_ = True, False
faces = [[(T,0),(T,1),(T,4)],[(T,0),(T,1),(F_,5)],[(T,0),(T,2),(T,3)],[(T,0),(T,2),(T,4)],[(T,0),(T,3),(F_,5)],[(F_,0),(F_,1),(F_,4)],
 [(F_,0),(F_,1),(T,5)],[(F_,0),(F_,2),(F_,3)],[(F_,0),(F_,2),(F_,4)],[(F_,0),(F_,3),(T,5)],[(T,1),(F_,2),(F_,3)],[(T,1),(F_,2),(F_,5)],
 [(T,1),(F_,3),(T,4)],[(F_,1),(T,2),(T,3)],[(F_,1),(T,2),(T,5)],[(F_,1),(T,3),(F_,4)],[(T,2),(T,4),(T,5)],[(F_,2),(F_,4),(F_,5)],
 [(T,3),(F_,4),(F_,5)],[(F_,3),(T,4),(T,5)]]
ok = True
for fc in faces:
    e = [(1 if b else -1) * v[a] for b, a in fc]
    L = [sp.simplify(x.dot(x)) for x in e]
    ok &= all(sp.simplify(l - L[0]) == 0 for l in L)
    for x, y in itertools.combinations(e, 2):
        ok &= sp.simplify(x.dot(y) / L[0] - 1 / r5) == 0                       # cos = 1/sqrt5
        d1, d2 = x + y, x - y                                                   # rhombus diagonals
        ok &= sp.simplify(d1.dot(d1) / d2.dot(d2) - f ** 2) == 0               # ratio phi
print('faces checked', len(faces)); print('FINAL ok' if ok else 'FINAL FAIL')
