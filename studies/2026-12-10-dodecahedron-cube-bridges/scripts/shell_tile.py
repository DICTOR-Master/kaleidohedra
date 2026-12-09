import numpy as np, itertools
# cube of edge 2 cut from its centre into 24 tetrahedra (centre O, face centre F, two ends of an edge of that face) — #126 rule
C=np.array(list(itertools.product((-1,1),repeat=3)),float)
tets=[]
for ax in range(3):
  for sg in (1,-1):
    F=np.zeros(3); F[ax]=sg
    fv=[v for v in C if v[ax]==sg]
    for a,b in itertools.combinations(fv,2):
      if np.sum(np.abs(a-b))==2: tets.append((F,a,b))   # face edges (differ in one coordinate)
assert len(tets)==24
def member(X,d):
  # X: (N,3) points; returns count of filled-build pieces of depth d containing each point (should be 0 or 1)
  cnt=np.zeros(len(X),int)
  for F,A,B in tets:
    M=np.array([F,A,B]).T*(2/3); s=X@np.linalg.inv(M).T      # skew coordinates
    inside=np.all(s>=0,axis=1)
    n=np.floor(s); f=s-n; N=n.sum(1); Fs=f.sum(1)
    build=(N<=d)&(Fs<=1.5)&(N==N)&inside & ((N<d)|(Fs<=1.5))
    # build pieces: H + n, sum n = 0..d  (lower half Fs<=3/2); windows: H' + n, sum n <= d-1 (upper half Fs>3/2)
    hb=inside&(Fs<=1.5)&(N<=d)
    hw=inside&(Fs>1.5)&(N<=d-1)
    cnt+=hb.astype(int)+hw.astype(int)
  return cnt
rng=np.random.default_rng(3)
for d in (0,1,2):
  N=[1,5,14,30][d]; vol=24*N*(8/9)*(8/24)   # per tetra vol(T)=8/24
  print(f"depth {d}: {24*N} bodies, volume {vol:.4f}")
  for name,basis in (("simple cubic",np.eye(3)),("body-centred",0.5*np.array([[-1,1,1],[1,-1,1],[1,1,-1]],float)),("face-centred",0.5*np.array([[0,1,1],[1,0,1],[1,1,0]],float))):
    s=(vol/abs(np.linalg.det(basis)))**(1/3); L=basis*s
    # sample the fundamental cell, count coverage by translates within reach
    P=rng.random((60000,3))@L.T
    reach=int(np.ceil((2*d+4)/3*np.sqrt(3)/ (s*0.5)))+1
    tot=np.zeros(len(P),int)
    for k in itertools.product(range(-reach,reach+1),repeat=3):
      t=np.array(k)@L.T
      if np.linalg.norm(t)>2*((2*d+4)/3)*np.sqrt(3)+s*2: continue
      tot+=member(P-t,d)
    print(f"   {name:13s} spacing {s:.4f}: covered once {np.mean(tot==1):.4f}, holes {np.mean(tot==0):.4f}, overlaps {np.mean(tot>1):.4f}")
