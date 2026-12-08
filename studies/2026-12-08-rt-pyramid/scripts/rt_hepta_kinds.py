# The rhombic triacontahedron (RT) cut as in #126 from its centre, each rhombus split at its centre: number of heptahedra and number of
# kinds (Gram matrix of the cone tetrahedron's edge vectors up to order; mirror images together), exact in Q(sqrt5). DICTO 9 Dec 2026:
# "can heptahedral division help it tile space". RT = zonohedron on the six five-fold axes (0, +-1, +-phi) cyclic; controls: the cube
# (zonohedron on the 3 coordinate axes: 6 faces, 24 pieces, 1 kind) and the rhombic dodecahedron (4 cube diagonals: 12 faces, 48 pieces,
# 1 kind). With Claude (Anthropic).
import itertools, sympy as sp
r5=sp.sqrt(5); phi=(1+r5)/2
def can(x): return sp.simplify(sp.radsimp(sp.expand(x)))
def zono_faces(G):
    F=[]
    for i,j in itertools.combinations(range(len(G)),2):
        n=G[i].cross(G[j])
        for sg in (1,-1):
            c=sp.zeros(3,1)
            for k in range(len(G)):
                if k in (i,j): continue
                d=can(n.dot(G[k])); assert d!=0
                c+=(sg*sp.sign(float(d)))*G[k]/2
            gi,gj=G[i]/2,G[j]/2
            F.append((c,[c+gi+gj,c+gi-gj,c-gi-gj,c-gi+gj]))
    return F
def count(G):
    F=zono_faces(G); K=set(); n=0
    for c,V in F:
        for k in range(4):
            vs=[c,V[k],V[(k+1)%4]]
            M=[[can(vs[p].dot(vs[q])) for q in range(3)] for p in range(3)]
            K.add(min(tuple(M[o[p]][o[q]] for p in range(3) for q in range(p,3)) for o in itertools.permutations(range(3)))); n+=1
    return len(F), n, len(K)
cube=[sp.Matrix(v) for v in ((1,0,0),(0,1,0),(0,0,1))]
rd=[sp.Matrix(v) for v in ((1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1))]
rt=[]
for cyc in range(3):
    for v in ((0,1,phi),(0,1,-phi)):
        w=list(v); rt.append(sp.Matrix(w[-cyc:]+w[:-cyc]))
c1=count(cube); c2=count(rd); r=count(rt)
print('control cube:', c1, '(expect 6 faces, 24 pieces, 1 kind)')
print('control RD:', c2, '(expect 12, 48, 1)')
print('RT:', r, '(faces, heptahedra, kinds)')
ok = c1==(6,24,1) and c2==(12,48,1) and r[0]==30 and r[1]==120
print('FINAL ok' if ok else 'FINAL FAIL')
