import numpy as np, itertools, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
from scipy.spatial import ConvexHull
p=(1+5**.5)/2; q=1/p
V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
  for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V,float)
axes=[]
for v in V:
  d=v/np.linalg.norm(v)
  if not any(abs(d@x)>1-1e-9 for x in axes): axes.append(d)
# the 20 truncated-triangle planes n.x = sqrt3/3 (n = corner directions)
TT=[]
for v in V: TT.append(v/np.linalg.norm(v))
# faces of the dodecahedron
h=ConvexHull(V); F={}
for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,9)),set()).update(s)
faces=[]
for key,vs in F.items():
  n=np.array(key[:3]); vs=list(vs); c=V[vs].mean(0); u=V[vs[0]]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
  vs.sort(key=lambda i: np.arctan2((V[i]-c)@w,(V[i]-c)@u)); faces.append((n,-key[3],vs,c))
assert len(faces)==12
walls=[]; depths=set()
for n,d,vs,c in faces:
  # apex on the face axis: c - t n ; wall plane through edge (a,b) must be one of the TT planes
  for a,b in zip(vs,vs[1:]+vs[:1]):
    cands=[m for m in TT if abs(V[a]@m-3**.5/3)<1e-9 and abs(V[b]@m-3**.5/3)<1e-9]
    assert len(cands)==2
    best=None
    for m in cands:
      # solve m.(c - t n) = sqrt3/3
      denom=m@n
      if abs(denom)<1e-12: continue
      t=(m@c-3**.5/3)/denom
      if 0<t<d: best=(t,m) if best is None or t<best[0] else best
    t,m=best; depths.add(round(t,9)); walls.append((np.array([V[a],V[b],c-t*n]),m))
print("pit depth below each face (should be one value):",depths, " exact 5-2sqrt5 in Vacuus units? ratio depth/inradius:",round(list(depths)[0]/faces[0][1],9))
print("walls:",len(walls))
# walls per plane
per={}
for W,m in walls:
  k=tuple(np.round(m,9)); per[k]=per.get(k,0)+1
print("planes used:",len(per)," walls per plane:",sorted(set(per.values())))
# clean meeting: any two walls share an edge, a point, or nothing; no interior crossing
def tri_cross(A,B):
  # does triangle B cross triangle A's interior? sample B's edges against A's plane
  n=np.cross(A[1]-A[0],A[2]-A[0]); n/=np.linalg.norm(n); d=n@A[0]
  s=[x@n-d for x in B]
  if max(s)<1e-9 or min(s)>-1e-9: return False
  pts=[]
  for i in range(3):
    a,b=B[i],B[(i+1)%3]; fa,fb=a@n-d,b@n-d
    if fa*fb<-1e-18: pts.append(a+fa/(fa-fb)*(b-a))
  def inside(pt):
    return all(np.cross(A[(i+1)%3]-A[i],pt-A[i])@n>1e-9 for i in range(3))
  for pt in pts:
    if inside(pt): return True
  if len(pts)==2:
    mid=(pts[0]+pts[1])/2
    if inside(mid): return True
  return False
bad=sum(1 for (A,_),(B,_) in itertools.combinations(walls,2) if tri_cross(A,B) or tri_cross(B,A))
print("wall pairs crossing through each other:",bad)
# rods: where does each three-fold rod meet the wall planes? point n*sqrt3/3 (centre of the plane): on a wall or in a gap?
def on_tri(pt,T):
  n=np.cross(T[1]-T[0],T[2]-T[0]); n/=np.linalg.norm(n)
  if abs((pt-T[0])@n)>1e-9: return False
  return all(np.cross(T[(i+1)%3]-T[i],pt-T[i])@n>-1e-9 for i in range(3))
hits=0
for m in TT:
  pt=m*3**.5/3
  if any(on_tri(pt,W) for W,mm in walls if np.allclose(mm,m)): hits+=1
print("rod piercing points that land on a wall:",hits,"of",len(TT))
# rods vs walls anywhere: does a rod (segment from -R to R along axis) cross any wall interior?
R=np.linalg.norm(V[0]); cross=0
for ax in axes:
  for W,m in walls:
    n=np.cross(W[1]-W[0],W[2]-W[0]); n/=np.linalg.norm(n); den=ax@n
    if abs(den)<1e-12: continue
    t=(W[0]@n)/den
    if abs(t)<=R and on_tri(t*ax,W): cross+=1
print("rod-wall contacts (rod passes through a wall):",cross)
# render
fig=plt.figure(figsize=(15,7.5),facecolor="white")
L=np.array([0.4,0.5,0.75]); L/=np.linalg.norm(L)
def shade(c,nn,a):
  k=0.5+0.5*abs(nn@L); c=np.array(matplotlib.colors.to_rgb(c)); return tuple(list(np.clip(c*k,0,1))+[a])
for j,(title,show_rods,alpha) in enumerate([("The Partial Vacuus walls on their three-fold rods",True,0.85),("The 60 pit walls alone (20 planes, 3 walls each)",False,1.0)]):
  ax=fig.add_axes([j*0.5,0.12,0.5,0.82],projection="3d"); ax.set_box_aspect((1,1,1)); ax.axis("off"); ax.view_init(elev=20,azim=35)
  lim=1.6; ax.set_xlim(-lim,lim);ax.set_ylim(-lim,lim);ax.set_zlim(-lim,lim)
  ax.add_collection3d(Poly3DCollection([W for W,m in walls],facecolors=[shade("#d98c5f",np.cross(W[1]-W[0],W[2]-W[0])/np.linalg.norm(np.cross(W[1]-W[0],W[2]-W[0])),alpha) for W,m in walls],edgecolors="#4a3a2a",linewidths=0.5))
  if show_rods: ax.add_collection3d(Line3DCollection([[-1.9*a,1.9*a] for a in axes],colors="#2a2a2a",linewidths=2.0))
  fig.text(j*0.5+0.25,0.07,title,ha="center",fontsize=13,fontweight="bold",color="#222")
fig.text(0.5,0.025,"pit walls of the excavated dodecahedron, Vacuus-Solid (dodecahedron, 5 − 2√5) · each wall lies in a truncated-triangle plane · black: the 10 three-fold rods",ha="center",fontsize=10.5,color="#555")
fig.text(0.99,0.005,"DICTO · dictospheres.com",ha="right",fontsize=9,color="#777")
fig.savefig("axles_trim.png",dpi=140); print("render ok")
kinds={"at a dodecahedron corner (rod end)":0,"at a wall corner (pit apex)":0,"along a wall edge":0,"through a wall interior":0}
for ax in axes:
  for W,m in walls:
    n=np.cross(W[1]-W[0],W[2]-W[0]); n/=np.linalg.norm(n); den=ax@n
    if abs(den)<1e-12: continue
    t=(W[0]@n)/den; pt=t*ax
    if abs(t)>R+1e-9 or not on_tri(pt,W): continue
    if any(np.linalg.norm(pt-x)<1e-9 for x in V): kinds["at a dodecahedron corner (rod end)"]+=1
    elif any(np.linalg.norm(pt-x)<1e-9 for x in W): kinds["at a wall corner (pit apex)"]+=1
    elif any(np.linalg.norm(np.cross(W[(i+1)%3]-W[i],pt-W[i]))<1e-9 for i in range(3)): kinds["along a wall edge"]+=1
    else: kinds["through a wall interior"]+=1
for k,v in kinds.items(): print(f"  {k}: {v}")
