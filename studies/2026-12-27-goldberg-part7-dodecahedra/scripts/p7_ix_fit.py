"""12-IX against Goldberg's Fig. 9 top view (27 Dec 2026; drawing first). Model: 16-I (Part IV exact_16i.py, floats here) and its
third by half-planes at 120 deg from the 3-fold axis (1,1,1) through d(t) = (1,-1,0) + t (1,1,-2) and its turn; the row 12-IX holds
for t in (0, 1/3) and (1/3, 1) (p7_ix.py). The view: orthographic, unknown rotation and scale. Drawn: the visible edges of the third
and the outline of the whole 16-I (thin). Score: mean symmetric distance between dark pixels and the model raster. Searches
rotations (Fibonacci sphere x in-plane angle) at t = 1/6 and 2/3, refines rotation, scale, shift and t. Control: the same search
with the rhombic dodecahedron's quarter in place of the third must fit worse. FINAL ok when the best third fits under 4 px."""
import numpy as np, itertools
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt
from scipy.spatial import ConvexHull, HalfspaceIntersection
img=np.array(Image.open('g9f-08.png').convert('L'))<128
D=img[15:660,35:660]
C=np.array([(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)],float)
pts=[]
for i,a in enumerate(C):
    for j,b in enumerate(C):
        if i!=j: pts.append(a+(b-a)/3)
    pts.append(2*a/3)
V16=np.array(pts); H16=ConvexHull(V16)
def eqs(Pv):
    h=ConvexHull(Pv); out=[]
    for e in h.equations:
        if not any(np.allclose(e,m,atol=1e-9) for m in out): out.append(e)
    return np.array(out)
E16=eqs(V16); c=np.array([1,1,1.0])/np.sqrt(3); u=np.array([1,-1,0.0]); w=np.array([1,1,-2.0])
rot3=lambda v: np.array([v[1],v[2],v[0]])
def third(t):
    d=u+t*w; d2=rot3(d); n1=np.cross(c,d); n2=np.cross(d2,c)
    if n1@d2<0: n1,n2=-n1,-n2
    H=np.vstack([E16,[np.r_[-n1,0],np.r_[-n2,0]]])
    interior=(d/np.linalg.norm(d)+d2/np.linalg.norm(d2))*0.8+c*0.1
    hs=HalfspaceIntersection(H,interior); P=hs.intersections; P=P[ConvexHull(P).vertices]
    return P
def facelist(P):
    h=ConvexHull(P); F={}
    for e,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(e,7)),set()).update(s)
    return [(np.array(k[:3]),sorted(v)) for k,v in F.items()]
def raster(P,R,s,t2,outline):
    im=Image.new('L',(D.shape[1],D.shape[0]),0); dr=ImageDraw.Draw(im); A=s*R[:2]
    vd=R[2]
    for n,f in facelist(P):
        if n@vd>1e-9:
            Q=P[f]; cq=Q.mean(0); ex=Q-cq; ang=np.arctan2(ex@R[1],ex@R[0]); Q=Q[np.argsort(ang)]
            for i in range(len(Q)): dr.line([tuple(A@Q[i]+t2),tuple(A@Q[(i+1)%len(Q)]+t2)],fill=255,width=2)
    if outline is not None:
        pr=outline@A.T+t2; hv=ConvexHull(pr).vertices
        for i in range(len(hv)): dr.line([tuple(pr[hv[i]]),tuple(pr[hv[(i+1)%len(hv)]])],fill=255,width=1)
    return np.array(im)>0
def score(P,R,s,t2,outline):
    Rr=raster(P,R,s,t2,outline)
    if Rr.sum()<30: return 1e3
    return 0.5*(edt(~D)[Rr].mean()+edt(~Rr)[D].mean())
def rotm(a,b,g):
    ca,sa,cb,sb,cg,sg=np.cos(a),np.sin(a),np.cos(b),np.sin(b),np.cos(g),np.sin(g)
    Rz=np.array([[ca,-sa,0],[sa,ca,0],[0,0,1]]); Ry=np.array([[cb,0,sb],[0,1,0],[-sb,0,cb]]); Rz2=np.array([[cg,-sg,0],[sg,cg,0],[0,0,1]])
    M=Rz2@Ry@Rz; M[1]*=-1; return M   # image y down
def fit(make, ts, outline):
    starts=[]
    N=60; gr=(1+5**0.5)/2
    for t in ts:
        P=make(t)
        for k in range(N):
            z=1-2*(k+0.5)/N; th=2*np.pi*k/gr; b=np.arccos(z); a=th
            for g in np.linspace(0,2*np.pi,8,endpoint=False):
                R=rotm(a,b,g); pr=V16@(R[:2].T); sc=min(D.shape[1]/np.ptp(pr[:,0]),D.shape[0]/np.ptp(pr[:,1]))*0.95
                t2=np.array([D.shape[1]/2,D.shape[0]/2])-(V16@R[:2].T*sc).mean(0)
                starts.append((score(P,R,sc,t2,outline),t,a,b,g,sc,t2))
    starts.sort(key=lambda z:z[0]); best=None
    for sc0,t,a,b,g,sc,t2 in starts[:10]:
        f=lambda x: score(make(x[0]),rotm(*x[1:4]),x[4],x[5:7],outline) if (ts[0]<0.34 and 0.01<x[0]<0.32) or (ts[0]>0.34 and 0.35<x[0]<0.98) or True else 1e3
        o=minimize(f,np.r_[t,a,b,g,sc,t2],method='Powell',options=dict(xtol=1e-4,ftol=1e-5,maxiter=6000))
        if best is None or o.fun<best.fun: best=o
    return best
res={}
for lab,ts in (('third, t near 1/6',[1/6]),('third, t near 2/3',[2/3])):
    o=fit(third,ts,V16); res[lab]=o; print('%s: %.2f px at t = %.4f'%(lab,o.fun,o.x[0]),flush=True); np.save('p7ixfit_%s.npy'%lab[-3:].replace('/',''),o.x)
# control: a quarter of the RD with the same outline (wrong solid)
RD=np.array([p for p in itertools.product((1,-1),repeat=3)]+[(2,0,0),(-2,0,0),(0,2,0),(0,-2,0),(0,0,2),(0,0,-2)],float)*1.5
ctrl=lambda t: np.array([p for p in RD if p[0]>=-1e-9 and p[1]>=-1e-9]+[(0,0,3.0),(0,0,-3.0),(0,0,0)])
oc=fit(ctrl,[0.0],V16); print('control (quarter of the rhombic dodecahedron): %.2f px'%oc.fun)
bestf=min(o.fun for o in res.values())
print('FINAL ok' if bestf<4 and bestf<oc.fun else 'FINAL FAIL')
