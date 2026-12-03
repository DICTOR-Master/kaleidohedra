import numpy as np, math, itertools
from scipy.spatial import ConvexHull
r=1/math.sqrt(3); h=math.sqrt(2/3)
v=[np.array([r*math.cos(math.pi*k/3), r*math.sin(math.pi*k/3),0]) for k in range(6)]
L={k:v[k]+np.array([0,0,-h/2]) for k in (0,2,4)}
A=np.array([0,0,-h])
H=np.array([v[0],v[1],v[2],v[3],L[0],L[2],A]); names=["v0","v1","v2","v3","L0","L2","A"]
V=ConvexHull(H).volume
hull=ConvexHull(H); normals=hull.equations[:,:3]
dirs=[H[i]-H[j] for i in range(7) for j in range(i)]+list(normals)
dirs=[d/np.linalg.norm(d) for d in dirs]
cands=list(dirs)
for a,b in itertools.combinations(dirs,2):
  c=np.cross(a,b); n=np.linalg.norm(c)
  if n>1e-6: cands.append(c/n)
uniq=[]
for c in cands:
  if not any(abs(abs(c@u)-1)<1e-7 for u in uniq): uniq.append(c)
print("candidate dirs",len(uniq))
def rot(axis,ang):
  a=axis/np.linalg.norm(axis); K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]])
  return np.eye(3)+math.sin(ang)*K+(1-math.cos(ang))*K@K
hits=[]
pts=np.random.default_rng(0).random((20000,3))
for pi,P in enumerate(H):
  for u in uniq:
    for w in uniq:
      if abs(u@w)>1e-7: continue
      R3=rot(u,2*math.pi/3); R2=rot(w,math.pi)
      G=[np.eye(3),R3,R3@R3]; G=G+[g@R2 for g in G]
      imgs=[(H-P)@g.T+P for g in G]
      allp=np.vstack(imgs); hv=ConvexHull(allp)
      if abs(hv.volume-6*V)>1e-9: continue
      hits.append((names[pi],u.round(4),w.round(4),len(hv.equations)))
print(len(hits))
for x in hits[:20]: print(x)
P=H[5]; u=np.array([0,0,-1.]); w=np.array([0,1.,0])
R3=rot(u,2*math.pi/3); R2=rot(w,math.pi)
G=[np.eye(3),R3,R3@R3]; G=G+[g@R2 for g in G]
imgs=[(H-P)@g.T+P for g in G]
allp=np.vstack(imgs); hv=ConvexHull(allp)
vs=np.unique(allp[hv.vertices].round(9),axis=0); print("hull vertices",len(vs)); print(vs)
zs=sorted(set(vs[:,2].round(9))); print("z levels",zs, "height",zs[-1]-zs[0], "h=",h)
for z in zs:
  t=vs[abs(vs[:,2]-z)<1e-8]; d=[np.linalg.norm(t[i]-t[j]) for i in range(len(t)) for j in range(i)]; print("z",z,"sides",np.round(d,6))
lo=allp.min(0); hi=allp.max(0)
rng=np.random.default_rng(2); S=lo+(hi-lo)*rng.random((200000,3))
inH=np.all(S@hv.equations[:,:3].T+hv.equations[:,3]<-1e-9,axis=1); S=S[inH]
cnt=np.zeros(len(S),int)
for im in imgs:
  e=ConvexHull(im).equations; cnt+=np.all(S@e[:,:3].T+e[:,3]<-1e-9,axis=1)
print("samples",len(S),"cover counts",np.bincount(cnt))
print("handedness dets",[round(np.linalg.det(g),3) for g in G])
