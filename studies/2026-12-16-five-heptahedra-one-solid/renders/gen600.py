import itertools, json, numpy as np
from scipy.spatial import ConvexHull
phi=(1+5**.5)/2; h=0.5
V=set()
for i in range(4):
    for s in (1,-1): v=[0.0]*4; v[i]=s; V.add(tuple(v))
for sg in itertools.product((h,-h),repeat=4): V.add(tuple(sg))
from sympy.combinatorics import Permutation
base=(phi/2,h,1/(2*phi),0.0)
for p in itertools.permutations(range(4)):
    if not Permutation(list(p)).is_even: continue
    for sg in itertools.product((1,-1),repeat=3):
        v=[0.0]*4; vals=[base[0]*sg[0],base[1]*sg[1],base[2]*sg[2],0.0]
        for k in range(4): v[p[k]]=vals[k]
        V.add(tuple(round(x,12)+0.0 for x in v))
V=np.array(sorted(V)); assert len(V)==120
C24=np.array([v for v in V if all(min(abs(abs(x)-t) for t in (0,0.5,1))<1e-9 for x in v)]); assert len(C24)==24
def layer(P,w): return P[np.abs(P[:,3]-w)<1e-9][:,:3]
def polys(P):
    hh=ConvexHull(P); F={}
    for sm,eq in zip(hh.simplices,hh.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
    out=[]
    for k,f in F.items():
        Q=P[list(f)]; m=Q.mean(0); n=np.array(k[:3]); u=Q[0]-m; u/=np.linalg.norm(u); w=np.cross(n,u); out.append(Q[np.argsort(np.arctan2((Q-m)@w,(Q-m)@u))].round(6).tolist())
    return out
cube=layer(C24,0.5); tet=np.array([v for v in cube if np.prod(np.sign(v))>0])
J={'I1':polys(layer(V,phi/2)),'D':polys(layer(V,0.5)),'C':polys(cube),'T':polys(tet),'I2':polys(layer(V,1/(2*phi))),'ID':polys(layer(V,0.0)),'O':polys(layer(C24,0.0))}
open('s600.js','w').write('window.S6='+json.dumps(J)+';'); print({k:len(v) for k,v in J.items()})
