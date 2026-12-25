# DICTO 25 Dec: "build the real piece, put it into the position of the top view and then shear it to match the other top
# views; the body should follow". Chamfer fit of the open-sided 13-I cell's top view (all upright copies of the p4g tiling)
# to the unhatched ink of Goldberg's Fig. 6, over the apex angle, a = hp/t, b = tau/t and a full affine map of the plane
# (shear and stretch included). The fitted affine map, extended to 3D, carries the body.
import numpy as np, math, json, sys
from scipy.ndimage import distance_transform_edt, uniform_filter, label, binary_dilation
from scipy.optimize import differential_evolution, minimize
from skimage.io import imread
from skimage.morphology import disk
sys.argv=[sys.argv[0],'133.5','none']+sys.argv[1:]
import fill13 as F
import topview as T
a=imread('raw-000.png'); x0,y0,x1,y1=355,1609,1555,2441; a=a[y0:y1,x0:x1]
ink=~a if a.dtype==bool else (a<128 if a.ndim==2 else a[...,0]<128)
dens=uniform_filter(ink.astype(float),31); hm=dens>0.12; lb,nn=label(hm); sz=np.bincount(lb.ravel()); keep=np.zeros_like(sz,bool); keep[1:]=sz[1:]>20000
hatch=binary_dilation(keep[lb],disk(6)); line=ink&~hatch
DT=distance_transform_edt(~line)
J=np.array(json.load(open('junctions.json'))['fig6']['junctions'])
def model_segments(al,aa,bb):
    P,V,H=T.cellV(al,aa,bb); E=T.top_edges(V,H)
    # copies: upright tiles of the p4g tiling at apex al
    F.P[:]=F.pent(al) if False else F.P
    return P,V,E
def tiles_upright(al,R=4.5):
    P=F.pent(al); tiles=[]; todo=[P]; seen={F.key(P)}
    while todo:
        Tt=todo.pop(); C,B,A,E,D=Tt
        for N in [F.refl(Tt,A,E)]+[F.rot(Tt,B,s*math.pi/2) for s in (1,-1)]+[F.rot(Tt,D,s*math.pi/2) for s in (1,-1)]:
            k=F.key(N)
            if k in seen or np.linalg.norm(N.mean(0))>R: continue
            seen.add(k); todo.append(N)
        X=np.c_[P,np.ones(5)]; S=np.linalg.lstsq(X,Tt,rcond=None)[0]; M=S[:2].T; c=S[2]
        if abs((M@[0,1.0])[1])>0.5: tiles.append((M,c))
    return tiles
CACHE={}
def pts(al,aa,bb):
    k=(round(al,3),round(aa,4),round(bb,4))
    if k in CACHE: return CACHE[k]
    P,V,E=model_segments(al,aa,bb); out=[]
    for M,c in tiles_upright(al):
        for i,j in E:
            p=M@V[i,:2]+c; q=M@V[j,:2]+c
            for s in np.linspace(0,1,12): out.append(p+(q-p)*s)
    out=np.array(out); CACHE[k]=out; return out
def score(x):
    al,aa,bb,s,sh,st,rot,tx,ty=x
    try: Q=pts(al,aa,bb)
    except Exception: return 1e3
    c,sn=math.cos(rot),math.sin(rot)
    A=s*np.array([[c,-sn],[sn,c]])@np.array([[1,sh],[0,st]])@np.diag([1,-1])
    X=Q@A.T+[tx,ty]
    ins=(X[:,0]>=0)&(X[:,0]<DT.shape[1]-1)&(X[:,1]>=0)&(X[:,1]<DT.shape[0]-1)
    if ins.mean()<0.3: return 1e3
    d=DT[X[ins,1].astype(int),X[ins,0].astype(int)]
    # points that land in the hatched lower layer are not upper-layer lines: count them as misses
    h=hatch[X[ins,1].astype(int),X[ins,0].astype(int)]
    d=np.where(h,12.0,np.minimum(d,12.0))
    return float(d.mean())
def sim(y): return score([y[0],y[1],y[2],y[3],0,1,y[4],y[5],y[6]])
if __name__=='__main__':
    # start: inner apex 21 of the central upper cell; scale from step 2c (s = 151.2 px)
    P0,V0,E0=model_segments(133.5,0.26,0.312); apex_in=V0[np.argmax(V0[:,2]+(-abs(V0[:,0])*10)) ,:2]
    tx0,ty0=J[21][0]-151.2*apex_in[0], J[21][1]+151.2*apex_in[1]
    b=[(118,140),(0.02,1.2),(0.05,1.0),(120,185),(-0.3,0.3),(0.7,1.4),(-0.15,0.15),(tx0-60,tx0+60),(ty0-60,ty0+60)]
    print('start',score([133.5,0.26,0.312,151.2,0,1,0,tx0,ty0]),flush=True)
    best=None
    for seed in range(3):
        r=differential_evolution(score,b,seed=seed,maxiter=150,popsize=20,tol=1e-10,polish=False,workers=12,updating="deferred")
        r2=minimize(score,r.x,method='Nelder-Mead',options=dict(maxiter=3000,xatol=1e-5,fatol=1e-6))
        print(json.dumps(dict(seed=seed,score=round(r2.fun,3),x=[round(v,4) for v in r2.x])),flush=True)
        if best is None or r2.fun<best[0]: best=(r2.fun,r2.x)
    # also: similarity only (no shear, no stretch), for comparison
    r=differential_evolution(sim,[b[i] for i in (0,1,2,3,6,7,8)],seed=7,maxiter=150,popsize=20,polish=False,workers=12,updating="deferred")
    print(json.dumps(dict(similarity_only=round(r.fun,3),x=[round(v,4) for v in r.x])),flush=True)
    json.dump(dict(best=list(map(float,best[1])),score=float(best[0])),open('fit_tv.json','w'))
