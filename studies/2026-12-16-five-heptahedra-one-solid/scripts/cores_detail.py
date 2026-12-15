import numpy as np, itertools
exec(open('roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull, HalfspaceIntersection
c=2/3; CUB=np.array([[s*(i==0),s*(i==1),s*(i==2),-c] for i in range(3) for s in (1,-1)],float)
seen={}
for P in Dp:
    hs=np.r_[ConvexHull(P).equations,CUB]; V=HalfspaceIntersection(hs,P.mean(0)*0.02).intersections
    V=np.unique(V.round(9),axis=0); h=ConvexHull(V); k=round(h.volume,6)
    if k in seen: continue
    base=[v for v in V if np.linalg.norm(v)>1e-9]
    onfaces=sorted({(i,int(np.sign(v[i]))) for v in base for i in range(3) if abs(abs(v[i])-c)<1e-9})
    seen[k]=1
    print(f'core volume {k}: {len(V)} vertices; apex = centre; base on cube face(s) {onfaces}')
    for v in base: print('    base vertex', np.round(v/c,6), ' (in cube half-edge units)')
