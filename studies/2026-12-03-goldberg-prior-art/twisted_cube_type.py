import numpy as np, math
from scipy.spatial import ConvexHull
r=1/math.sqrt(3); h=math.sqrt(2/3)
v=[np.array([r*math.cos(math.pi*k/3), r*math.sin(math.pi*k/3),0]) for k in range(6)]
N=np.array(v+[v[k]+[0,0,-h/2] for k in (0,2,4)]+[[0,0,-h]])
VN=ConvexHull(N).volume
def faces(P):
  hu=ConvexHull(P); eq=np.round(hu.equations,9); planes=np.unique(eq,axis=0)
  out=[]
  for pl in planes:
    on=[i for i,p in enumerate(P) if abs(pl[:3]@p+pl[3])<1e-9]; out.append(len(on))
  return hu.volume, sorted(out)
for name,M in [("reflect z",np.diag([1,1,-1.])),("reflect z + rot60",np.array([[.5,-math.sqrt(3)/2,0],[math.sqrt(3)/2,.5,0],[0,0,-1]]))]:
  P=np.vstack([N,N@M.T]); P=np.unique(P.round(12),axis=0)
  vol,f=faces(P); print(name,"vertices",len(P),"hull vol/2VN",round(vol/(2*VN),9),"face sizes",f)
print("--- hull vertices only")
for name,M in [("reflect z",np.diag([1,1,-1.])),("rot180 about x-axis",np.diag([1,-1,-1.])),("reflect z + rot60",np.array([[.5,-math.sqrt(3)/2,0],[math.sqrt(3)/2,.5,0],[0,0,-1]]))]:
  P=np.vstack([N,N@M.T]); hu=ConvexHull(P); Q=np.unique(P[hu.vertices].round(12),axis=0)
  vol,f=faces(Q); 
  hq=ConvexHull(Q); E=set()
  for s in hq.simplices: pass
  print(name,"V",len(Q),"faces",len(f),"sizes",f,"E",(sum(f))//2,"vol ok",round(vol/(2*VN),9), "z levels",sorted(set(np.round(Q[:,2]/h,6))))
