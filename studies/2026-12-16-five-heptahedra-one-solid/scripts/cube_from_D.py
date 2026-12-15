import numpy as np, itertools
exec(open('roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull, HalfspaceIntersection
c=2/3; CUB=np.array([[s*(i==0),s*(i==1),s*(i==2),-c] for i in range(3) for s in (1,-1)],float)
def nf(h):
    F={}
    for sm,eq in zip(h.simplices,h.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
    return sorted(len(f) for f in F.values())
def key(h):
    V=h.points[h.vertices]; d=sorted(np.round([np.linalg.norm(a-b) for a,b in itertools.combinations(V,2)],6)); return (round(h.volume,6), tuple(d))
from collections import defaultdict
cls=defaultdict(list)
for P in Dp:
    E=ConvexHull(P).equations; hs=np.r_[E,CUB]
    V=HalfspaceIntersection(hs,P.mean(0)*0.02).intersections; h=ConvexHull(V)
    ncut=sum(1 for e in CUB if np.sum(np.abs(V@e[:3]+e[3])<1e-9)>=3)
    cls[key(h)].append((ncut,len(nf(h)),nf(h),len(h.vertices)))
print('the cube |x|,|y|,|z| <= 2/3 = union of the 60 inner parts of the D pieces; congruence classes (volume, count, cube faces cutting, faces, face sides, vertices):')
for k,v in sorted(cls.items()): print('  vol',k[0],' x',len(v),' cut by',v[0][0],'cube face(s); faces',v[0][1],v[0][2],' vertices',v[0][3])
