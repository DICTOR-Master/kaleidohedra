# Overlay solver (DICTO's convex/concave reading). Two layers of a periodic 2D tiling T and T+v. The interface
# z = f(x,y) is periodic, affine on every region P∩(P'+v) of the overlay, concave (ridges) across upper-tiling edges
# inside a lower cell, convex (valleys) across lower-tiling edges inside an upper cell. Unknowns: f at vertex classes
# (mod the lattice). LP: maximise the crease margin t with |f| <= 1. Reports the equality-solution dimension too.
import numpy as np, math, itertools, sys, json
from shapely.geometry import Polygon, Point, LineString
from scipy.optimize import linprog
from scipy.linalg import null_space
def solve(tiles, L, v, R=3.5, tol=1e-7, label='', extra=None):
    Linv=np.linalg.inv(L)
    def cls(p):
        c=Linv@np.asarray(p); c=c-np.floor(c+1e-9); c=np.round(c,6)%1.0; return tuple(np.round(c,6))
    lower=[Polygon(t) for t in tiles]; upper=[Polygon(np.asarray(t)+v) for t in tiles]
    regions=[]
    for i,P in enumerate(lower):
        if np.linalg.norm(np.asarray(P.centroid.coords[0]))>R: continue
        for j,Q in enumerate(upper):
            X=P.intersection(Q)
            if X.area>1e-6: regions.append((i,j,X))
    pts=[]
    for _,_,X in regions:
        for p in X.exterior.coords[:-1]:
            if not any(np.hypot(p[0]-q[0],p[1]-q[1])<1e-6 for q in pts): pts.append(p)
    classes=sorted(set(cls(p) for p in pts)); cid={c:k for k,c in enumerate(classes)}; n=len(classes)
    def var(p): return cid[cls(p)]
    # region vertex sets incl. points on the boundary
    RV=[]
    for i,j,X in regions:
        b=X.exterior; RV.append([p for p in pts if b.distance(Point(p))<1e-6])
    Aeq=[];beq=[]
    def bary(p,q,s,r):
        M=np.array([[p[0],q[0],s[0]],[p[1],q[1],s[1]],[1,1,1]]); return np.linalg.solve(M,[r[0],r[1],1])
    base=[]
    for vs in RV:
        p,q=vs[0],vs[1]; s=max(vs,key=lambda r: abs((q[0]-p[0])*(r[1]-p[1])-(q[1]-p[1])*(r[0]-p[0])))
        base.append((p,q,s))
        for r in vs:
            if r in (p,q,s): continue
            w=bary(p,q,s,r); row=np.zeros(n+2); row[var(r)]+=1
            for c,x in zip(w,(p,q,s)): row[var(x)]-=c
            Aeq.append(row); beq.append(0)
    row=np.zeros(n+2); row[0]=1; Aeq.append(row); beq.append(0)     # gauge
    if extra is not None:
        for row in extra(cls,cid,pts,n): Aeq.append(row); beq.append(0)
    Aub=[];bub=[];kinds=[]
    for a,b in itertools.combinations(range(len(regions)),2):
        sh=[p for p in RV[a] if p in RV[b]]
        if len(sh)<2: continue
        ia,ja,_=regions[a]; ib,jb,_=regions[b]
        if ia==ib and ja!=jb: kind=-1      # same lower cell -> ridge (concave)
        elif ja==jb and ia!=ib: kind=+1    # same upper cell -> valley (convex)
        else: continue
        p,q,s=base[a]; r=[x for x in RV[b] if x not in RV[a]][0]
        w=bary(p,q,s,r); row=np.zeros(n+2); row[var(r)]+=1
        for c,x in zip(w,(p,q,s)): row[var(x)]-=c
        # ridge: f(r)-ext <= -t ; valley: f(r)-ext >= t  ->  -(f(r)-ext) + t <= 0
        row2=row.copy() if kind==-1 else -row; row2[n+1]=1; Aub.append(row2); bub.append(0); kinds.append(kind)
    Aeq=np.array(Aeq); Aub=np.array(Aub)
    c=np.zeros(n+2); c[n+1]=-1
    res=linprog(c,A_ub=Aub,b_ub=bub,A_eq=Aeq,b_eq=beq,bounds=[(-1,1)]*n+[(-5,5),(0,1)],method='highs')
    ns=null_space(Aeq[:, :n+1])
    out=dict(label=label,regions=len(regions),vertex_classes=n,ridges=kinds.count(-1),valleys=kinds.count(1),
             equality_solution_dim=int(ns.shape[1]),margin=float(-res.fun) if res.success else None,
             f={str(k):round(float(res.x[cid[k]]),6) for k in classes} if res.success else None)
    return out, (regions,RV,classes,cid,res,Aeq,Aub,pts)
def hex_tiles(R=6):
    L=np.array([[math.sqrt(3),math.sqrt(3)/2],[0,1.5]]); T=[]
    H=[(math.cos(math.radians(30+60*k)),math.sin(math.radians(30+60*k))) for k in range(6)]
    for a,b in itertools.product(range(-6,7),repeat=2):
        cen=L@[a,b]
        if np.linalg.norm(cen)<R: T.append([(cen[0]+x,cen[1]+y) for x,y in H])
    return T,L
if __name__=='__main__':
    T,L=hex_tiles()
    out,_=solve(T,L,np.array([0.0,1.0]),label='hexagons, shift to a vertex (RD control)')
    print(json.dumps(out,indent=1))

def column_cell(P, f, v, H):
    # cell over polygon P (2D, vertices incl. overlay points): top z=f(x), bottom z=f(x+v)-H; hull of all points
    from scipy.spatial import ConvexHull
    pts=[]
    for x in P: pts.append((x[0],x[1],f(x))); pts.append((x[0],x[1],f((x[0]+v[0],x[1]+v[1]))-H))
    return np.array(pts)
