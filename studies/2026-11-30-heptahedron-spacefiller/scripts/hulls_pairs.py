# Two-piece hulls of the five DICTO Heptahedra (30 Nov 2026, DICTO "start with hulls idea"; with Claude (Anthropic)).
# By Lean M2a (Halves.lean), a piece cut from the tetrahedron (O, X1, X2, X3) is half of the parallelepiped on a_i = (2/3)(X_i - O);
# with its point reflection it makes that parallelepiped (a space-filler). Here: check the vertex sets agree, and name the hull
# by the angles between its edges and their lengths.
import itertools, numpy as np
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    T = [np.array(x, float) for x in S[nm][0]]; O = T[0]; A = [(2 / 3) * (T[i] - O) for i in (1, 2, 3)]
    half = [O + sum(p[i] * A[i] for i in range(3)) for p in itertools.product((0, 1), repeat=3) if sum(p) <= 1]
    half += [O + sum(((p[i] + q[i]) / 2) * A[i] for i in range(3)) for p in itertools.product((0, 1), repeat=3) for q in itertools.product((0, 1), repeat=3)
             if sum(p) == 1 and sum(q) == 2 and sum(abs(x - y) for x, y in zip(p, q)) == 1]
    piece = cut(S[nm][0])
    same = len(half) == 10 and all(min(np.linalg.norm(h - c) for c in piece) < 1e-9 for h in half)
    ok &= same
    L = [np.linalg.norm(a) for a in A]
    ang = [np.degrees(np.arccos(A[i] @ A[j] / L[i] / L[j])) for i, j in ((0, 1), (0, 2), (1, 2))]
    print(f"{nm:12s} piece = half of the parallelepiped: {same}; edge lengths {[round(x, 4) for x in L]}, angles {[round(x, 3) for x in ang]}")
print("reference: prolate golden rhombohedron 63.435 deg, oblate 116.565 deg (arccos(+-1/sqrt5))")
print("FINAL ok" if ok else "FINAL FAIL")
