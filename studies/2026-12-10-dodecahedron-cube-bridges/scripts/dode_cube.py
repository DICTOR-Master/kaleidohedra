import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
p=(1+5**.5)/2; q=1/p
V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
  for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V); hD=ConvexHull(V)
FD=np.array(list({tuple(np.round(e,9)):e for e in hD.equations}.values()))   # n.x + c <= 0 inside
R=p  # circumscribed cube [-phi,phi]^3 : touches D along the 6 roof ridges
print("cube edge 2φ = %.6f, dodecahedron volume %.6f, cube volume %.6f, gap %.6f"%(2*R,hD.volume,(2*R)**3,(2*R)**3-hD.volume))
rng=np.random.default_rng(1)
# the cone (pyramid) over the face z = +phi, split by the plane x = 0 through the ridge
def in_pyr(P): return (P[:,2]<=R)&(np.abs(P[:,0])<=P[:,2])&(np.abs(P[:,1])<=P[:,2])
def in_D(P): return np.all(P@FD[:,:3].T+FD[:,3]<=1e-12,axis=1)
N=4_000_000; P=rng.uniform(-R,R,(N,3)); vol=(2*R)**3
half=in_pyr(P)&(P[:,0]>0)&~in_D(P)
print("gap under one cube face, one side of the ridge: MC volume %.4f (expected φ = %.4f if the gap splits evenly into 12)"%(half.mean()*vol,p))
# which faces of D bound this piece? D faces whose plane is active on sampled boundary: test if piece = pyramid half ∩ {outside ONE plane}
pts=P[half]
act=[]
for e in FD:
  if np.any(np.abs(pts@e[:3]+e[3])<2e-3): act.append(e)
print("D faces touching the piece:",len(act))
# build the piece as a convex region if only one D face bounds it
if len(act)==1:
  e=act[0]
  hs=np.array([[0,0,1,-R],[ 1,0,-1,0],[-1,0,-1,0],[0,1,-1,0],[0,-1,-1,0],[-1,0,0,0],[-e[0],-e[1],-e[2],e[3]]],float)
  hi=HalfspaceIntersection(hs,np.array([R*0.5,0,R*0.95]))
  Q=hi.intersections; hq=ConvexHull(Q); print("piece is convex: corners",len(hq.vertices),"volume %.6f"%hq.volume)
print("--- cut by the dodecahedron's own cones (one per pentagon) ---")
faces={}
for eq,s in zip(hD.equations,hD.simplices): faces.setdefault(tuple(np.round(eq,9)),set()).update(s)
pieces=[]
for key,vs in faces.items():
  n=np.array(key[:3]); c=-key[3]; vs=list(vs); C=V[vs].mean(0); u=V[vs[0]]-C; u/=np.linalg.norm(u); w=np.cross(n,u)
  vs.sort(key=lambda i: np.arctan2((V[i]-C)@w,(V[i]-C)@u))
  hs=[]
  for a,b in zip(vs,vs[1:]+vs[:1]):          # cone side planes through the centre and each pentagon edge
    m=np.cross(V[a],V[b]); 
    if m@C>0: m=-m
    hs.append([*m,0.0])
  for k in range(3):                         # the cube
    e=np.zeros(3); e[k]=1; hs.append([*e,-R]); hs.append([*(-e),-R])
  hs.append([*(-n),c])                       # outside the pentagon's plane: -n.x + c <= 0
  hi=HalfspaceIntersection(np.array(hs),C*1.08)
  Q=hi.intersections; Qh=ConvexHull(Q); F={}
  for eq,s in zip(Qh.equations,Qh.simplices): F.setdefault(tuple(np.round(eq,7)),set()).update(s)
  kinds=sorted(len(v) for v in F.values())
  pieces.append((Qh.volume,len(Qh.vertices),kinds,Q[Qh.vertices]))
