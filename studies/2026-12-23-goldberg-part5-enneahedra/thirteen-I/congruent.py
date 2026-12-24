# Step 4b: congruence. 3D symmetries of the two-layer stack built from tiling symmetries g(x) = Rx + t of T:
#  (g, z -> z)      needs g(T+v) = T+v, i.e. Rv - v in the lattice; impose f(g p) = f(p);
#  (g, z -> K - z)  needs g(T+v) = T-v, i.e. Rv + v in the lattice; impose f(g p + v) + f(p) = K (K free).
# Cells are congruent (isohedral) if these reach all four orientations of P. Then build the cell and count faces.
import numpy as np, math, itertools, sys, json
from scipy.optimize import linprog
from scipy.linalg import null_space
from scipy.spatial import ConvexHull
from shapely.geometry import Polygon, Point
import shift13
from overlay import solve
al=float(sys.argv[1]) if (len(sys.argv)>1 and __name__=='__main__') else 134.0
P,tiles=shift13.tiling(al,R=9.0)
tr=[T[0]-P[0] for T in tiles if np.allclose(T-P,(T-P)[0],atol=1e-6) and np.linalg.norm((T-P)[0])>1e-6]
tr=sorted(tr,key=np.linalg.norm); a=tr[0]; b=[t for t in tr if abs(a[0]*t[1]-a[1]*t[0])>1e-6][0]
L=np.column_stack([a,b]); Linv=np.linalg.inv(L)
def inlat(w): c=Linv@w; return np.allclose(c,np.round(c),atol=1e-6)
keys={shift13.key(T) for T in tiles}
def isometries():
    out=[]
    for Q in tiles:
        if np.linalg.norm(Q.mean(0))>3: continue
        for sh in range(5):
            for rev in (False,True):
                idx=[(sh-i)%5 if rev else (sh+i)%5 for i in range(5)]
                X=P-P.mean(0); Y=Q[idx]-Q[idx].mean(0)
                M,_,_,_=np.linalg.lstsq(X,Y,rcond=None); R=M.T
                if not np.allclose(R@R.T,np.eye(2),atol=1e-6) or not np.allclose(X@R.T,Y,atol=1e-6): continue
                t=Q[idx].mean(0)-R@P.mean(0)
                ok=sum(shift13.key(T@R.T+t) in keys for T in tiles if np.linalg.norm(T.mean(0))<4)
                tot=sum(1 for T in tiles if np.linalg.norm(T.mean(0))<4)
                if ok==tot: out.append((R,t))
    return out
G=isometries()
def orient(R): return (round(math.degrees(math.atan2(R[1,0],R[0,0])))%360, int(round(np.linalg.det(R))))
print('alpha',al,'lattice half-diagonal',round(abs(a[0]),4),'symmetries found',len(G),sorted({orient(R) for R,t in G}))
def run(vy,show=False):
    v=np.array([0.0,vy])
    keep=[(R,t,s) for R,t in G for s in (+1,-1) if inlat(R@v - s*v)]
    orients={orient(R) for R,t,s in keep}
    out,(regions,RV,classes,cid,res,*_)=solve(tiles,L,v,R=4.0,label='')
    n=len(classes)
    def cls(p):
        c=Linv@np.asarray(p); c=c-np.floor(c+1e-9); return tuple(np.round(np.round(c,6)%1.0,6))
    pts=[p for vs in RV for p in vs]
    # rebuild LP with symmetry equalities; variables f[0..n-1], K, t
    from overlay import solve as _s
    import overlay
    rows=[];rhs=[]
    for R,t,s in keep:
        for p in pts[:400]:
            q=R@np.asarray(p)+t
            if s==1: ci,cj=cls(q),cls(p)
            else: ci,cj=cls(q+v),cls(p)
            if ci not in cid or cj not in cid: continue
            row=np.zeros(n+2)
            if s==1: row[cid[ci]]+=1; row[cid[cj]]-=1
            else: row[cid[ci]]+=1; row[cid[cj]]+=1; row[n]=-1
            rows.append(row); rhs.append(0)
    return keep,orients,rows,n,cid,out
if __name__=='__main__':
  for vy in [float(x) for x in sys.argv[2:]] or [abs(a[0]),-abs(a[0]),0.5*abs(a[0])]:
    keep,orients,rows,n,cid,out=run(vy)
    print('shift',round(vy,4),'stack symmetries',len(keep),'orientations reached',sorted(orients))
