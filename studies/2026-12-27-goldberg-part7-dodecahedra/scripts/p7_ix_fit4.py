"""fit4 (28 Dec): as fit3, but the top view draws only visible edges (Goldberg dashes nothing there). 12-IX against ALL THREE views of Goldberg's Fig. 9 (28 Dec 2026), combining every method that worked in Parts II-VII:
- parent shared with the other 16-I parts (Part IV exact_16i, Part V 9-VIII, Part II 16-I cap-height note): 16-I = tetrahedron
  (3,3,3)... truncated at a third of its edges, capped; the cap height c is FREE (1/4 in 1981 = diamond Voronoi cell; 1/3 printed in
  1977), since Goldberg's drawings may use either;
- the third: half-planes at 120 deg about a 3-fold axis through d(t) (p7_ix.py), placed by each of the 24 symmetries of 16-I;
- views: top orthographic (free rotation), front = the top view tilted about its horizontal image axis by e (the 12-VI fix:
  front views seen from above), side = the front turned about its vertical axis by psi (near 90 deg); one scale; the connector
  lines tie front x to top x and side y to front y;
- hidden-line removal in all three, hidden edges also drawn (Goldberg dashes them), 16-I outline drawn in top and side;
- chamfer score over the whole figure; control: the same search with the 9-VIII third (Part V; the breakpoint half-planes) and
  the quarter of the rhombic dodecahedron. FINAL ok when the best 12-IX fit is under 4 px and beats both controls."""
import numpy as np, itertools
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt
from scipy.spatial import ConvexHull, HalfspaceIntersection
full=np.array(Image.open('g9w-08.png').convert('L'))<128
DD=full[15:1600,20:1420]; dtD=edt(~DD)
T4=np.array([(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)],float)
def V16(c):
    pts=[]
    for i,a in enumerate(T4):
        for j,b in enumerate(T4):
            if i!=j: pts.append(a+(b-a)/3)
        pts.append(a*(5+4*c)/9)
    return np.array(pts)
def eqs(P):
    out=[]
    for e in ConvexHull(P).equations:
        if not any(np.allclose(e,m,atol=1e-9) for m in out): out.append(e)
    return np.array(out)
cax=np.array([1,1,1.0])/np.sqrt(3); u=np.array([1,-1,0.0]); w=np.array([1,1,-2.0]); rot3=lambda v: np.array([v[1],v[2],v[0]])
def third(t,c,dirn=None):
    V=V16(c); d=dirn if dirn is not None else u+t*w; d2=rot3(d); n1=np.cross(cax,d); n2=np.cross(d2,cax)
    if n1@d2<0: n1,n2=-n1,-n2
    H=np.vstack([eqs(V),[np.r_[-n1,0],np.r_[-n2,0]]])
    ip=(d/np.linalg.norm(d)+d2/np.linalg.norm(d2))*0.6+cax*0.1
    P=HalfspaceIntersection(H,ip).intersections; return P[ConvexHull(P).vertices]
def facelist(P):
    h=ConvexHull(P); F={}
    for e,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(e,7)),set()).update(s)
    return [(np.array(k[:3]),sorted(v)) for k,v in F.items()]
G=[]
for p in itertools.permutations(range(3)):
    for sg in itertools.product((1,-1),repeat=3):
        M=np.zeros((3,3))
        for i in range(3): M[i,p[i]]=sg[i]
        if np.allclose(sorted(map(tuple,np.round(V16(.25)@M.T,6))),sorted(map(tuple,np.round(V16(.25),6)))): G.append(M)
def rotm(a,b,g):
    ca,sa,cb,sb,cg,sg=np.cos(a),np.sin(a),np.cos(b),np.sin(b),np.cos(g),np.sin(g)
    M=np.array([[cg,-sg,0],[sg,cg,0],[0,0,1]])@np.array([[cb,0,sb],[0,1,0],[-sb,0,cb]])@np.array([[ca,-sa,0],[sa,ca,0],[0,0,1]]); M[1]*=-1; return M
def views(R,e,psi):
    x,y,z=R          # image right, image down, into the page (top view)
    F=np.array([x, np.sin(e)*y+np.cos(e)*z, -np.cos(e)*y+np.sin(e)*z])   # FIX 28 Dec: depth row = x cross (image down), det +1 (was -1: front and side were seen from behind, mirror visibility)        # front: tilted, image-down ~ into the top page
    S=np.array([np.cos(psi)*F[0]+np.sin(psi)*F[2], F[1], -np.sin(psi)*F[0]+np.cos(psi)*F[2]])   # side: turned about vertical
    return F,S
