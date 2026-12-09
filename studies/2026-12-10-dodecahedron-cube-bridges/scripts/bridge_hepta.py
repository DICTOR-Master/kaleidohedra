import numpy as np, itertools
from scipy.spatial import ConvexHull
p=(1+5**.5)/2; q=1/p; R=p
V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
  for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V); h=ConvexHull(V)
F={}
for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,9)),set()).update(s)
tets=[]
for key,vs in F.items():
  n=np.array(key[:3]); vs=list(vs); C=V[vs].mean(0); u=V[vs[0]]-C; u/=np.linalg.norm(u); w=np.cross(n,u)
  vs.sort(key=lambda i: np.arctan2((V[i]-C)@w,(V[i]-C)@u))
  for a,b in zip(vs,vs[1:]+vs[:1]): tets.append((C,V[a],V[b]))
assert len(tets)==60
rng=np.random.default_rng(7)
in_cube=lambda X: np.all(np.abs(X)<=R+1e-12,axis=-1)
whole=0; cut=0; cutkinds={}
for (Fc,A,B) in tets:
  Bm=np.array([Fc,A,B]).T*(2/3)          # columns b_F, b_A, b_B
  Bi=np.linalg.inv(Bm)
  # pieces of this cone that meet the bridge (between the face plane sum=3/2 and the cube): enumerate boxes up to a bound
  for i,j,k in itertools.product(range(4),repeat=3):
    for half in (0,1):   # 0: heptahedron (lower half, sum <= i+j+k+3/2), 1: flip
      S=rng.random((2500,3))+np.array([i,j,k])
      s=S.sum(1); base=i+j+k+1.5
      S=S[(s<=base) if half==0 else (s>base)]
      X=S@Bm.T
      inb=in_cube(X)&(S.sum(1)>=1.5)       # in the bridge: inside the cube, beyond the dodecahedron's face
      if not inb.any(): continue
      if inb.all(): whole+=1
      else:
        cut+=1; frac=round(inb.mean(),2); cutkinds[frac]=cutkinds.get(frac,0)+1
print("pieces (heptahedra or flips) meeting the bridge, over all 60 cones: whole inside the bridge",whole,", cut by the bridge's boundary",cut)
print("cut pieces by the fraction inside (sampled):",dict(sorted(cutkinds.items())))
