import numpy as np, itertools
exec(open('roof_pitted.py').read().split("print(len(Dp)")[0])
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
from collections import Counter
c=2/3; CUB=np.array([[s*(i==0),s*(i==1),s*(i==2),-c] for i in range(3) for s in (1,-1)],float)
def faces(V):
    h=ConvexHull(V); F={}
    for sm,eq in zip(h.simplices,h.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
    return h,[sorted(f) for f in F.values()],list(F.keys())
out=Counter(); ex={}
for P in Dp:
    hP,FP,EP=faces(P); res=[]
    # outer part = piece minus cube: the piece is convex and contains the cube's central region; piece \ cube = union over cube faces
    # of piece ∩ {beyond that face}; for pieces cut by ONE cube face this is convex: piece ∩ {s x_i >= c}
    hsP=hP.equations
    hsc=np.r_[hsP,CUB]; Vc=HalfspaceIntersection(hsc,P.mean(0)*0.02).intersections
    cuts=[e for e in CUB if np.sum(np.abs(Vc@e[:3]+e[3])<1e-9)>=3]
    if len(cuts)!=1: out[('core on',len(cuts),'cube faces: outer part not convex')]+=1; continue
    e=cuts[0]; hs=np.r_[hsP,[np.r_[-e[:3],-e[3]]]]
    A=hs[:,:3]; b=-hs[:,3]; r=linprog([0,0,0,-1],A_ub=np.c_[A,np.linalg.norm(A,axis=1)],b_ub=b,bounds=[(None,None)]*3+[(0,None)])
    V=HalfspaceIntersection(hs,r.x[:3]).intersections; V=np.unique(V.round(9),axis=0)
    h,F,K=faces(V); nf=len(F)
    edges={frozenset(x) for f in F for x in itertools.combinations(f,2) if sum(1 for g in F if set(x)<=set(g))==2}
    simple=all(sum(1 for ed in edges if v in ed)==3 for v in range(len(V)))
    cubeface=[k for k,f in enumerate(F) if all(abs(e[:3]@V[i]+e[3])<1e-9 for i in f)][0]
    sf=[]
    for j in range(nf):
        if j==cubeface or set(F[j])&set(F[cubeface]): continue
        if all(any(len(set(F[k])&set(F[x]))>=2 for x in (j,cubeface)) for k in range(nf) if k not in (j,cubeface)):
            sf.append((len(F[cubeface]),len(F[j]),len(V)-len(F[cubeface])-len(F[j])))
    key=(nf,len(V),simple,len(F[cubeface]),tuple(sorted(len(f) for f in F)),tuple(sorted(set(sf))))
    out[key]+=1
for k,v in out.items(): print(v,'x',k)
