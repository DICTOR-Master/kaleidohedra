# Own-planes model, generalised: prism over P (half height hp), top pyramid planes through the top edges except edge
# ut (uncut), bottom planes through the bottom edges except edge ub, all with the same inclination t (rising inward
# from the edge), truncations at heights hp + tau. Count faces by type. Controls: 14-VIII (apex 120): 4 rhombs,
# 2 kites, 8 hexagons; 13-I: 2 rhombs, 2 isosceles pentagons, 8 skew pentagons, 1 hexagon.
import numpy as np, math, sys, itertools
from collections import Counter
from scipy.spatial import HalfspaceIntersection, ConvexHull
sys.argv=[sys.argv[0]]
import shift13
def cell(al,hp,t,tau,ut,ub):
    P=shift13.pent(al); cen=P.mean(0); H=[]
    N=[];D=[]
    for i in range(5):
        n,d=shift13.outward(P,i); N.append(n); D.append(d)
        H.append([n[0],n[1],0,-d])
    for i in range(5):
        if i!=ut: H.append([t*N[i][0],t*N[i][1],1,-hp-t*D[i]])      # z <= hp + t(d - n.x)
        if i!=ub: H.append([t*N[i][0],t*N[i][1],-1,-hp-t*D[i]])
    H.append([0,0,1,-(hp+tau)]); H.append([0,0,-1,-(hp+tau)])
    hs=HalfspaceIntersection(np.array(H,float),np.array([cen[0],cen[1],0.0]))
    V=hs.intersections; hull=ConvexHull(V)
    planes={}
    for k,e in enumerate(np.round(hull.equations,7)): planes.setdefault(tuple(e),set()).update(hull.simplices[k])
    hv=set(hull.vertices); F=len(planes); Vn=len(hv)
    return F,Vn+F-2,Vn,Counter(len(s&hv) for s in planes.values())
for al,target in ((120,(14,)),(134,(13,))):
    hits=Counter()
    for ut,ub in itertools.product(range(5),repeat=2):
        for hp in (0.0,0.1,0.3,0.6):
            for t in (0.2,0.4,0.7,1.0,1.5,2.5):
                for tau in (0.05,0.1,0.2,0.35,0.5,0.8):
                    try: F,E,V,c=cell(al,hp,t,tau,ut,ub)
                    except Exception: continue
                    if F in target: hits[(ut,ub,F,E,V,tuple(sorted(c.items())))]+=1
    print('apex',al); [print(k,n) for k,n in hits.most_common(12)]
