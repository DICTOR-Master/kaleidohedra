"""12-VI and 12-VI-0 against Goldberg's Fig. 7 (27 Dec 2026; drawing first). Model (p7_vi.py): regular hexagon of circumradius 1,
even corners (90, 210, 330 deg) at height L, odd at L - d, apex L + d; bottom the mirror image (12-VI; d = L gives 12-VI-0); control
RD: bottom half-turned. Top view orthographic (rotation theta, mirror, scale s); front view = the top view tilted by an angle e about
its horizontal image axis (same x, same scale: Goldberg's front views are seen from above, 27 Dec overlay), which fixes L and d; the third view as a free parallel projection (structure only).
Score: mean symmetric distance between drawn dark pixels and the visible model edges. FINAL ok when, for each drawing, its own
model fits the top view under 3 px and beats the RD control on the front view."""
import sys, itertools, numpy as np
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt
from scipy.spatial import ConvexHull
def solid(L,d,rd=False):
    P=[]
    for k in range(6):
        a=np.radians(90+60*k); x,y=np.cos(a),np.sin(a)
        zt=L if k%2==0 else L-d; zb=-(L if (k%2==0)!=rd else L-d)
        P+=[(x,y,zt),(x,y,zb)]
    P+=[(0,0,L+d),(0,0,-(L+d))]
    return np.unique(np.round(np.array(P,float),12),axis=0)
def faces(P):
    h=ConvexHull(P); F={}
    for eq,s in zip(h.equations,h.simplices):
        k=tuple(np.round(eq,7)); F.setdefault(k,set()).update(s)
    out=[]
    for k,idx in F.items():
        idx=list(idx); n=np.array(k[:3]); Q=P[idx]; c=Q.mean(0); u=Q[0]-c; u/=np.linalg.norm(u); v=np.cross(n,u)
        order=np.argsort(np.arctan2((Q-c)@v,(Q-c)@u)); out.append((n,[idx[i] for i in order]))
    return out
def vis_edges(P,F,vd):
    E=set()
    for n,f in F:
        if n@vd>1e-9:
            for i in range(len(f)): E.add(tuple(sorted((f[i],f[(i+1)%len(f)]))))
    return E
def score(D,P,F,A,t,vd):
    H,W=D.shape; im=Image.new('L',(W,H),0); dr=ImageDraw.Draw(im)
    for i,j in vis_edges(P,F,vd): dr.line([tuple(A@P[i]+t),tuple(A@P[j]+t)],fill=255,width=2)
    R=np.array(im)>0
    if R.sum()<20: return 1e3
    return 0.5*(edt(~D)[R].mean()+edt(~R)[D].mean())
def run(fname,boxes,kind):
    img=np.array(Image.open(fname).convert('L'))<128
    crop=lambda b: img[b[2]:b[3],b[0]:b[1]]
    DT,DF,DP=[crop(b) for b in boxes]
    res={}
    for model in ([kind,'RD control']):
        best=None
        for L0,d0 in ((0.8,0.5),(1.2,0.9)):
            def build(L,d): 
                if model=='12-VI-0': d=L
                return solid(L,d,rd=(model=='RD control'))
            # top view: A = s*Rot(theta)*diag(1,mir)*[[1,0,0],[0,-1,0]], viewer at +z
            def topA(x): s,th,mir=x[0],x[1],x[2]; R=np.array([[np.cos(th),-np.sin(th)],[np.sin(th),np.cos(th)]]); return s*R@np.array([[1,0,0],[0,-mir,0]])
            P0=build(L0,d0); F0=faces(P0)
            bt=None
            for th in np.linspace(0,np.pi/3,4,endpoint=False):
                for mir in (1,-1):
                    s0=DT.shape[1]/2.0
                    f=lambda x: score(DT,P0,F0,topA([x[0],x[1],mir]),x[2:4],np.array([0,0,1.0]))
                    o=minimize(f,[s0,th,DT.shape[1]/2,DT.shape[0]/2],method='Powell',options=dict(xtol=1e-3,ftol=1e-5,maxiter=6000))
                    if bt is None or o.fun<bt[0]: bt=(o.fun,o.x,mir)
            s,th,mir=bt[1][0],bt[1][1],bt[2]
            # front view: horizontal view at azimuth phi, scale s fixed, z up (image y down)
            AT=topA([s,th,mir]); u1=AT[0]/s; u2=AT[1]/s          # top view's image axes in model space (u2 = image down)
            def frontA(e): return s*np.array([u1,np.sin(e)*u2+np.cos(e)*np.array([0,0,-1.0])])   # the top view tilted by e about its x-axis
            for phi0 in np.radians([-50,-25,-10,10,25,50]):
                for sense in (1,-1):
                    def g(x):
                        L,d=x[0],x[1]
                        if L<=0.05 or d<=0.01 or d>=L+1e-9 and model!='12-VI-0': return 1e3
                        P=build(L,d); F=faces(P); A=frontA(x[2]); vd=sense*np.cross(A[0],A[1]); vd/=np.linalg.norm(vd)
                        return score(DF,P,F,A,x[3:5],vd)
                    o=minimize(g,[L0,d0,phi0,DF.shape[1]/2,DF.shape[0]/2],method='Powell',options=dict(xtol=1e-3,ftol=1e-5,maxiter=8000))
                    if best is None or o.fun<best[0][1]: best=((bt[0],o.fun),o.x,sense,(s,th,mir),bt[1])
        (ft,ff),x,sense,(s,th,mir),xt=best
        L,d=x[0],(x[0] if model=='12-VI-0' else x[1])
        # third view: free camera with the fitted member
        P=build(L,d) if False else solid(L,d,rd=(model=='RD control')); F=faces(P); bp=None
        for th3 in np.linspace(0,2*np.pi,6,endpoint=False):
            for el in (0.3,0.6):
                for sg in (1,-1):
                    R=np.array([[np.cos(th3),np.sin(th3),0],[-np.sin(th3)*el,np.cos(th3)*el,-np.sqrt(1-el*el)]])*s
                    f3=lambda c: score(DP,P,F,c[:6].reshape(2,3),c[6:8],sg*np.cross(c[:3],c[3:6])/max(1e-9,np.linalg.norm(np.cross(c[:3],c[3:6]))))
                    c0=np.r_[R.ravel(),DP.shape[1]/2,DP.shape[0]/2]
                    if f3(c0)>40: continue
                    o=minimize(f3,c0,method='Powell',options=dict(xtol=1e-3,ftol=1e-5,maxiter=8000))
                    if bp is None or o.fun<bp[0]: bp=(o.fun,o.x,sg)
        res[model]=(ft,ff,bp[0] if bp else None,L,d,s)
        print('%s %-11s top %.2f px  front %.2f px  third view %s px   L = %.3f, d = %.3f (hexagon radius 1; s = %.1f px)'%(fname,model,ft,ff,'%.2f'%bp[0] if bp else '-',L,d,s),flush=True)
        np.save(fname+'.'+model.replace(' ','_')+'.npy',np.r_[x,sense,s,th,mir,xt,bp[1] if bp else np.zeros(8),bp[2] if bp else 0])
    own,rd=res[kind],res['RD control']
    return own[0]<3 and own[1]<rd[1]
ok=True
ok&=run('g7vi-07.png',[(25,290,8,295),(40,290,300,636),(330,600,300,636)],'12-VI')
ok&=run('g7vi0-07.png',[(28,270,58,350),(28,280,350,646),(300,590,350,646)],'12-VI-0')
print('FINAL ok' if ok else 'FINAL FAIL')
