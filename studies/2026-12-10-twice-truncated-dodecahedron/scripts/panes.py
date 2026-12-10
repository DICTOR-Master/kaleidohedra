# DICTO 10 Dec: "I have a physical model in my hand and the opposite ends necessarily collide". The volume test cannot see panes
# (zero thickness) passing through one another. Here: every pair of hollow faces (folded-in roofs) that CROSS — meet along a segment
# lying inside both faces, not just along a shared edge. Band (±y, ±z) alone; all six in; both ridge cycles. With Claude (Anthropic).
import numpy as np, itertools
from scipy.spatial import ConvexHull
p=(1+5**.5)/2
def dodeca(orient):
    V=[np.array(v,float) for v in itertools.product((-1,1),repeat=3)]
    for a in (-1,1):
        for b in (-1,1):
            V+=[np.array(v,float) for v in (((0,a*p,b/p),(b/p,0,a*p),(a*p,b/p,0)) if orient==0 else ((0,a/p,b*p),(b*p,0,a/p),(a/p,b*p,0)))]
    return np.array(V)
def hollow_faces(V,k,s):
    P=V[s*V[:,k]>=1-1e-12]; h=ConvexHull(P); F={}
    for eq,sm in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,8)),set()).update(sm)
    out=[]
    for key,vs in F.items():
        if abs(abs(key[k])-1)<1e-9: continue
        Q=P[list(vs)].copy(); Q[:,k]=2*s-Q[:,k]; c=Q.mean(0); n=np.cross(Q[1]-Q[0],Q[2]-Q[0]); n/=np.linalg.norm(n)
        a=Q[0]-c; a/=np.linalg.norm(a); b=np.cross(n,a); Q=Q[np.argsort([np.arctan2((q-c)@b,(q-c)@a) for q in Q])]
        out.append(Q)
    return out
def inside_poly(x,Q,n,tol=1e-9):
    k=len(Q)
    return all(np.dot(np.cross(Q[(i+1)%k]-Q[i], x-Q[i]), n) >= -tol for i in range(k)) or all(np.dot(np.cross(Q[(i+1)%k]-Q[i], x-Q[i]), n) <= tol for i in range(k))
def crossing(A,B):
    nA=np.cross(A[1]-A[0],A[2]-A[0]); nA/=np.linalg.norm(nA); nB=np.cross(B[1]-B[0],B[2]-B[0]); nB/=np.linalg.norm(nB)
    if np.linalg.norm(np.cross(nA,nB))<1e-9: return False                # parallel planes: coplanar contact, not a crossing
    # points where B's edges pierce A's plane strictly inside A (and vice versa): a crossing through the interiors
    def pierce(P,Q,nQ):
        dQ=nQ@Q[0]; hits=[]
        for i in range(len(P)):
            u,v=P[i],P[(i+1)%len(P)]; du,dv=nQ@u-dQ,nQ@v-dQ
            if du*dv<-1e-18:
                x=u+(v-u)*du/(du-dv)
                if inside_poly(x,Q,nQ,-1e-7): hits.append(x)      # strictly inside (margin 1e-7)
        return hits
    return len(pierce(B,A,nA))>0 or len(pierce(A,B,nB))>0
for orient in (0,1):
    V=dodeca(orient)
    for label,faces_ in (("band ±y, ±z",[(1,1),(1,-1),(2,1),(2,-1)]),("all six",[(i,s) for i in range(3) for s in (1,-1)])):
        F=[(f,Q) for f in faces_ for Q in hollow_faces(V,*f)]
        c=[(F[i][0],F[j][0]) for i,j in itertools.combinations(range(len(F)),2) if F[i][0]!=F[j][0] and crossing(F[i][1],F[j][1])]
        print(f"ridge cycle {orient+1}, {label}: hollow faces crossing through each other: {len(c)} {sorted(set(c))[:6]}")
# independent: points in the cube, membership in each hollow (convex hull of its folded corners)
from scipy.spatial import Delaunay
rng=np.random.default_rng(3); X=rng.uniform(-1,1,size=(400000,3))
for orient in (0,1):
    V=dodeca(orient)
    def hull_pts(k,s):
        P=V[s*V[:,k]>=1-1e-12].copy(); P[:,k]=2*s-P[:,k]; return Delaunay(P)
    H={f:hull_pts(*f) for f in [(i,s) for i in range(3) for s in (1,-1)]}
    inn={f:H[f].find_simplex(X)>=0 for f in H}
    for label,fs in (("band",[(1,1),(1,-1),(2,1),(2,-1)]),("all six",list(H))):
        cnt=sum(inn[f].astype(int) for f in fs)
        pairs={ (a,b):int(np.sum(inn[a]&inn[b])) for a,b in itertools.combinations(fs,2) if np.sum(inn[a]&inn[b])>0}
        print(f"ridge cycle {orient+1}, {label}: sample points in two hollows at once: {int(np.sum(cnt>1))}; by pair: {pairs}")
# debug one reported crossing (cycle 2, all six): show the faces and the piercing point
V=dodeca(1)
A_=hollow_faces(V,0,-1); B_=hollow_faces(V,2,-1)
for A in A_:
    for B in B_:
        if crossing(A,B):
            nA=np.cross(A[1]-A[0],A[2]-A[0]); nA/=np.linalg.norm(nA); dA=nA@A[0]
            for i in range(len(B)):
                u,v=B[i],B[(i+1)%len(B)]; du,dv=nA@u-dA,nA@v-dA
                if du*dv<-1e-18:
                    x=u+(v-u)*du/(du-dv)
                    print("A corners", np.round(A,4).tolist()); print("B edge", np.round(u,4).tolist(), np.round(v,4).tolist(), "pierces A's plane at", np.round(x,5).tolist(), "inside A:", inside_poly(x,A,nA,-1e-7))
            raise SystemExit
