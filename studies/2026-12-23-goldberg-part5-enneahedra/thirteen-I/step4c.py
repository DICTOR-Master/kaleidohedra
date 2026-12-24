import numpy as np, math, sys, json, itertools
from collections import Counter
from scipy.spatial import ConvexHull
from scipy.linalg import null_space
from shapely.geometry import Polygon, Point
import congruent as C
from overlay import solve
vy=float(sys.argv[1]) if len(sys.argv)>1 else abs(C.a[0])
v=np.array([0.0,vy])
keep=[(R,t,s) for R,t in C.G for s in (+1,-1) if C.inlat(R@v - s*v)]
def extra(cls,cid,pts,n):
    rows=[]
    for R,t,s in keep:
        for p in pts:
            q=R@np.asarray(p)+t
            ci=cls(q) if s==1 else cls(q+v); cj=cls(p)
            if ci not in cid or cj not in cid: continue
            row=np.zeros(n+2)
            if s==1: row[cid[ci]]+=1; row[cid[cj]]-=1
            else: row[cid[ci]]+=1; row[cid[cj]]+=1; row[n]=-1
            rows.append(row)
    return rows
out,(regions,RV,classes,cid,res,Aeq,Aub,pts)=solve(C.tiles,C.L,v,R=4.0,extra=extra)
n=len(classes)
print('shift',round(vy,4),'stack symmetries',len(keep),'classes',n,'dim (f,K) after symmetry',out['equality_solution_dim'],'margin',out['margin'])
if not out['margin']: sys.exit()
def cls(p):
    c=C.Linv@np.asarray(p); c=c-np.floor(c+1e-9); return tuple(np.round(np.round(c,6)%1.0,6))
P=Polygon(C.P); Pv=Polygon(C.P+v)
top=[p for p in pts if P.distance(Point(p))<1e-6]
bot=[(q[0]-v[0],q[1]-v[1]) for q in pts if Pv.distance(Point(q))<1e-6]
ns=null_space(Aeq[:, :n+2][:, :n+1]) if False else None
x0=res.x[:n]
def cell(x,H):
    f=lambda p: x[cid[cls(p)]]
    V=[(p[0],p[1],f(p)) for p in top]+[(p[0],p[1],f((p[0]+v[0],p[1]+v[1]))-H) for p in bot]
    V=np.unique(np.round(np.array(V),9),axis=0); hull=ConvexHull(V)
    planes={}
    for k,e in enumerate(np.round(hull.equations,6)): planes.setdefault(tuple(e),set()).update(hull.simplices[k])
    hv=set(hull.vertices)
    sizes=Counter(len(s & hv) for s in planes.values())
    F=len(planes); Vn=len(hv); return F, Vn+F-2, Vn, dict(sorted(sizes.items())), hull.volume
# H range: minimal H keeping top >= bottom at every point of P (both piecewise affine: check at all breakpoints)
def gap(x):
    f=lambda p: x[cid[cls(p)]]
    vals=[]
    for p in top+bot:
        # top at p: min over top planes is f where p is a vertex; use hull-free check at common breakpoints only
        pass
    return None
print('top points',len(top),'bottom points',len(bot))
for H in [0.2,0.4,0.6,0.8,1.0,1.5,2.0,3.0]:
    try: print('H',H,cell(x0,H))
    except Exception as e: print('H',H,'fail',e)
json.dump(dict(classes=[list(c) for c in classes],f=[float(t) for t in x0],K=float(res.x[n]),vy=vy),open('step4c_sol.json','w'))
