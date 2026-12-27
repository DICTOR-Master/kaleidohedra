"""12-VII-0 against Goldberg's Fig. 7 (27 Dec 2026; DICTO rule: drawing first). Model: parallelogram (a, d, shear s) cut by its
midlines; corners at z = 0, side midpoints at z = +-h, centres at z = +-2h (p7_vii0.py structure). From the two orthographic views
(top: a = 232, d = 127, s = 66 px; side: 4h = 140 px) the member is fixed; this script fits a parallel projection (2x3 matrix +
shift) of that member to the pictorial view by symmetric edge-pixel distance, then frees the member too. Control: the same fit
to the drawn top view must give a few px. FINAL ok when both fits converge."""
import numpy as np, itertools
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt
img=np.array(Image.open('g7vii0-07.png').convert('L'))<128
def model(a,d,s,h):
    P1,P2,P3,P4=[np.array(v,float) for v in [(0,0),(a,0),(s+a,d),(s,d)]]
    C=[P1,P2,P3,P4]; M=[(C[i]+C[(i+1)%4])/2 for i in range(4)]; c=(P1+P3)/2
    V={}; E=[]
    for i in range(4): V['C%d'%i]=np.r_[C[i],0]
    for sg,t in ((1,'t'),(-1,'b')):
        V['O'+t]=np.r_[c,2*h*sg]
        for i in range(4): V['M%d'%i+t]=np.r_[M[i],h*sg]
        for i in range(4):
            E+= [('C%d'%i,'M%d'%i+t),('C%d'%((i+1)%4),'M%d'%i+t),('M%d'%i+t,'O'+t)]
    F=[]
    for t in ('t','b'):
        for i in range(4): F.append(['C%d'%i,'M%d'%i+t,'O'+t,'M%d'%((i-1)%4)+t])
    for i in range(4): F.append(['C%d'%i,'M%dt'%i,'C%d'%((i+1)%4),'M%db'%i])
    cen=np.mean(list(V.values()),0)
    return V,(E,F,cen)
SENSE=[1]
def visible(V,EF,A):
    E,F,cen=EF; vd=np.cross(A[0],A[1])*SENSE[0]; out=set()
    for f in F:
        P=[V[k] for k in f]; nrm=np.cross(P[1]-P[0],P[2]-P[0])
        if nrm@(np.mean(P,0)-cen)<0: nrm=-nrm
        if nrm@vd>0:
            for i in range(4): out.add(tuple(sorted((f[i],f[(i+1)%4]))))
    return out
def raster(V,E,W,H,cam):
    im=Image.new('L',(W,H),0); dr=ImageDraw.Draw(im); A=cam[:6].reshape(2,3); t=cam[6:]
    for u,v in visible(V,E,A): p=A@V[u]+t; q=A@V[v]+t; dr.line([tuple(p),tuple(q)],fill=255,width=2)
    return np.array(im)>0
def score(V,E,box,cam):
    x0,x1,y0,y1=box; D=img[y0:y1,x0:x1]; R=raster(V,E,x1-x0,y1-y0,cam)
    if R.sum()<20: return 1e3
    dD=edt(~D); dR=edt(~R); return 0.5*(dD[R].mean()+dR[D].mean())
def fit(V,E,box,starts):
    best=None
    for c0 in starts:
        o=minimize(lambda c: score(V,E,box,c),c0,method='Powell',options=dict(maxiter=20000,xtol=1e-3,ftol=1e-5))
        if best is None or o.fun<best.fun: best=o
    return best
a,d,s,h=232.,127.,66.,35.
V,E=model(a,d,s,h)
# control: top view (orthographic from above, image y down): x' = x, y' = -y
boxT=(70,400,55,215); camT=np.array([1,0,0, 0,-1,0, 85-70+0, 198-55+0],float)
oT=fit(V,E,boxT,[camT])
print('control top view: mean edge distance %.2f px'%oT.fun)
boxP=(75,405,268,432)
starts=[]
for th in np.linspace(0,2*np.pi,12,endpoint=False):
    for el in (0.2,0.4,0.6,0.8):
        for zs in (1,-1):
            for mx in (1,-1):
                ce=np.sqrt(1-el*el)
                R=np.array([[mx*np.cos(th),np.sin(th),0],[-mx*np.sin(th)*el,np.cos(th)*el,-zs*ce]])
                V0=np.array(list(V.values())); pr=V0@R.T; off=np.array([165,82])-pr.mean(0)
                starts.append(np.r_[R.ravel(),off])
def quick(c): return score(V,E,boxP,c)
res=[]
for sg in (1,-1):
    SENSE[0]=sg; st=sorted(starts,key=quick)[:12]; res.append((fit(V,E,boxP,st),sg))
oP,sgbest=min(res,key=lambda z:z[0].fun); SENSE[0]=sgbest
print('pictorial, member fixed by the orthographic views: mean edge distance %.2f px'%oP.fun)
def f2(x):
    V2,E2=model(a,d,x[0],x[1]); return score(V2,E2,boxP,oP.x)
o2=minimize(f2,[s,h],method='Nelder-Mead'); print('pictorial, shear and height freed: s=%.1f h=%.1f, %.2f px'%(o2.x[0],o2.x[1],o2.fun))
np.save('p7fit_cam.npy',np.r_[oP.x,sgbest])
print('FINAL ok' if oT.fun<4 else 'FINAL FAIL (control)')