vols=sorted(set(round(x[0],9) for x in pieces)); print("pieces:",len(pieces)," volumes:",vols,"  sum %.6f"%sum(x[0] for x in pieces))
v,nc,kinds,Q=pieces[0]; print("one piece: corners",nc," faces (corners per face):",kinds)
# congruence: sorted pairwise distances
sig=lambda P: tuple(sorted(np.round([np.linalg.norm(a-b) for a,b in itertools.combinations(P,2)],6)))
print("congruent kinds:",len(set(sig(x[3]) for x in pieces)))
# chirality: compare with mirror image
P0=pieces[0][3]; M0=P0*np.array([-1,1,1])
print("piece achiral (mirror congruent to itself):", sig(P0)==sig(M0))
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
Lt=np.array([0.4,0.5,0.75]); Lt/=np.linalg.norm(Lt)
def polys(P):
  h=ConvexHull(P); F={}
  for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,7)),set()).update(s)
  out=[]
  for key,vs in F.items():
    n=np.array(key[:3]); vs=list(vs); C=P[vs].mean(0); u=P[vs[0]]-C; u/=np.linalg.norm(u); w=np.cross(n,u)
    vs.sort(key=lambda i: np.arctan2((P[i]-C)@w,(P[i]-C)@u)); out.append((n,P[vs]))
  return out
def sh(c,n,a=1): k=0.45+0.55*max(0,n@Lt); c=np.array(matplotlib.colors.to_rgb(c)); return tuple(list(np.clip(c*k,0,1))+[a])
fig=plt.figure(figsize=(16,6.6),facecolor="white")
ttl=["the dodecahedron in its cube (edge 2φ)","pulled apart: 12 bridge pieces, one per pentagon","one bridge piece: 7 faces, 8 corners, volume φ"]
for j in range(3):
  ax=fig.add_axes([j/3,0.14,1/3,0.8],projection="3d"); ax.set_box_aspect((1,1,1)); ax.axis("off"); ax.view_init(elev=20,azim=32)
  lim=2.6 if j<2 else 1.9
  for f in (ax.set_xlim,ax.set_ylim,ax.set_zlim): f(-lim,lim)
  if j<2:
    PD=polys(V); ax.add_collection3d(Poly3DCollection([P for n,P in PD],facecolors=[sh("#8a5cc8",n) for n,P in PD],edgecolors="#2a1a3a",linewidths=0.5))
  if j==0:
    cube=np.array(list(itertools.product((-R,R),repeat=3))); PC=polys(cube)
    ax.add_collection3d(Poly3DCollection([P for n,P in PC],facecolors=[sh("#5aa05a",n,0.12) for n,P in PC],edgecolors="#2a6a2a",linewidths=1.0))
  if j==1:
    for v,nc,k,Q in pieces:
      c=Q.mean(0); Qs=Q+0.55*c/np.linalg.norm(c); PP=polys(Qs)
      ax.add_collection3d(Poly3DCollection([P for n,P in PP],facecolors=[sh("#c9a050",n) for n,P in PP],edgecolors="#4a3a1a",linewidths=0.5))
  if j==2:
    Q=pieces[0][3]; Q=Q-Q.mean(0); PP=polys(Q)
    ax.add_collection3d(Poly3DCollection([P for n,P in PP],facecolors=[sh("#c9a050" if len(P)!=5 else "#8a5cc8",n) for n,P in PP],edgecolors="#4a3a1a",linewidths=0.8))
  fig.text(j/3+1/6,0.08,ttl[j],ha="center",fontsize=12.5,fontweight="bold",color="#222")
