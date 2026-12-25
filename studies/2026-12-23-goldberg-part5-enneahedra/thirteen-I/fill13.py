# Fill test for the own-planes 13-I cell with DICTO's shear (25 Dec 2026).
# Cell: lateral planes over base AE and its neighbours BA, ED; roof planes (slope t, rising inward) through the four cut
# edges at heights +-hp; truncations |z| <= hp+tau.  Copies: the 4 p4g tile classes (2D isometry of P, vertical axis),
# each at its own height Z_i, plus the sheared 3D lattice (a1,z1),(a2,z2),(v,H).  H fixed by volume: vol = area(P)*H.
# Tiling <=> no two copies overlap (density is then exact).  Objective = sum of overlap depths (LP), 0 at a tiling.
import numpy as np, math, itertools, sys, json, time
from scipy.spatial import HalfspaceIntersection, ConvexHull
from scipy.optimize import linprog, differential_evolution
AL=float(sys.argv[1]) if len(sys.argv)>1 else 133.5
MODE=sys.argv[2] if len(sys.argv)>2 else 'run'
def pent(al):
    a=math.radians(al)/2; C=np.array([0,0.]); B=np.array([math.sin(a),-math.cos(a)]); D=B*[-1,1]
    u=B-C; A=B+np.array([u[1],-u[0]]); E=A*[-1,1]; return np.array([C,B,A,E,D])
def rot(p,c,ang):
    R=np.array([[math.cos(ang),-math.sin(ang)],[math.sin(ang),math.cos(ang)]]); return (p-c)@R.T+c
def refl(p,a,b):
    d=(b-a)/np.linalg.norm(b-a); q=p-a; return a+2*np.outer(q@d,d)-q
def key(T): return tuple(sorted(tuple(np.round(v,5)) for v in T))
P=pent(AL); AREA=0.5*abs(sum(P[i,0]*P[(i+1)%5,1]-P[(i+1)%5,0]*P[i,1] for i in range(5)))
def tiling(R=7.0):
    tiles={key(P):P}; todo=[P]
    while todo:
        T=todo.pop(); C,B,A,E,D=T
        for N in [refl(T,A,E)]+[rot(T,B,s*math.pi/2) for s in (1,-1)]+[rot(T,D,s*math.pi/2) for s in (1,-1)]:
            k=key(N)
            if k in tiles or np.linalg.norm(N.mean(0))>R: continue
            tiles[k]=N; todo.append(N)
    return list(tiles.values())
def iso(T):   # x -> M x + c mapping P onto T label by label
    X=np.c_[P,np.ones(5)]; S=np.linalg.lstsq(X,T,rcond=None)[0]; M=S[:2].T; c=S[2]; return M,c
TILES=tiling(); ISOS=[iso(T) for T in TILES]
# lattice: translations between same-orientation tiles
trans=[]
for (M,c) in ISOS:
    if np.allclose(M,np.eye(2),atol=1e-6) and np.linalg.norm(c)>1e-6: trans.append(c)
trans.sort(key=np.linalg.norm); a1=trans[0]
a2=next(t for t in trans if abs(a1[0]*t[1]-a1[1]*t[0])>1e-6)
LAT=np.c_[a1,a2]; LI=np.linalg.inv(LAT)
assert abs(abs(np.linalg.det(LAT))-4*AREA)<1e-6, (np.linalg.det(LAT),AREA)
reps=[]; seenM=[]
for (M,c) in ISOS:     # one tile per class mod lattice
    # P (and the cell) are mirror-symmetric, so a tile has two label isometries: classify by tile centroid
    f=LI@(M@P.mean(0)+c); f=f-np.floor(f+1e-9)
    if not any(np.allclose((f-f2+0.5)%1-0.5,0,atol=1e-6) for f2 in seenM):
        seenM.append(f); sh=LAT@(f-LI@(M@P.mean(0)+c)); reps.append((M,c+sh))
assert len(reps)==4, len(reps)
def cell_H(hp,t,tau,Lset=(1,2,3),cut=(0,1,3,4),sig=1):
    cen=P.mean(0); H=[]
    for i in range(5):
        p,q=P[i],P[(i+1)%5]; n=np.array([q[1]-p[1],-(q[0]-p[0])]); n/=np.linalg.norm(n)
        if n@cen>n@p: n=-n
        d=n@p
        if i in Lset: H.append([n[0],n[1],0,-d])
        if i in cut:
            H.append([sig*t*n[0],sig*t*n[1],1,-hp-sig*t*d]); H.append([sig*t*n[0],sig*t*n[1],-1,-hp-sig*t*d])
    H.append([0,0,1,-(hp+tau)]); H.append([0,0,-1,-(hp+tau)])
    H=np.array(H,float); H/=np.linalg.norm(H[:,:3],axis=1)[:,None]
    hs=HalfspaceIntersection(H,np.array([cen[0],cen[1],0.0])); V=hs.intersections
    hull=ConvexHull(V); return H,V,hull.volume
def move(H,M,c,zs):
    A=H[:,:2]@M.T; b=H[:,3]-A@c-H[:,2]*zs
    return np.c_[A,H[:,2],b]
