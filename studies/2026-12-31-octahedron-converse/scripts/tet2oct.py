"""T -> Oct(T) for Goldberg's tetrahedral space-fillers; checks the Dehn correspondence (edge lengths proportional,
angles pi - alpha) exactly, and prints the octahedron dihedral angles. Exact sympy."""
import sys, os, itertools
sys.path.insert(0, os.path.expanduser('~/octconv/scripts'))
from sympy import Matrix, sqrt, Rational as R, simplify, symbols, acos, pi, nsimplify, N, cos, trigsimp, radsimp
import octcore as oc

def area_vectors(P):
    # outward area vectors of tetra with vertices P[0..3]; face i opposite vertex i
    out = []
    cen = (P[0]+P[1]+P[2]+P[3])/4
    for i in range(4):
        q = [P[j] for j in range(4) if j != i]
        m = (q[1]-q[0]).cross(q[2]-q[0])/2
        if m.dot(q[0]-cen) < 0: m = -m
        out.append(m)
    return out

def oct_from_T(m):
    n1, n2, n3, n0 = m[0], m[1], m[2], -m[3]
    a, b, c = (n0-n1)/2, (n0-n2)/2, (n0-n3)/2
    A = Matrix.hstack(a, b, c)          # columns a,b,c ; u,v,w rows of A^-1
    Ai = A.inv()
    return Ai[0, :].T, Ai[1, :].T, Ai[2, :].T

def run(name, P):
    m = area_vectors(P)
    s = simplify(m[0]+m[1]+m[2]+m[3]); assert s == Matrix([0,0,0])
    u, v, w = oct_from_T(m)
    E = oc.edges(u, v, w)
    print('==', name)
    # T edge between faces i,j: vertices {0..3}-{i,j}
    TL = {}
    for i, j in itertools.combinations(range(4), 2):
        k, l = [x for x in range(4) if x not in (i, j)]
        TL[frozenset((i, j))] = simplify((P[k]-P[l]).dot(P[k]-P[l]))
        ca = simplify(-(m[i].dot(m[j]))/sqrt(m[i].dot(m[i])*m[j].dot(m[j])))
        TL[(i, j)] = ca
    ratios = set()
    for (X, Y, f, g, cs, L2) in E:
        # identify T face pair: faces f,g of Oct have normals n(f), n(g); match to m indices up to sign
        a, b, c = oc.dual(u, v, w)
        nf = f[0]*a+f[1]*b+f[2]*c; ng = g[0]*a+g[1]*b+g[2]*c
        idx = []
        for nn in (nf, ng):
            for t in range(4):
                if simplify(nn - m[t]) == Matrix([0,0,0]) or simplify(nn + m[t]) == Matrix([0,0,0]): idx.append(t)
        i, j = sorted(idx)
        r = simplify(L2 / TL[frozenset((i, j))]); ratios.add(r)
        # interior Oct angle cos = cs ; T angle cos = TL[(i,j)] ; check cs = -cosT
        assert simplify(cs + TL[(i, j)]) == 0, (cs, TL[(i, j)])
        print(f'  edge {X}{Y} faces T{i+1}{j+1}: cos beta = {radsimp(cs)}  beta = {N(acos(cs)*180/pi, 12)} deg  len^2 ratio {r}')
    print('  squared-length ratios Oct/T:', ratios)

a = symbols('a', positive=True)
s3 = sqrt(3)
fam = {
 'goldberg1': [Matrix([0,0,0]), Matrix([1,0,a]), Matrix([R(1,2),s3/2,2*a]), Matrix([0,0,3*a])],
 'goldberg2': [Matrix([0,0,0]), Matrix([1,0,a]), Matrix([R(1,2),s3/2,2*a]), Matrix([0,0,3*a/2])],
 'goldberg3': [Matrix([0,0,0]), Matrix([1,0,a]), Matrix([0,0,3*a]), Matrix([R(3,4),s3/4,3*a/2])],
 'sommerville2': [Matrix([0,0,0]), Matrix([0,0,1]), Matrix([1,1,1]), Matrix([1,-1,1])],
 'sommerville4': [Matrix([R(1,2),0,1]), Matrix([0,0,0]), Matrix([1,1,1]), Matrix([1,-1,1])],
}
if __name__ != "__main__": which = []
else: which = sys.argv[1:] or list(fam)
for nm in which:
    P = fam[nm]
    if nm.startswith('goldberg'):
        for av in (R(1,2), R(1,3)):
            run(f'{nm} a={av}', [p.subs(a, av) for p in P])
    else:
        run(nm, P)
