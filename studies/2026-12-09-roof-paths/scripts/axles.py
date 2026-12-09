import numpy as np, itertools, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
p=(1+5**.5)/2; q=1/p
V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
  for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V,float)
axes=[]
for v in V:
  d=v/np.linalg.norm(v)
  if not any(abs(d@x)>1-1e-9 for x in axes): axes.append(d)
assert len(axes)==10
def ordered(P,n):
  c=P.mean(0); u=P[0]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
  return P[np.argsort([np.arctan2((x-c)@w,(x-c)@u) for x in P])]
plates=[]  # (kind, axis index, polygon, normal, offset)
for i,n in enumerate(axes):
  for sgn in (1,-1):
    P=V[np.abs(V@(sgn*n)-3**.5/3)<1e-6]; assert len(P)==6
    plates.append(("tt",i,ordered(P,sgn*n),sgn*n,3**.5/3))
  # central regular hexagon: section of the dodecahedron by the plane n.x=0
  from scipy.spatial import ConvexHull
  h=ConvexHull(V); pts=[]
  E=set()
  for s in h.simplices:
    for a,b in itertools.combinations(s,2): E.add(tuple(sorted((a,b))))
  # use true edges only: length = 2/phi
  for a,b in E:
    if abs(np.linalg.norm(V[a]-V[b])-2/p)>1e-9: continue
    da,db=V[a]@n,V[b]@n
    if da*db<0:
      t=da/(da-db); pts.append(V[a]+t*(V[b]-V[a]))
  P=np.unique(np.round(np.array(pts),12),axis=0); assert len(P)==6,len(P)
  plates.append(("hex",i,ordered(P,n),n,0.0))
print("plates:",len(plates),"(20 truncated triangles + 10 regular hexagons), rods: 10 three-fold axes")
def inside(pt,poly,n,tol=1e-9):
  m=len(poly)
  for k in range(m):
    a,b=poly[k],poly[(k+1)%m]
    if np.cross(b-a,pt-a)@n < -tol: return False
  return True
def seg_in_plane(poly,n2,d2):
  # intersection of polygon boundary with plane n2.x=d2 -> segment endpoints
  pts=[]; m=len(poly)
  for k in range(m):
    a,b=poly[k],poly[(k+1)%m]; fa,fb=a@n2-d2,b@n2-d2
    if abs(fa)<1e-9: pts.append(a)
    if fa*fb<-1e-18: pts.append(a+fa/(fa-fb)*(b-a))
  return pts
res={}
for (k1,i1,P1,n1,d1),(k2,i2,P2,n2,d2) in itertools.combinations(plates,2):
  key=tuple(sorted((k1,k2))); same=(i1==i2)
  if abs(abs(n1@n2)-1)<1e-9: res.setdefault((key,"parallel"),0); res[(key,"parallel")]+=1; continue
  s1=seg_in_plane(P1,n2,d2); s2=seg_in_plane(P2,n1,d1)
  if len(s1)<2 or len(s2)<2: res.setdefault((key,"apart"),0); res[(key,"apart")]+=1; continue
  L=np.cross(n1,n2); L/=np.linalg.norm(L)
  t1=sorted(x@L for x in s1)[::len(s1)-1]; t2=sorted(x@L for x in s2)[::len(s2)-1]
  lo,hi=max(t1[0],t2[0]),min(t1[1],t2[1])
  if hi<lo-1e-9: kind="apart"
  elif hi-lo<1e-9: kind="touch at a point"
  else:
    # overlap segment: on the boundary of both (shared edge) or crossing an interior
    mid_t=(lo+hi)/2; base=[x for x in s1][0]; 
    edge1=abs(t1[1]-t1[0]-(hi-lo))<1e-9 and False
    kind="cross (overlap %.3f)"%(hi-lo)
    # shared-edge test: the overlap lies on an edge of both polygons
    def on_edge(poly,pt):
      m=len(poly)
      for k in range(m):
        a,b=poly[k],poly[(k+1)%m]; 
        if np.linalg.norm(np.cross(b-a,pt-a))<1e-9*np.linalg.norm(b-a) and -1e-9<=(pt-a)@(b-a)<=(b-a)@(b-a)+1e-9: return True
      return False
    p0=s1[0]+(mid_t-(s1[0]@L))*L
    if on_edge(P1,p0) and on_edge(P2,p0): kind="share an edge"
    else: kind="cross through each other"
  res.setdefault((key,kind),0); res[(key,kind)]+=1
for k,v in sorted(res.items()): print(f"  {k[0][0]:>3} vs {k[0][1]:<3}: {k[1]:<28} {v}")
# render
fig=plt.figure(figsize=(15,7.5),facecolor="white")
for j,(sel,title) in enumerate([(range(10),"All 10 axles: rods on the three-fold axes, three plates each"),([0],"One axle: truncated triangle, regular hexagon, truncated triangle")]):
  ax=fig.add_axes([j*0.5,0.12,0.5,0.82],projection="3d"); ax.set_box_aspect((1,1,1)); ax.axis("off"); ax.view_init(elev=20,azim=35)
  lim=2.0; ax.set_xlim(-lim,lim);ax.set_ylim(-lim,lim);ax.set_zlim(-lim,lim)
  polys=[P for (k,i,P,n,d) in plates if i in sel]; cols=[("#d98c5f",0.45) if k=="tt" else ("#efe4c8",0.35) for (k,i,P,n,d) in plates if i in sel]
  ax.add_collection3d(Poly3DCollection(polys,facecolors=[matplotlib.colors.to_rgba(c,a) for c,a in cols],edgecolors="#4a3a2a",linewidths=0.5))
  rods=[[-1.9*axes[i],1.9*axes[i]] for i in sel]
  ax.add_collection3d(Line3DCollection(rods,colors="#2a2a2a",linewidths=2.2))
  fig.text(j*0.5+0.25,0.07,title,ha="center",fontsize=13,fontweight="bold",color="#222")
fig.text(0.5,0.025,"terracotta: truncated triangles (the pit-wall planes of the excavated dodecahedron) · cream: regular central hexagons · black: three-fold rods",ha="center",fontsize=10.5,color="#555")
fig.text(0.99,0.005,"DICTO · dictospheres.com",ha="right",fontsize=9,color="#777")
fig.savefig("axles.png",dpi=140); print("render ok")