def depth(H1,H2):
    A=np.r_[H1[:,:3],H2[:,:3]]; b=-np.r_[H1[:,3],H2[:,3]]
    res=linprog([0,0,0,-1],A_ub=np.c_[A,np.ones(len(A))],b_ub=b,bounds=[(None,None)]*3+[(None,1.0)],method='highs')
    return -res.fun if res.status==0 else 0.0
UPRIGHT=[abs((M@np.array([0,1.0]))[1])>0.5 for M,c in reps]
SCREW = (MODE=='screw')
def expand(x):
    if not SCREW: return x
    hp,t,tau,f1,f2,g,v1,v2=x
    gs=[0 if UPRIGHT[i] else g for i in range(4)]
    base=gs[0]; gs=[(q-base) for q in gs]
    return [hp,t,tau,f1,f2,gs[1],gs[2],gs[3],v1,v2]
def copies(x):
    x=expand(x)
    hp,t,tau,f1,f2,g1,g2,g3,v1,v2=x
    H,V,vol=cell_H(hp,t,tau); Hz=vol/AREA
    z1,z2=f1*Hz,f2*Hz; Z=[0,g1*Hz,g2*Hz,g3*Hz]; v=LAT@[v1,v2]
    rad=np.max(np.linalg.norm(V-np.r_[P.mean(0),0],axis=1))
    out=[]
    for i,(M,c) in enumerate(reps):
        for n1,n2,n3 in itertools.product(range(-3,4),range(-3,4),range(-2,3)):
            cc=M@np.zeros(2)+c+n1*a1+n2*a2+n3*v; zs=Z[i]+n1*z1+n2*z2+n3*Hz
            cen3=np.r_[M@P.mean(0)+cc - M@np.zeros(2), zs]
            out.append((i,(n1,n2,n3),M,cc,zs,cen3))
    return H,rad,Hz,out
def objective(x, detail=False):
    try: H,rad,Hz,out=copies(x)
    except Exception: return 10.0
    base=[o for o in out if o[1]==(0,0,0)]
    tot=0.0; worst=[]
    for b in base:
        Hb=move(H,b[2],b[3],b[4])
        for o in out:
            if o is b: continue
            if np.linalg.norm(o[5]-b[5])>2*rad+1e-9: continue
            d=depth(Hb,move(H,o[2],o[3],o[4]))
            if d>1e-9: tot+=d; worst.append((round(d,5),b[0],o[0],o[1]))
    # scale-free: depth relative to the cell's height; only cells with Goldberg's 13-I face list count
    hp,t,tau=expand(x)[:3]; tot=tot/(hp+tau)
    try:
        from collections import Counter
        hull=ConvexHull(HalfspaceIntersection(H,np.array([P.mean(0)[0],P.mean(0)[1],0.0])).intersections)
        planes={}
        for k,e in enumerate(np.round(hull.equations,6)): planes.setdefault(tuple(e),set()).update(hull.simplices[k])
        hv=set(hull.vertices); fl=tuple(sorted(Counter(len(q&hv) for q in planes.values()).items()))
        if (len(planes),fl)!=(13,((4,2),(5,10),(6,1))): tot+=1.0
    except Exception: tot+=1.0
    if detail: return tot, sorted(worst,reverse=True)[:10], Hz
    return tot
if MODE=='control':
    # prism control: flat roofs (t tiny), all lateral planes would be needed; use own cell with t->0 is NOT a prism
    # (two lateral planes absent), so the control is: tiny t, large hp  -> must OVERLAP (cells unbounded sideways => error)
    # and the honest prism check below
    def prism_obj(hp,zs):
        global cell_H
        old=cell_H
        cell_H=lambda a,b,c,**k: old(a,1e-9,c,Lset=(0,1,2,3,4))
        r=objective([hp,1e-9,0.0001,0,0,zs[0],zs[1],zs[2],0,0],detail=True)
        cell_H=old; return r
    print('prism, aligned (expect 0):',prism_obj(0.5,(0,0,0))[0])
    print('prism, offsets 0.3 0.5 0.7 (expect 0: columns slide freely):',prism_obj(0.5,(0.3,0.5,0.7))[0])
    def prism_shift(hp):
        global cell_H
        old=cell_H; cell_H=lambda a,b,c,**k: old(a,1e-9,c,Lset=(0,1,2,3,4))
        r=objective([hp,1e-9,0.0001,0,0,0,0,0,0.3,0.1],detail=True); cell_H=old; return r
    print('prism, layer vector shifted sideways (expect >0):',prism_shift(0.5)[0])
    sys.exit()
if __name__=='__main__':
    print('upright reps',UPRIGHT,flush=True)
    bounds=([(0.02,1.0),(0.1,10.0),(0.02,3.0)]+[(0,1)]*5) if SCREW else ([(0.05,1.0),(0.1,3.0),(0.05,1.5)]+[(0,1)]*7)
    t0=time.time()
    best=None
    for seed in range(int(sys.argv[3]) if len(sys.argv)>3 else 4):
        r=differential_evolution(objective,bounds,seed=seed,maxiter=150,popsize=20,tol=1e-12,workers=-1,updating='deferred',polish=False)
        tot,worst,Hz=objective(r.x,detail=True)
        print(json.dumps(dict(alpha=AL,seed=seed,obj=round(tot,6),x=[round(v,4) for v in r.x],Hz=round(Hz,4),worst=worst[:5],secs=round(time.time()-t0))),flush=True)
