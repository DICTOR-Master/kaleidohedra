# Top view of the open-sided 13-I cell (lateral planes over BA, AE, ED; roofs through CB, BA, ED, DC; truncations).
# Only a = hp/t and b = tau/t matter for the top view (vertical stretch is free). Draw the visible top edges.
import numpy as np, math, sys, json
from scipy.spatial import HalfspaceIntersection, ConvexHull
sys.path.insert(0,'.')
from open14 import pent
def cellV(al,a,b):
    t=1.0; hp=a; tau=b
    P=pent(al); cen=P.mean(0); H=[]
    for i in range(5):
        p,q=P[i],P[(i+1)%5]; n=np.array([q[1]-p[1],-(q[0]-p[0])]); n/=np.linalg.norm(n)
        if n@cen>n@p: n=-n
        d=n@p
        if i in (1,2,3): H.append([n[0],n[1],0,-d])
        if i in (0,1,3,4):
            H.append([t*n[0],t*n[1],1,-hp-t*d]); H.append([t*n[0],t*n[1],-1,-hp-t*d])
    H.append([0,0,1,-(hp+tau)]); H.append([0,0,-1,-(hp+tau)])
    H=np.array(H); hs=HalfspaceIntersection(H,np.array([cen[0],cen[1],0.0])); V=hs.intersections
    return P,V,H
def top_edges(V,H):
    # faces with upward normal (nz>0) or vertical; edges of upward faces, projected
    hull=ConvexHull(V); E=set(); F={}
    for s,e in zip(hull.simplices,np.round(hull.equations,7)): F.setdefault(tuple(e),set()).update(s)
    up=[k for k in F if k[2]>1e-6]
    def ring(ids,e):
        ids=list(ids); c=V[ids].mean(0); n=np.array(e[:3]); u=V[ids[0]]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
        return sorted(ids,key=lambda i: math.atan2((V[i]-c)@w,(V[i]-c)@u))
    for k in up:
        r=ring(F[k],k)
        for i in range(len(r)): E.add(tuple(sorted((r[i],r[(i+1)%len(r)]))))
    return E
if __name__=='__main__':
    al,a,b=map(float,sys.argv[1:4])
    P,V,H=cellV(al,a,b); E=top_edges(V,H)
    print('P',np.round(P,4).tolist())
    xy=V[:,:2]; print('vertices top-view (x,y,z):'); [print(i,np.round(V[i],4).tolist()) for i in range(len(V))]
    print('top edges',sorted(E))
    hullxy=ConvexHull(xy); print('silhouette',[np.round(xy[i],4).tolist() for i in hullxy.vertices])
    json.dump(dict(V=V.tolist(),E=[list(map(int,e)) for e in E],P=P.tolist()),open('tv.json','w'))
