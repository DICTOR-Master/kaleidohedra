exec(open("axles_trim.py").read().split("# render")[0])
import numpy as np, itertools, matplotlib
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
import matplotlib.pyplot as plt
O=np.zeros(3)
# edges of the excavated dodecahedron: outer (two corners) and sunken (corner to pit apex)
E=set(); key=lambda x: tuple(np.round(x,9))
pts={}
for W,m in walls:
  for i in range(3):
    a,b=W[i],W[(i+1)%3]; ka,kb=key(a),key(b); pts[ka]=a; pts[kb]=b; E.add(tuple(sorted((ka,kb))))
outer=[e for e in E if all(any(np.allclose(np.array(k),v) for v in V) for k in e)]
sunken=[e for e in E if e not in outer]
print("edges:",len(E),"outer",len(outer),"sunken",len(sunken))
fins=[np.array([O,pts[a],pts[b]]) for a,b in E]
print("fins (centre to each edge):",len(fins))
# rooms: cone from the centre over each wall = tetrahedron (centre, wall)
rooms=[np.vstack([O,W]) for W,m in walls]
def vol(T): return abs(np.linalg.det(np.array([T[1]-T[0],T[2]-T[0],T[3]-T[0]])))/6
vols=sorted(set(round(vol(T),9) for T in rooms)); print("rooms:",len(rooms),"volumes:",vols)
dode=ConvexHull(V).volume; pit=12*sum(1 for _ in [0])  # placeholder
tot=sum(vol(T) for T in rooms); print("total room volume %.9f ; dodecahedron %.9f ; removed by pits %.9f"%(tot,dode,dode-tot))
# kinds of room: congruence by sorted pairwise distances; chirality by orientation of (centre, apex, a, b)
def sig(T): return tuple(sorted(np.round([np.linalg.norm(T[i]-T[j]) for i,j in itertools.combinations(range(4),2)],7)))
print("room shapes:",len(set(sig(T) for T in rooms)))
T=rooms[0]; L=sorted(set(np.round([np.linalg.norm(T[i]-T[j]) for i,j in itertools.combinations(range(4),2)],6))); print("room edge lengths:",L)
# is the room mirror-symmetric? (wall isosceles with apex equidistant from a,b)
W=walls[0][0]; print("wall sides:",np.round([np.linalg.norm(W[0]-W[1]),np.linalg.norm(W[1]-W[2]),np.linalg.norm(W[2]-W[0])],6))
# fins meet only along the rod/centre lines? fins pairwise share at most an edge (all contain the centre)
# render: left fins inside the walls; right rooms pulled apart
fig=plt.figure(figsize=(15,7.5),facecolor="white")
Lt=np.array([0.4,0.5,0.75]); Lt/=np.linalg.norm(Lt)
def sh(c,nn,a):
  k=0.5+0.5*abs(nn@Lt); c=np.array(matplotlib.colors.to_rgb(c)); return tuple(list(np.clip(c*k,0,1))+[a])
nrm=lambda P: np.cross(P[1]-P[0],P[2]-P[0])/np.linalg.norm(np.cross(P[1]-P[0],P[2]-P[0]))
ax=fig.add_axes([0,0.12,0.5,0.82],projection="3d"); ax.set_box_aspect((1,1,1)); ax.axis("off"); ax.view_init(elev=20,azim=35); lim=1.5
for a_ in (ax.set_xlim,ax.set_ylim,ax.set_zlim): a_(-lim,lim)
ax.add_collection3d(Poly3DCollection([F for F in fins if tuple(sorted((key(F[1]),key(F[2])))) in set(outer)],facecolors=[sh("#3f78c8",nrm(F),0.55) for F in fins if tuple(sorted((key(F[1]),key(F[2])))) in set(outer)],edgecolors="#5a6a80",linewidths=0.3))
ax.add_collection3d(Poly3DCollection([F for F in fins if tuple(sorted((key(F[1]),key(F[2])))) in set(sunken)],facecolors=[sh("#e0b84a",nrm(F),0.35) for F in fins if tuple(sorted((key(F[1]),key(F[2])))) in set(sunken)],edgecolors="#8a6a20",linewidths=0.3))
ax.add_collection3d(Poly3DCollection([W for W,m in walls],facecolors=[sh("#d98c5f",nrm(W),0.10) for W,m in walls],edgecolors="#4a3a2a",linewidths=0.6))
ax2=fig.add_axes([0.5,0.12,0.5,0.82],projection="3d"); ax2.set_box_aspect((1,1,1)); ax2.axis("off"); ax2.view_init(elev=20,azim=35); lim=2.2
for a_ in (ax2.set_xlim,ax2.set_ylim,ax2.set_zlim): a_(-lim,lim)
faces=[]; cols=[]
for T in rooms:
  c=T[1:].mean(0); sh_=0.45*c
  Q=T+sh_
  for tri in itertools.combinations(range(4),3):
    P=Q[list(tri)]; faces.append(P); cols.append(sh("#d98c5f" if 0 not in tri else "#c9b48a",nrm(P),1.0))
ax2.add_collection3d(Poly3DCollection(faces,facecolors=cols,edgecolors="#3a2a1a",linewidths=0.3))
fig.text(0.25,0.07,"The fins: centre to the 30 outer edges (blue) and the 60 sunken lines (gold)",ha="center",fontsize=12.5,fontweight="bold",color="#222")
fig.text(0.75,0.07,"The 60 rooms, pulled apart: one under each pit wall",ha="center",fontsize=12.5,fontweight="bold",color="#222")
fig.text(0.5,0.025,"Vacuus of the excavated dodecahedron, Vacuus-Solid (dodecahedron, 5 − 2√5): fins from the centre to every edge; terracotta: pit walls",ha="center",fontsize=10.5,color="#555")
fig.text(0.99,0.005,"DICTO · dictospheres.com",ha="right",fontsize=9,color="#777")
fig.savefig("fins.png",dpi=140); print("render ok")
