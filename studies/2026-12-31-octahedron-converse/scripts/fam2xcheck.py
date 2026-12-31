import sys, os, itertools
sys.path.insert(0, os.path.expanduser('~/octconv/scripts'))
from sympy import Matrix, sqrt, Rational as R, simplify, nsimplify, radsimp
import octcore as oc, tet2oct as TO
def gram(ms):
    return [[radsimp(ms[i].dot(ms[j]) / sqrt(ms[i].dot(ms[i]) * ms[j].dot(ms[j]))) for j in range(4)] for i in range(4)]
P = [p.subs(TO.a, 1/sqrt(2)) for p in TO.fam['goldberg2']]
G1 = gram(TO.area_vectors(P))
u, v, w = [Matrix(r) for r in ([1, -3, 1], [1, 1, -3], [1, 1, 1])]
G2 = gram(oc.tetra_area_vectors(u, v, w))
print('goldberg2 a=1/sqrt2 normal cosines', G1)
print('X normal cosines', G2)
hits = [p for p in itertools.permutations(range(4)) if all(simplify(G1[i][j] - G2[p[i]][p[j]]) == 0 for i in range(4) for j in range(4))]
print('face permutations matching exactly:', hits)
