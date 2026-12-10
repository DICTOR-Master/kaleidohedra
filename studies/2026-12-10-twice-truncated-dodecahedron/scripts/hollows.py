# DICTO 10 Dec: "I wonder if the partial dodecahedra can connect or build in some way". A = cube (edge phi) + roofs on its four
# y, z faces; B = cube minus the roofs pushed in by its four A-neighbours (checkerboard of columns along x). Is B valid: do the
# four hollows stay apart inside the cube? Also the six-hollow cube (all six neighbours roofed). Float pilot. With Claude (Anthropic).
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
p=(1+5**.5)/2
V=[np.array(v,float) for v in itertools.product((-1,1),repeat=3)]
for a in (-1,1):
    for b in (-1,1): V+=[np.array(v,float) for v in ((0,a/p,b*p),(a/p,b*p,0),(b*p,0,a/p))]
V=np.array(V); eqD=np.unique(np.round(ConvexHull(V).equations,12),axis=0)     # cube (+-1)^3, edge 2 here
def roof(i,s):   # D beyond the cube face x_i = s
    e=np.zeros(4); e[i]=-s; e[3]=1.0                                                # -s x_i + 1 <= 0  i.e. s x_i >= 1
    return np.vstack([eqD,e])
def poly(H):
    A=np.hstack([H[:,:3],np.linalg.norm(H[:,:3],axis=1)[:,None]]); r=linprog([0,0,0,-1],A_ub=A,b_ub=-H[:,3],bounds=[(None,None)]*3+[(0,None)])
    if (not r.success) or r.x[3]<1e-9: return None
    P=HalfspaceIntersection(H,r.x[:3]).intersections; return ConvexHull(P)
R={(i,s):roof(i,s) for i in range(3) for s in (1,-1)}
vr=poly(R[(0,1)]).volume; print("roof volume", round(vr,6), "cube volume 8; dodecahedron", round(ConvexHull(V).volume,6), "= 8 + 6 roofs:", abs(8+6*vr-ConvexHull(V).volume)<1e-9)
# hollow in B's face k = the A-neighbour's roof on its facing side, translated into B
def hollow(i,s):   # neighbour across B's face x_i = s sits at centre 2 s e_i; its roof on face x_i = -s (towards B) moved by 2 s e_i
    H=R[(i,-s)].copy(); t=np.zeros(3); t[i]=2*s; H[:,3]-=H[:,:3]@t; return H
def overlap(H1,H2):
    q=poly(np.vstack([H1,H2])); return 0 if q is None else q.volume
for label,faces in (("B (four hollows, faces ±y, ±z)",[(1,1),(1,-1),(2,1),(2,-1)]),("six-hollow cube",[(i,s) for i in range(3) for s in (1,-1)])):
    H=[hollow(*f) for f in faces]
    inside=all(np.all(poly(h).points[poly(h).vertices] <= 1+1e-9) and np.all(poly(h).points[poly(h).vertices] >= -1-1e-9) for h in H)
    ov=max(overlap(H[a],H[b]) for a,b in itertools.combinations(range(len(H)),2))
    print(f"{label}: hollows inside the cube {inside}; largest overlap of two hollows {ov:.2e}; volume left {8-len(H)*vr:.6f} (>0: {8-len(H)*vr>0})")
