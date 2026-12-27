# DICTO 27 Dec: the grey 8-faced halves (Fig. 11) - face areas; what dropping the small face gives. FINAL ok when all three rows done.
import sys, numpy as np; sys.argv=sys.argv[:1]+['/dev/null']
src=open('fig_halves.py').read(); exec(src[:src.index('ok = True; rows_out')])
from scipy.spatial import HalfspaceIntersection
def faces(Q):
    h=ConvexHull(Q); out={}
    for eq,s in zip(h.equations,h.simplices):
        key=tuple(np.round(eq,6)); out.setdefault(key,set()).update(s)
    res=[]
    for key,idx in out.items():
        pts=Q[list(idx)]; n=np.array(key[:3]); c=pts.mean(0); u=np.cross(n,[1,0,0] if abs(n[0])<.9 else [0,1,0]); u/=np.linalg.norm(u); v=np.cross(n,u)
        P2=np.c_[(pts-c)@u,(pts-c)@v]; a=ConvexHull(P2).volume if len(pts)>2 else 0; res.append((a,np.array(key)))
    return sorted(res,key=lambda z:z[0])
DONE=[]
for name,P,plane,f,zc,tomap in ROWS:
    bks=sorted(set(round((p[2]-zc)/f(p),12) for p in P if abs(f(p))>1e-12 and (p[2]-zc)/f(p)>1e-9))
    i0=[i for i in range(len(bks))][0]
    a,b=bks[0],bks[1]; print(name,'8-face regime k in (%.4f, %.4f)'%(a,b))
    for k in [a+(b-a)*t for t in (0.05,0.25,0.5,0.75,0.95)]:
        n,c=plane(k); Q=clip(P,n,c); Q=tomap(Q) if tomap else Q; F=faces(Q); tot=sum(x for x,_ in F)
        small=[round(x/tot,4) for x,_ in F[:3]]
        # drop the smallest face: intersect the other half-spaces
        H=np.array([e for _,e in F[1:]]); vol0=ConvexHull(Q).volume
        try:
            hs=HalfspaceIntersection(H,Q.mean(0)); R=hs.intersections; hr=ConvexHull(R); V,Fn,E=counts(R); grow=hr.volume/vol0-1
            drop='drop smallest -> %d corners %d faces %d edges, volume +%.2f%%'%(V,Fn,E,100*grow)
        except Exception as ex: drop='drop smallest -> unbounded/fail (%s)'%type(ex).__name__
        DONE.append(drop.startswith('drop smallest -> 10 corners 7 faces'))
        print('  k=%.4f  smallest faces as share of surface %s; %s'%(k,small,drop))
print('FINAL ok' if len(DONE)==15 and all(DONE) else 'FINAL FAIL (a chipless solid is not 10/7/15)')
