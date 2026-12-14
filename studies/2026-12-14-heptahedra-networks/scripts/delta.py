# Seam scan for the 8 convex deltahedra (centre = vertex centroid). Numerical exploration (mpmath 40 digits); exact proofs follow only for what is kept.
import numpy as np, itertools
from scipy.spatial import ConvexHull
from scipy.optimize import least_squares
s2=np.sqrt(2); phi=(1+np.sqrt(5))/2
def bip(n):
    r=1/(2*np.sin(np.pi/n)); h=np.sqrt(1-r*r)
    return [(r*np.cos(2*np.pi*k/n), r*np.sin(2*np.pi*k/n),0) for k in range(n)]+[(0,0,h),(0,0,-h)]
def tatp():
    a=1/np.sqrt(3); P=[(a*np.cos(2*np.pi*k/3),a*np.sin(2*np.pi*k/3),z) for k in range(3) for z in (.5,-.5)]
    d=1/(2*np.sqrt(3))+np.sqrt(.5)
    return P+[(d*np.cos(2*np.pi*k/3+np.pi/3),d*np.sin(2*np.pi*k/3+np.pi/3),0) for k in range(3)]
def gsb():
    R=1/s2; h=np.sqrt(s2/2)
    P=[(R*np.cos(k*np.pi/2),R*np.sin(k*np.pi/2),h/2) for k in range(4)]+[(R*np.cos(k*np.pi/2+np.pi/4),R*np.sin(k*np.pi/2+np.pi/4),-h/2) for k in range(4)]
    return P+[(0,0,h/2+R),(0,0,-h/2-R)]
def snub():
    def pts(v):
        r,s,t=v; return np.array([(t,r,0),(-t,r,0),(0,-r,t),(0,-r,-t),(1,-s,0),(-1,-s,0),(0,s,1),(0,s,-1)],float)
    def res(v):
        P=pts(v); H=ConvexHull(P); E={tuple(sorted(e)) for f in H.simplices for e in itertools.combinations(f,2)}
        L=[np.linalg.norm(P[a]-P[b]) for a,b in E]; return np.array(L)-np.mean(L)
    for g in itertools.product([.2,.6,1.0],[.2,.6,1.0],[.3,.6,1.0]):
        sol=least_squares(res,g,xtol=1e-15,ftol=1e-15)
        P=pts(sol.x)
        if np.max(np.abs(res(sol.x)))<1e-12 and len(ConvexHull(P).simplices)==12: return list(map(tuple,P))
I=[(0,a,b*phi) for a in(1,-1) for b in(1,-1)]; I=[p for q in I for p in (q,(q[1],q[2],q[0]),(q[2],q[0],q[1]))]
S={'tetrahedron':[(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)],'triangular bipyramid':bip(3),'octahedron':bip(4),
   'pentagonal bipyramid':bip(5),'snub disphenoid':snub(),'triaugmented triangular prism':tatp(),
   'gyroelongated square bipyramid':gsb(),'icosahedron':I}
for name,P in S.items():
    P=np.array(P,float); P-=P.mean(0); H=ConvexHull(P); F=[tuple(f) for f in H.simplices]
    assert len(F)==2*len(P)-4
    walls=0; cont=0; kinds={}
    for f,g in itertools.combinations(F,2):
        e=set(f)&set(g)
        if len(e)!=2: continue
        walls+=1; x,y=sorted(e); z=(set(f)-e).pop(); z2=(set(g)-e).pop()
        c=np.linalg.solve(np.array([P[x],P[y],P[z]]).T,P[z2])
        whole=np.allclose(c,np.round(c),atol=1e-9); cont+=whole
        key=tuple(np.round(sorted(c[:2])+[c[2]],6)); kinds[key]=kinds.get(key,0)+1
    print(f"{name:32s} faces {len(F):2d} walls {walls:2d} lattice continues {cont:2d}/{walls}")
    for k,v in kinds.items(): print(f"      ×{v:2d} (i,j,k) ≈ {k}")
print("scan done")
