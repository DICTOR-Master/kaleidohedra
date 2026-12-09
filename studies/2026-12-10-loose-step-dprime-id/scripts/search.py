# Search for a solid closing the last loose step D' ⊂ ID of the twelve-station golden cycle (Vajrayana §2), DICTO 10 Dec 2026.
# A member S closes the step when, with common centre and axes, lam_min (least scale holding D') = lam_max (largest scale inside ID).
# Families swept: A Dancing copies (20 roof truncated triangles through the centre at angle th), B Wulff shapes |x.u5|<=1,
# |x.u3|<=b, |x.u2|<=c, C axis hulls (points on 5-, 3-, 2-fold axes at radii 1, b, c), D fixed solids. Float with refinement;
# a crossing of r = lam_max/lam_min through 1 inside a family is a closing member (to be made exact afterwards).
import json, itertools, sys, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
p=(1+5**.5)/2
S=json.load(open(sys.argv[1])); I=np.array(S['I']['float']); ID=np.array(S['ID']['float'])
hI=ConvexHull(I); fc=[]
for eq,s in zip(hI.equations,hI.simplices):
    c=I[s].mean(0)
    if not any(np.allclose(c,x) for x in fc): fc.append(c)
Dp=2*np.array(fc); assert len(Dp)==20                       # D' = (2/3)·D: the Cleo star tips
hID=ConvexHull(ID); eqID=np.array(list({tuple(np.round(e,9)):e for e in hID.equations}.values()))
def axes_of(P):
    out=[]
    for v in P:
        d=v/np.linalg.norm(v)
        if not any(abs(d@x)>1-1e-9 for x in out): out.append(d)
    return np.array(out)
u5=axes_of(I); u3=axes_of(Dp); mids=[]
for a,b in itertools.combinations(range(12),2):
    if abs(np.linalg.norm(I[a]-I[b])-min(np.linalg.norm(I[0]-I[k]) for k in range(1,12)))<1e-9: mids.append((I[a]+I[b])/2)
u2=axes_of(np.array(mids)); assert (len(u5),len(u3),len(u2))==(6,10,15)
def lam_pair(P):
    h=ConvexHull(P); E=h.equations; E=E/(-E[:,3:4])           # n.x <= 1 form
    lmin=max((E[:,:3]@v).max() for v in Dp)                    # gauge of D' corners
    V=P[h.vertices]; lmax=min(-e[3]/(V@e[:3]).max() for e in eqID)
    return lmin,lmax,h
def faces(h,P):
    F={}
    for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,6)),set()).update(s)
    k={}
    for v in F.values(): k[len(v)]=k.get(len(v),0)+1
    return dict(sorted(k.items()))
out=[]; best=[]
def report(name,P):
    lmin,lmax,h=lam_pair(P); r=lmax/lmin
    best.append((abs(r-1),name,r,len(h.vertices),faces(h,P)))
    return r
# D fixed solids
for name,key in (("O (Ogdoecontahedron)","O"),("rTI","rTI")):
    report(name,np.array(S[key]['float']))
# A Dancing copies
q=1/p; V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
    for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V); n=np.ones(3)/3**.5; H=V[np.abs(V@n-3**.5/3)<1e-6]-3**.5/3*n
def rot(ax,t):
    ax=np.array(ax,float);ax/=np.linalg.norm(ax);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
G=[np.eye(3)]; gens=[rot((0,p,1),2*np.pi/5),rot((1,1,1),2*np.pi/3)]
while True:
    add=[x for x in [a@b for a in G for b in gens] if not any(np.allclose(x,y) for y in G)]
    if not add: break
    for x in add:
        if not any(np.allclose(x,y) for y in G): G.append(x)
prev=None
for k in range(0,1200):
    th=np.radians(k*0.05)
    P=np.vstack([(g@(rot(n,th)@H.T)).T for g in G])
    r=report(f"A Dancing copies th={k*0.05:.2f}°",P)
    if prev is not None and (prev-1)*(r-1)<0: out.append(f"A CROSSING near th={k*0.05:.2f}° (r from {prev:.6f} to {r:.6f})")
    prev=r
print("A done",flush=True)
# B Wulff and C axis hulls on a grid
def wulff(b,c):
    hs=[[*u,-1] for u in u5]+[[*(-u),-1] for u in u5]+[[*u,-b] for u in u3]+[[*(-u),-b] for u in u3]+[[*u,-c] for u in u2]+[[*(-u),-c] for u in u2]
    return HalfspaceIntersection(np.array(hs),np.zeros(3)).intersections
def ahull(b,c):
    return np.vstack([u5,-u5,b*u3,-b*u3,c*u2,-c*u2])
for fam,fn,br,cr in (("B Wulff",wulff,np.linspace(0.75,1.3,111),np.linspace(0.8,1.5,141)),("C axis hull",ahull,np.linspace(0.6,1.3,141),np.linspace(0.6,1.3,141))):
    grid=np.full((len(br),len(cr)),np.nan)
    for i,b in enumerate(br):
        for j,c in enumerate(cr):
            try:
                P=fn(b,c); grid[i,j]=report(f"{fam} b={b:.4f} c={c:.4f}",P)
            except Exception: pass
    sgn=np.sign(grid-1); cnt=0
    for i in range(len(br)-1):
        for j in range(len(cr)-1):
            blk=sgn[i:i+2,j:j+2]
            if np.all(np.isfinite(blk)) and blk.max()>0 and blk.min()<0: cnt+=1
    out.append(f"{fam}: grid cells where r crosses 1 (closing members exist along a curve): {cnt}; r range {np.nanmin(grid):.4f}..{np.nanmax(grid):.4f}")
    print(fam,"done",flush=True)
best.sort(key=lambda x:x[0])
print("\n".join(out))
print("closest members (|r-1|, name, r = lam_max/lam_min, corners, faces):")
for b in best[:25]: print(f"  {b[0]:.6f}  {b[1]}  r={b[2]:.6f}  corners {b[3]}  faces {b[4]}")
# controls: the icosahedron I lies inside D' and cannot hold it at a scale inside ID (r < 1); every family ran
rI=lam_pair(I)[1]/lam_pair(I)[0]
fams_ok=sum(1 for b in best if b[1].startswith("A "))==1200 and any(b[1].startswith("B ") for b in best) and any(b[1].startswith("C ") for b in best)
print(f"control: I gives r = {rI:.4f} (must be < 1); families complete: {fams_ok}")
print("FINAL ok" if (rI < 1 and fams_ok) else "FINAL FAIL (controls)")
