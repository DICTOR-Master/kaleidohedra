import numpy as np, itertools, json
exec(open('/tmp/hnet/hepta/roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull
phi=(1+5**.5)/2
def polys(V):
    h=ConvexHull(V); F={}
    for sm,eq in zip(h.simplices,h.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
    out=[]
    for k,f in F.items():
        P=h.points[list(f)]; c=P.mean(0); n=np.array(k[:3]); u=P[0]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
        out.append(P[np.argsort(np.arctan2((P-c)@w,(P-c)@u))].round(6).tolist())
    return out
c=2/3; Cu=np.array(list(itertools.product((-c,c),repeat=3))); Te=np.array([v for v in Cu if np.prod(np.sign(v))>0])
Oc=np.array([(a+b)/2 for a,b in itertools.combinations(Te,2)]); R=np.abs(Oc).sum(1).max()
Ic=np.array([np.roll(v,k) for v in [(0,1,phi),(0,-1,phi),(0,1,-phi),(0,-1,-phi)] for k in range(3)],float)*R/phi**2
assert np.allclose(np.abs(Ic).sum(1),R)
J={'pieces':[polys(P) for P in Dp],'D2':polys(DV*c),'C':polys(Cu),'T':polys(Te),'O':polys(Oc),'I':polys(Ic)}
open('data.js','w').write('window.DATA='+json.dumps(J)+';')
print('ok', len(J['pieces']))
