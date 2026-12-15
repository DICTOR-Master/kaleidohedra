import numpy as np, itertools
exec(open('roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull, HalfspaceIntersection
c=2/3
# sector over the cube face x = 2/3: x >= |y|, x >= |z|, x >= 2/3; intersect with each D piece (convex) -> union = pitted roof
SEC=np.array([[-1,1,0,0],[-1,-1,0,0],[-1,0,1,0],[-1,0,-1,0],[-1,0,0,c]],float)   # rows a.x + d <= 0
parts=[]
for P in Dp:
    E=ConvexHull(P).equations; hs=np.r_[E,SEC]
    # find interior point by LP
    from scipy.optimize import linprog
    A=hs[:,:3]; b=-hs[:,3]; nrm=np.linalg.norm(A,axis=1)
    res=linprog([0,0,0,-1],A_ub=np.c_[A,nrm],b_ub=b,bounds=[(None,None)]*3+[(0,None)])
    if not res.success or res.x[3]<1e-9: continue
    V=HalfspaceIntersection(hs,res.x[:3]).intersections; parts.append(ConvexHull(V))
vol=sum(h.volume for h in parts)
print('pitted roof (sector over one cube face): made of parts of',len(parts),'D pieces; volume',round(vol,6),' shell/6 =',round((12.864121-64/27)/6,6))
pts=np.unique(np.round(np.vstack([h.points[h.vertices] for h in parts]),7),axis=0)
print('x-range',pts[:,0].min().round(4),pts[:,0].max().round(4),' y-range',pts[:,1].min().round(4),pts[:,1].max().round(4),' z-range',pts[:,2].min().round(4),pts[:,2].max().round(4))
# which D pieces lie entirely in the sector beyond the cube (whole pieces in the roof)?
whole=0
for P in Dp:
    if all(np.all(SEC[:,:3]@p+SEC[:,3]<=1e-9) for p in P): whole+=1
print('whole D pieces inside this pitted roof:',whole)
