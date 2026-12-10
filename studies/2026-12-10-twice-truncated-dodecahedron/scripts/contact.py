import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
p=(1+5**.5)/2
V=[np.array(v,float) for v in itertools.product((-1,1),repeat=3)]
for a in (-1,1):
    for b in (-1,1): V+=[np.array(v,float) for v in ((0,a/p,b*p),(a/p,b*p,0),(b*p,0,a/p))]
V=np.array(V); eqD=np.unique(np.round(ConvexHull(V).equations,12),axis=0)
def roofH(i,s):
    e=np.zeros(4); e[i]=-s; e[3]=1.0; return np.vstack([eqD,e])
def folded(i,s):   # roof on face s of axis i, reflected in the plane x_i = s
    H=roofH(i,s).copy(); M=np.ones(3); M[i]=-1
    n=H[:,:3]*M; d=H[:,3].copy()
    # reflection x -> x M + t with t_i = 2 s ; plane n.x + d <= 0 becomes (nM).y + d - (nM).t <= 0
    t=np.zeros(3); t[i]=2*s; d=d - (n@t)
    return np.hstack([n,d[:,None]])
def common(H1,H2,eps):
    H=np.vstack([H1,H2]).copy(); H[:,3]-=eps*np.linalg.norm(H[:,:3],axis=1)      # grow both by eps
    A=np.hstack([H[:,:3],np.linalg.norm(H[:,:3],axis=1)[:,None]]); r=linprog([0,0,0,-1],A_ub=A,b_ub=-H[:,3],bounds=[(None,None)]*3+[(0,None)])
    if not r.success or r.x[3]<1e-12: return None
    P=HalfspaceIntersection(H,r.x[:3]).intersections; P=P-P.mean(0); s=np.linalg.svd(P,compute_uv=False); return s
for eps in (1e-3,1e-5):
    s=common(folded(1,1),folded(2,1),eps)
    print(f"grow {eps}: common part of the +y and +z folded roofs, spread along its three main directions:", None if s is None else np.round(s,6))
s=common(folded(0,1),folded(1,1),1e-5); print("control pair +x,+y:", None if s is None else np.round(s,6))
s=common(folded(1,1),folded(1,-1),1e-5); print("control opposite +y,-y:", None if s is None else np.round(s,6))