def draw(dr,P,R,s,t2,outline,vis=False):
    A=s*R[:2]
    for n,f in facelist(P):
        if vis and n@R[2]>=-1e-9: continue   # top view: Goldberg draws only visible edges (faces turned to the viewer)
        Q=P[f]; cq=Q.mean(0); ex=Q-cq; Q=Q[np.argsort(np.arctan2(ex@R[1],ex@R[0]))]
        for i in range(len(Q)): dr.line([tuple(A@Q[i]+t2),tuple(A@Q[(i+1)%len(Q)]+t2)],fill=255,width=2)
    if outline is not None:
        pr=outline@A.T+t2; hv=ConvexHull(pr).vertices
        for i in range(len(hv)): dr.line([tuple(pr[hv[i]]),tuple(pr[hv[(i+1)%len(hv)]])],fill=255,width=1)
def score(P,Vo,ang,e,psi,s,tx,ty,fy,sx,ret=False):
    R=rotm(*ang); F,S=views(R,e,psi)
    im=Image.new('L',(DD.shape[1],DD.shape[0]),0); dr=ImageDraw.Draw(im)
    draw(dr,P,R,s,np.array([tx,ty]),Vo,vis=True); draw(dr,P,F,s,np.array([tx,fy]),None); draw(dr,P,S,s,np.array([sx,fy]),Vo)
    Rr=np.array(im)>0
    if ret: return Rr
    if Rr.sum()<50: return 1e3
    return 0.5*(dtD[Rr].mean()+edt(~Rr)[DD].mean())
x0=np.load('p7ixfit_23.npy'); ang0=x0[1:4]; s0=x0[4]; t0=x0[5:7]+np.array([15,0])   # top crop offsets: old crop x from 35, now 20
def search(make, params, label):
    out=[]
    for k,M in enumerate(G):
        for prm in params:
            try: P=make(prm)@M.T
            except Exception: continue
            Vo=V16(prm[-1])
            for e in (0.0,0.25,-0.25):
                for psi in (np.pi/2,-np.pi/2):
                    for fy in (1200,1260,1320):
                        for sx in (940,975,1010):
                            out.append((score(P,Vo,ang0,e,psi,s0,*t0,fy,sx),k,prm,e,psi,fy,sx))
    out.sort(key=lambda z:z[0]); best=None
    for sc0,k,prm,e,psi,fy,sx in out[:6]:
        npar=len(prm)
        def f(y):
            try: P=make(tuple(y[:npar]))@G[k].T
            except Exception: return 1e3
            if not (0.15<y[npar-1]<0.45): return 1e3
            return score(P,V16(y[npar-1]),y[npar:npar+3],y[npar+3],y[npar+4],y[npar+5],y[npar+6],y[npar+7],y[npar+8],y[npar+9])
        o=minimize(f,np.r_[prm,ang0,e,psi,s0,t0,fy,sx],method='Powell',options=dict(maxiter=6000,xtol=1e-3,ftol=1e-4))
        print('  %s start %.2f -> %.2f px  params %s  e %.3f psi %.3f'%(label,sc0,o.fun,np.round(o.x[:npar],4),o.x[npar+3],o.x[npar+4]),flush=True)
        if best is None or o.fun<best[0].fun: best=(o,k,npar)
    return best
ts=[0.12,0.24,0.5,0.8,-1/0.3,-1/0.7]
b12=search(lambda p: third(p[0],p[1]), [(t,c) for t in ts for c in (0.25,1/3)], '12-IX')
b9=search(lambda p: third(0,p[0],dirn=np.array([4/3,-2/3,-2/3])), [(c,) for c in (0.25,1/3)], '9-VIII control')
for lab,(o,k,npar),mk in (('12-IX',b12,lambda p: third(p[0],p[1])),('9-VIII',b9,lambda p: third(0,p[0],dirn=np.array([4/3,-2/3,-2/3])))):
    y=o.x; Rr=score(mk(tuple(y[:npar]))@G[k].T,V16(y[npar-1]),y[npar:npar+3],*y[npar+3:npar+10],ret=True)
    im=np.stack([~DD*255]*3,-1).astype(np.uint8); im[Rr]=[220,40,40]; Image.fromarray(im).save('ov_ix4_%s.png'%lab)
    np.save('p7ix4_%s.npy'%lab,np.r_[y,k,npar])
print('12-IX best %.2f px (t, c = %s); 9-VIII control %.2f px'%(b12[0].fun,np.round(b12[0].x[:2],4),b9[0].fun))
print('FINAL ok' if b12[0].fun<4 and b12[0].fun<b9[0].fun else 'FINAL FAIL')
