import sys,itertools
sys.path.insert(0,sys.argv[1])
from exact import *
for nm,P in [("five",[(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(2,0,0)]),("7-XXXV",[(1,-1,-1),(0,-1,-1),(1,-1,1),(0,-1,1),(1,1,1),(0,1,1),(0,0,2)])]:
    V,F,H=polytope(P)
    par=[(i,j) for i,j in itertools.combinations(range(len(H)),2) if all(x.sign()==0 for x in cross(H[i][0],H[j][0]))]
    print(nm,"faces",[(len(F[k]),[tuple(int(c.a) for c in V[v]) for v in sorted(F[k])]) for k in range(len(F))])
    print("  parallel facet pairs:",[(len(F[i]),len(F[j])) for i,j in par])
    Vv,Fv,_=V,F,H; print("  volume",volume(V,F))
