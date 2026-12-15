import numpy as np, itertools, json
exec(open('/tmp/hnet/hepta/roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull, HalfspaceIntersection
c=2/3; CUB=np.array([[s*(i==0),s*(i==1),s*(i==2),-c] for i in range(3) for s in (1,-1)],float)
tris={'A':[],'B':[],'C':[]}
for P in Dp:
    hs=np.r_[ConvexHull(P).equations,CUB]; V=HalfspaceIntersection(hs,P.mean(0)*0.02).intersections
    V=np.unique(V.round(9),axis=0); h=ConvexHull(V); vol=h.volume; k='A' if vol<0.03 else ('B' if vol<0.043 else 'C')
    for i in range(3):
        for s in (1,-1):
            F=[v for v in V if abs(v[i]-s*c)<1e-9]
            if len(F)>=3:
                F=np.array(F); m=F.mean(0); n=np.zeros(3); n[i]=s; u=F[0]-m; u/=np.linalg.norm(u); w=np.cross(n,u)
                tris[k].append(F[np.argsort(np.arctan2((F-m)@w,(F-m)@u))].round(6).tolist())
D2=(DV*c); h=ConvexHull(D2); F={}
for sm,eq in zip(h.simplices,h.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
d2=[]
for kk,f in F.items():
    P=D2[list(f)]; m=P.mean(0); n=np.array(kk[:3]); u=P[0]-m; u/=np.linalg.norm(u); w=np.cross(n,u); d2.append(P[np.argsort(np.arctan2((P-m)@w,(P-m)@u))].round(6).tolist())
json.dump({'tris':tris,'D2':d2},open('rh.json','w')); open('rh.js','w').write('window.RH='+json.dumps({'tris':tris,'D2':d2})+';')
print({k:len(v) for k,v in tris.items()})
