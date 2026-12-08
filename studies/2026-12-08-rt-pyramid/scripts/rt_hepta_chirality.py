# Chirality of the single heptahedron of the cube, the RD and the RT centre cuts (DICTO 9 Dec 2026: "yes check chirality"). A #126
# heptahedron is fixed by its cone tetrahedron (O kept; C the face centre; V, W neighbouring corners); its symmetries are the isometries of
# that tetrahedron fixing O, so it is ACHIRAL exactly when some transposition of {C, V, W} preserves the Gram matrix of the edge vectors
# from O (a transposition of three vertices with O fixed is a reflection). Exact in Q(sqrt5). Controls: cube piece achiral (#126);
# RD piece chiral (the app has the RD heptahedron and its mirror twin). With Claude (Anthropic).
import itertools, sympy as sp
exec(open('rt_hepta_kinds.py').read().split('cube=[sp.Matrix')[0])
def chirality(G):
    c,V=zono_faces(G)[0]; vs=[c,V[0],V[1]]
    M=[[can(vs[p].dot(vs[q])) for q in range(3)] for p in range(3)]
    achiral=False
    for a,b in itertools.combinations(range(3),2):
        s=list(range(3)); s[a],s[b]=s[b],s[a]
        if all(can(M[s[p]][s[q]]-M[p][q])==0 for p in range(3) for q in range(3)): achiral=True
    return 'achiral' if achiral else 'chiral'
cube=[sp.Matrix(v) for v in ((1,0,0),(0,1,0),(0,0,1))]
rd=[sp.Matrix(v) for v in ((1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1))]
rt=[]
for cyc in range(3):
    for v in ((0,1,phi),(0,1,-phi)):
        w=list(v); rt.append(sp.Matrix(w[-cyc:]+w[:-cyc]))
r={'cube':chirality(cube),'RD':chirality(rd),'RT':chirality(rt)}
print(r)
print('FINAL ok' if r['cube']=='achiral' and r['RD']=='chiral' else 'FINAL FAIL (controls)')
