"""Part VII (28 Dec 2026): one three-view fitter for all of Goldberg's figures (DICTO: one connected study, every method that worked).
Goldberg draws a top view, a front view below it and a side view beside the front, from paper models. Model of the drawing, from the
fits that worked (12-VII-0, 12-VI): top orthographic (free rotation, scale s); front = the top view tilted about its horizontal image
axis by e (seen from above), same x as the top (connector line), same scale; side = the front turned about its vertical image axis by
psi, same y as the front (connector line). Hidden-line removal (hidden edges drawn too when the figure dashes them). Score: mean
symmetric distance (px) between drawn dark pixels and model edges, over the whole panel; coarse search on a half-size image, then
Powell refinement at full size. Use: fit(panel, make, p0, bounds, starts) with make(p) -> corner array."""
import numpy as np, itertools
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt
from scipy.spatial import ConvexHull
def facelist(P):
    h=ConvexHull(P); F={}
    for e,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(e,7)),set()).update(s)
    return [(np.array(k[:3]),sorted(v)) for k,v in F.items()]
def rotm(a,b,g):
    ca,sa,cb,sb,cg,sg=np.cos(a),np.sin(a),np.cos(b),np.sin(b),np.cos(g),np.sin(g)
    M=np.array([[cg,-sg,0],[sg,cg,0],[0,0,1]])@np.array([[cb,0,sb],[0,1,0],[-sb,0,cb]])@np.array([[ca,-sa,0],[sa,ca,0],[0,0,1]]); return M
def views(R,e,psi):
    x,y,z=R
    F=np.array([x, np.sin(e)*y+np.cos(e)*z, -np.cos(e)*y+np.sin(e)*z])   # FIX 28 Dec: depth row = x cross (image down), det +1 (was -1: front and side were seen from behind, mirror visibility)
    S=np.array([np.cos(psi)*F[0]+np.sin(psi)*F[2], F[1], -np.sin(psi)*F[0]+np.cos(psi)*F[2]])
    return F,S
def draw(dr,P,FL,R,s,t2,hidden,w):
    A=s*R[:2]; seen=set()
    for n,f in FL:
        vis=n@R[2]<-1e-9          # viewer looks along +R[2]; a face is seen when its outer normal points back
        if not (vis or hidden): continue
        Q=P[f]; cq=Q.mean(0); ex=Q-cq; o=np.argsort(np.arctan2(ex@R[1],ex@R[0])); idx=[f[i] for i in o]
        for i in range(len(idx)):
            e=tuple(sorted((idx[i],idx[(i+1)%len(idx)])))
            if e in seen: continue
            seen.add(e); dr.line([tuple(A@P[e[0]]+t2),tuple(A@P[e[1]]+t2)],fill=255,width=w)
class Panel:
    def __init__(self,img_bool,hidden=False,which=('top','front','side')):
        self.D=img_bool; self.dt=edt(~img_bool); self.hidden=hidden; self.which=which
        h=img_bool[::2,::2] | img_bool[1::2,1::2][:img_bool[::2,::2].shape[0],:img_bool[::2,::2].shape[1]]
        self.Dh=h; self.dth=edt(~h)
    def raster(self,P,x,half=False):
        ang,e,psi,s,tx,ty,fy,sx=x[0:3],x[3],x[4],x[5],x[6],x[7],x[8],x[9]
        k=0.5 if half else 1.0; D=self.Dh if half else self.D
        R=rotm(*ang); F,S=views(R,e,psi); FL=facelist(P)
        im=Image.new('L',(D.shape[1],D.shape[0]),0); dr=ImageDraw.Draw(im); w=1 if half else 2
        if 'top' in self.which: draw(dr,P,FL,R,s*k,np.array([tx,ty])*k,self.hidden,w)
        if 'front' in self.which: draw(dr,P,FL,F,s*k,np.array([tx,fy])*k,self.hidden,w)
        if 'side' in self.which: draw(dr,P,FL,S,s*k,np.array([sx,fy])*k,self.hidden,w)
        return np.array(im)>0
    def score(self,P,x,half=False):
        Rr=self.raster(P,x,half); D,dt=(self.Dh,self.dth) if half else (self.D,self.dt)
        if Rr.sum()<30: return 1e3
        return 0.5*(dt[Rr].mean()+edt(~Rr)[D].mean())
def fit(panel,make,pstarts,xstarts,pbounds,keep=6,maxiter=6000,log=print):
    out=[]
    for p in pstarts:
        try: P=make(p)
        except Exception: continue
        for x in xstarts: out.append((panel.score(P,x,half=True),tuple(p),tuple(x)))
    out.sort(key=lambda z:z[0]); best=None; npar=len(pstarts[0])
    for sc0,p,x in out[:keep]:
        def f(y):
            if any(not (lo<v<hi) for v,(lo,hi) in zip(y[:npar],pbounds)): return 1e3
            try: P=make(tuple(y[:npar]))
            except Exception: return 1e3
            return panel.score(P,y[npar:])
        o=minimize(f,np.r_[p,x],method='Powell',options=dict(maxiter=maxiter,xtol=1e-3,ftol=1e-4))
        log('  start %.2f (half size) -> %.2f px, params %s, tilt %.3f, turn %.3f'%(sc0,o.fun,np.round(o.x[:npar],4),o.x[npar+3],o.x[npar+4]))
        if best is None or o.fun<best.fun: best=o
    return best,npar
def overlay(panel,P,x,path):
    Rr=panel.raster(P,x); im=np.stack([~panel.D*255]*3,-1).astype(np.uint8); im[Rr]=[220,40,40]; Image.fromarray(im).save(path)
