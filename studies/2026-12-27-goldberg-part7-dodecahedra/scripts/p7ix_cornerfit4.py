"""12-IX corner fit with Goldberg's 16-I family (28 Dec): 16-I compressed normal to one hexagonal face still fills space (Goldberg
1979 p. 491). Our third of 16-I, compressed by lam along each of the four hexagon normals in turn (cap c = 1/4), fitted to the 13
corners read from Fig. 9 (fixed correspondence from the fit3 pose), least squares over t, view, tilt, scale, offsets, lam."""
exec(open("p7_ix_fit3.py").read().split("x0=np.load")[0])
from scipy.optimize import least_squares
D={"H":(260,470,1067),"B1":(123,606,1445),"B2":(123,606,1525),"F":(647,465,1440),"A2":(345,385,1570),"C":(200,652,1570),
   "G":(460,413,1068),"A":(345,385,980),"I":(490,470,1065),"E1":(645,558,1310),"E2":(645,558,1475),"F2":(647,465,1520),"D":(490,652,1570)}
names=list(D); Dm=np.array([D[n] for n in names],float)
y=np.load("p7ix3_12-IX.npy"); k=int(y[-2]); y=y[:-2]
def corners(p,ax):
    t,a,b,g,e,s,tx,ty,fy,lam=p; P=third(t,0.25)
    n=np.array(ax,float)/np.linalg.norm(ax); P=(P+(lam-1)*np.outer(P@n,n))@G[k].T
    R=rotm(a,b,g); F,S=views(R,e,0)
    return np.c_[s*(P@R[:2].T)+[tx+20,ty+15], s*(P@F[1])+fy+15]
p0=np.r_[y[0],y[2:5],y[5],y[7:10],y[10],1.0]
ref=corners(p0,(1,1,1)); idx=[int(np.argmin(np.linalg.norm(ref-d,axis=1))) for d in Dm]
for ax in [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]:
    def res(p):
        try: M=corners(p,ax)
        except Exception: return np.full(3*len(Dm),1e3)
        M=np.array([M[np.argmin(np.linalg.norm(M-r,axis=1))] for r in ref[idx]]); return (M-Dm).ravel()
    best=None
    for l0 in (0.6,1.0,1.4):
        q=p0.copy(); q[-1]=l0; o=least_squares(res,q,max_nfev=4000)
        d=np.linalg.norm(res(o.x).reshape(-1,3),axis=1)
        if best is None or (d**2).mean()<best[1]: best=(o.x,(d**2).mean(),d)
    x,ms,d=best; print("axis %-12s lam %.3f: rms %.2f px, max %.1f px (%s)"%(ax,x[-1],np.sqrt(ms),d.max(),names[int(np.argmax(d))]),flush=True)