fig.text(0.5,0.03,"dodecahedron + 12 congruent bridge heptahedra = cube; cubes stack in the cubic lattice, so dodecahedra fill space with one kind of bridge (float)",ha="center",fontsize=10.5,color="#555")
fig.text(0.99,0.005,"DICTO · dictospheres.com",ha="right",fontsize=9,color="#777")
fig.savefig("dode_cube.png",dpi=140); print("render ok")
print("--- the four bridge pieces at one shared cube face (two from each next-door cube) ---")
top=[Q for v,nc,k,Q in pieces if np.all(Q[:,2]>-1e-9) and np.isclose(Q[:,2].max(),R)]
top=[Q for Q in top if np.sum(np.isclose(Q[:,2],R))>=3]
print("pieces of this cube resting on the face z = φ:",len(top))
nb=[Q*np.array([1,1,-1])+np.array([0,0,2*R]) for Q in top]  # the next-door cube's pieces: its dodecahedron is the mirror (pyritohedral: z -> -z is a symmetry) shifted by 2φ
# check the neighbour's dodecahedron really is the translate: z -> -z maps the dodecahedron to itself
print("z -> -z keeps the dodecahedron:", all(np.min(np.linalg.norm(V-v*np.array([1,1,-1]),axis=1))<1e-9 for v in V))
U4=np.vstack(top+nb); hu=ConvexHull(U4)
vol4=sum(ConvexHull(Q).volume for Q in top+nb)
print("four pieces: total volume %.6f (4φ = %.6f); convex hull volume %.6f -> %s"%(vol4,4*p,hu.volume,"ONE CONVEX UNIT" if abs(hu.volume-vol4)<1e-6 else "not convex as a whole"))
for side in (1,-1):
  pair=[Q for Q in top if np.mean(Q[:,0])*side>0]+[Q for Q in nb if np.mean(Q[:,0])*side>0]
  P2=np.vstack(pair); h2=ConvexHull(P2); v2=sum(ConvexHull(Q).volume for Q in pair)
  F={}
  for eq,s in zip(h2.equations,h2.simplices): F.setdefault(tuple(np.round(eq,7)),set()).update(s)
  print(" side x%s0: two pieces across the face, volume %.6f, hull %.6f -> %s; faces %s"%(">" if side>0 else "<",v2,h2.volume,"convex" if abs(h2.volume-v2)<1e-6 else "not convex",sorted(len(v) for v in F.values())))
print("--- which cube faces each bridge piece rests on (3+ corners in the face) ---")
for idx,(v,nc,k,Q) in enumerate(pieces):
  on=[]
  for ax_ in range(3):
    for sg in (1,-1):
      if np.sum(np.isclose(Q[:,ax_]*sg,R))>=3: on.append(("+" if sg>0 else "-")+"xyz"[ax_])
  touch=[("+" if sg>0 else "-")+"xyz"[a] for a in range(3) for sg in (1,-1) if np.sum(np.isclose(Q[:,a]*sg,R))>=1]
  print(idx,"rests on",on,"touches",touch,"centre",np.round(Q.mean(0),3))
print("--- the four pieces around one lattice edge (the cube edge x = z = φ), one from each of the four cubes ---")
Q10=pieces[10][3]
group4=[Q10]
for mx,mz in ((1,0),(0,1),(1,1)):
  S=np.array([-1 if mx else 1,1,-1 if mz else 1],float); T=np.array([2*R*mx,0,2*R*mz])
  group4.append(Q10*S+T)
print("x -> -x keeps the dodecahedron:", all(np.min(np.linalg.norm(V-v*np.array([-1,1,1]),axis=1))<1e-9 for v in V))
U4=np.vstack(group4); h4=ConvexHull(U4); v4=sum(ConvexHull(Q).volume for Q in group4)
F={}
for eq,s in zip(h4.equations,h4.simplices): F.setdefault(tuple(np.round(eq,7)),set()).update(s)
print("union volume %.6f (4φ %.6f); hull %.6f -> %s; faces %s; corners %d"%(v4,4*p,h4.volume,"ONE CONVEX SOLID" if abs(h4.volume-v4)<1e-6 else "not convex",sorted(len(v) for v in F.values()),len(h4.vertices)))
# the edge unit's faces: are its pentagons the four dodecahedra's faces?
