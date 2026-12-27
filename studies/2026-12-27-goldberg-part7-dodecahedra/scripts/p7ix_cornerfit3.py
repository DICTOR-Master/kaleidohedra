"""12-IX corner fit, fixed correspondence (28 Dec). Goldberg Fig. 9 corners read on the gridded crop (+-5 px): (top x, top y,
front z). Correspondence fixed from the fit3 pose; model corners re-identified each step by nearest to the start positions.
Cap c scanned; t, view, tilt, scale, offsets fitted by least squares. Control: the same with the 9-VIII third."""
exec(open("p7_ix_fit3.py").read().split("x0=np.load")[0])
from scipy.optimize import least_squares
D={"H":(260,470,1067),"B1":(123,606,1445),"B2":(123,606,1525),"F":(647,465,1440),"A2":(345,385,1570),"C":(200,652,1570),
   "G":(460,413,1068),"A":(345,385,980),"I":(490,470,1065),"E1":(645,558,1310),"E2":(645,558,1475),"F2":(647,465,1520),"D":(490,652,1570)}
y=np.load("p7ix3_12-IX.npy"); k=int(y[-2]); y=y[:-2]
def corners(t,c,a,b,g,e,s,tx,ty,fy,mk,sz=1.0):
    P=mk(t,c)@G[k].T; R=rotm(a,b,g); F,S=views(R,e,0)
    return np.c_[s*(P@R[:2].T)+[tx+20,ty+15], sz*s*(P@F[1])+fy+15]
def run(mk,label,t0):
    ref=corners(t0,y[1],*y[2:5],y[5],*y[7:10],y[10],mk=mk)
    names=list(D); Dm=np.array([D[n] for n in names],float)
    idx=[int(np.argmin(np.linalg.norm(ref-d,axis=1))) for d in Dm]
    print(label,"start pairing distances",np.round([np.linalg.norm(ref[i]-d) for i,d in zip(idx,Dm)],0).astype(int).tolist())
    for c in (0.25,1/3):
        def res(p):
            try: M=corners(p[0],c,*p[1:-1],mk=mk,sz=p[-1])
            except Exception: return np.full(3*len(Dm),1e3)
            M=np.array([M[np.argmin(np.linalg.norm(M-r,axis=1))] for r in ref[idx]])
            return (M-Dm).ravel()
        p0=np.r_[t0,y[2:5],y[5],y[7:10],y[10],1.0]
        o=least_squares(res,p0,max_nfev=3000); r=res(o.x).reshape(-1,3); d=np.linalg.norm(r,axis=1)
        [print("     ",n,np.round(rr).astype(int).tolist()) for n,rr in zip(names,r)]
        print("  sz %.4f"%o.x[-1]); print("  %s c %.3f: t %.3f rms %.2f px max %.1f px (%s)"%(label,c,o.x[0],np.sqrt((d**2).mean()),d.max(),names[int(np.argmax(d))]),flush=True)
run(lambda t,c: third(t,c),"12-IX",y[0])
