import json, numpy as np
from scipy.spatial import ConvexHull
p=(1+5**.5)/2
def rot(ax,t):
  ax=np.array(ax,float);ax/=np.linalg.norm(ax);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def group(g):
  G=[np.eye(3)]
  while True:
    add=[x for x in [a@b for a in G for b in g] if not any(np.allclose(x,y) for y in G)]
    if not add: return G
    for x in add:
      if not any(np.allclose(x,y) for y in G): G.append(x)
def edges(P,dec):
  h=ConvexHull(P); F={}
  for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,dec)),set()).update(s)
  E=set()
  for key,vs in F.items():
    vs=list(vs); c=P[vs].mean(0); nn=np.array(key[:3]); u=P[vs[0]]-c; u/=np.linalg.norm(u); w=np.cross(nn,u)
    vs.sort(key=lambda i: np.arctan2((P[i]-c)@w,(P[i]-c)@u))
    for a,b in zip(vs,vs[1:]+vs[:1]): E.add(tuple(sorted((a,b))))
  return E
q=1/p; V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
  for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V)
# symmetry axes of this frame: 5-fold = face normals of the dodecahedron, 3-fold = corners, 2-fold = edge midpoints
hV=ConvexHull(V); ax5=[];ax3=[];ax2=[]
for e in hV.equations:
  d=e[:3]/np.linalg.norm(e[:3])
  if not any(abs(abs(d@x)-1)<1e-9 for x in ax5): ax5.append(d)
for v in V:
  d=v/np.linalg.norm(v)
  if not any(abs(abs(d@x)-1)<1e-9 for x in ax3): ax3.append(d)
for a,b in edges(V,6):
  m=(V[a]+V[b]); d=m/np.linalg.norm(m)
  if not any(abs(abs(d@x)-1)<1e-9 for x in ax2): ax2.append(d)
print("axes:",len(ax5),"five-fold,",len(ax3),"three-fold,",len(ax2),"two-fold")
n=np.ones(3)/3**.5; H=V[np.abs(V@n-3**.5/3)<1e-6]-3**.5/3*n
I=group([rot((0,p,1),2*np.pi/5),rot((1,1,1),2*np.pi/3)])
A=np.vstack([(g@(rot(n,np.arctan(3**.5*(5**.5-2)/3))@H.T)).T for g in I]); U=[]
for x in A:
  if not any(np.linalg.norm(x-y)<1e-9 for y in U): U.append(x)
U=np.array(U); h=ConvexHull(U); pl={}
for e in h.equations: pl.setdefault(tuple(np.round(e,6)),e)
D=np.array([e[:3]/(-e[3]) for e in pl.values()])
O=np.array(json.load(open("og.json")),float)
def report(name,P,dec):
  E=edges(P,dec); cnt={"five":0,"three":0,"two":0}
  for a,b in E:
    d=P[a]-P[b]; d/=np.linalg.norm(d)
    for k,AX in (("five",ax5),("three",ax3),("two",ax2)):
      if any(abs(abs(d@x)-1)<1e-7 for x in AX): cnt[k]+=1
  print(f"{name}: {len(E)} edges; along five-fold {cnt['five']}, three-fold {cnt['three']}, two-fold {cnt['two']}")
report("Dancing Star",U,6); report("Dancing Sun",D,4)
# OG from app data is in its own frame: find its axes by its own symmetry is costly; instead align by checking its 12 five-fold corners
r=np.linalg.norm(O,axis=1); print("OG frame check: corners on our five-fold axes:",sum(1 for v in O if any(abs(abs((v/np.linalg.norm(v))@x)-1)<1e-7 for x in ax5)))
report("OG (control)",O,6)
print("--- intrinsic test: edge direction d is an axis direction (rotation about the line through the centre along d maps the corners to themselves) ---")
def intrinsic(name,P,dec):
  E=edges(P,dec); cnt={2:0,3:0,5:0}
  for a,b in E:
    d=P[a]-P[b]
    # the line must pass through the centre to be an axis: distance of the line from the origin
    for k in (2,3,5):
      R=rot(d,2*np.pi/k); Q=(R@P.T).T
      if all(np.linalg.norm(P-x,axis=1).min()<1e-7 for x in Q): cnt[k]+=1
  print(f"{name}: {len(E)} edges; edges on an axis: two-fold {cnt[2]}, three-fold {cnt[3]}, five-fold {cnt[5]}")
intrinsic("Dancing Star",U,6); intrinsic("Dancing Sun",D,4); intrinsic("OG (control)",O,6)
