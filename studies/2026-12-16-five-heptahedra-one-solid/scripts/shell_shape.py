import numpy as np, itertools
exec(open('roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull, HalfspaceIntersection
c=2/3; cubeH=[]
for i in range(3):
    for s in (1,-1):
        e=np.zeros(4); e[i]=s; e[3]=-c; cubeH.append(e)
from collections import Counter
cnt=Counter(); vols=[]
for P in Dp:
    H=ConvexHull(P); E=H.equations
    # piece ∩ cube
    hs=np.r_[E, np.array(cubeH)]
    inner=HalfspaceIntersection(hs, np.array([0.001,0.001,0.001])*0+P.mean(0)*0.05) if True else None
    V=inner.intersections; vin=ConvexHull(V).volume
    planes=sum(1 for e in cubeH if np.any(np.abs(V@e[:3]+e[3])<1e-9) and np.ptp(V@e[:3])>1e-9 and ConvexHull(V).volume>0)
    used=[k for k,e in enumerate(cubeH) if sum(np.abs(V@e[:3]+e[3])<1e-9)>=3]
    cnt[len(used)]+=1; vols.append((H.volume, vin))
print('D pieces by number of cube faces cutting them:',dict(cnt))
v=np.array(vols); print('piece volume',round(v[0,0],6),'parts inside cube: min',round(v[:,1].min(),6),'max',round(v[:,1].max(),6),'sum',round(v[:,1].sum(),6),'(cube 64/27 =',round(64/27,6),')')
