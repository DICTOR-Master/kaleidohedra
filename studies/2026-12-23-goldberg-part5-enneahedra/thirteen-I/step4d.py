# Step 4d: congruence without a whole-stack symmetry. For each tile Q = g(P) (g a tiling symmetry, other orientation),
# the cell over Q must be congruent to the cell over P: (a) g carries top to top and bottom to bottom, or (b) with a
# z-flip, top to bottom. Necessary condition: the break points match: g(top_P) = top_Q and g(bot_P) = bot_Q (a), or
# g(top_P) = bot_Q and g(bot_P) = top_Q (b). Layer above = T+v; layer below = T-v (translation stack) or T+v (ABAB).
import numpy as np, math, sys
from shapely.geometry import Polygon, Point
import congruent as C
tiles=C.tiles; G=C.G
def vset(Q, layer):
    Qp=Polygon(Q); S=[]
    for T in layer:
        X=Qp.intersection(Polygon(T))
        if X.area>1e-7:
            for p in X.exterior.coords[:-1]: S.append(tuple(np.round(p,5)))
    return set(S)
near=[T for T in tiles if np.linalg.norm(T.mean(0))<5.5]
P=C.P
# one representative symmetry per orientation class of image tile
# the four tiles of one lattice cell (centroids distinct mod the lattice), each with every symmetry g carrying P to it
def cmod(c):
    w=C.Linv@c; return tuple(np.round((w-np.floor(w+1e-9))%1.0,4))
reps={}
for R,t in G:
    Q=P@R.T+t; k=cmod(Q.mean(0))
    if np.linalg.norm(Q.mean(0))<3.5: reps.setdefault(k,[]).append((R,t))
print('tiles per lattice cell',len(reps),[len(x) for x in reps.values()])
def same(A,B): 
    return len(A)==len(B) and all(min(np.hypot(a[0]-b[0],a[1]-b[1]) for b in B)<1e-4 for a in A)
if __name__=='__main__':
 res=[]
 h=abs(C.a[0])
 VS=[]
 for k in (0,1):
     for u in np.round(np.arange(-1.85,1.86,0.01),3):
         VS.append((u,u+k*h)); VS.append((u,-u+k*h))
 for y in VS:
     v=np.array(y)
     up=[T+v for T in near]
     for mode,below in (('translation',[T-v for T in near]),('ABAB',up)):
         tP=vset(P,up); bP=vset(P,below)
         Pp=Polygon(P); ntop=sum(1 for T in up if Pp.intersection(Polygon(T)).area>1e-7)
         ok=True; how=[]
         for k,gs in reps.items():
             found=None
             for R,t in gs:
                 Q=P@R.T+t; tQ=vset(Q,up); bQ=vset(Q,below)
                 gt={tuple(np.round(R@np.array(p)+t,5)) for p in tP}; gb={tuple(np.round(R@np.array(p)+t,5)) for p in bP}
                 if same(gt,tQ) and same(gb,bQ): found=(C.orient(R),'a'); break
                 if same(gt,bQ) and same(gb,tQ): found=(C.orient(R),'b'); break
             if found is None: ok=False; break
             how.append(found)
         if ok: res.append((tuple(np.round(v,3)),mode,len(tP),len(bP),how,ntop))
 from collections import Counter
 print(Counter((r[1],r[5]) for r in res))
 for r in res:
     if r[5]>=5: print(r)
 print('done',len(res))
