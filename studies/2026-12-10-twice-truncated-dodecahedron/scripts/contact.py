import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
p=(1+5**.5)/2
V=[np.array(v,float) for v in itertools.product((-1,1),repeat=3)]
for a in (-1,1):
    for b in (-1,1): V+=[np.array(v,float) for v in ((0,a/p,b*p),(a/p,b*p,0),(b*p,0,a/p))]
V=np.array(V); eqD=np.unique(np.round(ConvexHull(V).equations,12),axis=0)
def roofH(i,s):
    e=np.zeros(4); e[i]=-s; e[3]=1.0; return np.vstack([eqD,e])
def folded(i,s):   # roof on face s of axis i, reflected in the plane x_i = s
    H=roofH(i,s).copy(); M=np.ones(3); M[i]=-1
    n=H[:,:3]*M; d=H[:,3].copy()
    # reflection x -> x M + t with t_i = 2 s ; plane n.x + d <= 0 becomes (nM).y + d - (nM).t <= 0
    t=np.zeros(3); t[i]=2*s; d=d - (n@t)
    return np.hstack([n,d[:,None]])
def common(H1,H2,eps):
    H=np.vstack([H1,H2]).copy(); H[:,3]-=eps*np.linalg.norm(H[:,:3],axis=1)      # grow both by eps
    A=np.hstack([H[:,:3],np.linalg.norm(H[:,:3],axis=1)[:,None]]); r=linprog([0,0,0,-1],A_ub=A,b_ub=-H[:,3],bounds=[(None,None)]*3+[(0,None)])
    if not r.success or r.x[3]<1e-12: return None
    P=HalfspaceIntersection(H,r.x[:3]).intersections; P=P-P.mean(0); s=np.linalg.svd(P,compute_uv=False); return s
for eps in (1e-3,1e-5):
    s=common(folded(1,1),folded(2,1),eps)
    print(f"grow {eps}: common part of the +y and +z folded roofs, spread along its three main directions:", None if s is None else np.round(s,6))
s=common(folded(0,1),folded(1,1),1e-5); print("control pair +x,+y:", None if s is None else np.round(s,6))
s=common(folded(1,1),folded(1,-1),1e-5); print("control opposite +y,-y:", None if s is None else np.round(s,6))
# DICTO: "maybe because I turned them 90 degrees". Turn each folded-in roof 90° about its face normal (through the face centre).
def turned(i,s):
    H=folded(i,s).copy(); j,k=[a for a in range(3) if a!=i]
    R=np.eye(3); R[[j,j,k,k],[j,k,j,k]]=[0,-1,1,0]          # 90° about axis i (face centre lies on axis i)
    n=H[:,:3]@R.T; return np.hstack([n,H[:,3:4]])           # planes rotate with the solid (rotation fixes the axis through the centre)
def overlap(H1,H2):
    H=np.vstack([H1,H2]); A=np.hstack([H[:,:3],np.linalg.norm(H[:,:3],axis=1)[:,None]])
    r=linprog([0,0,0,-1],A_ub=A,b_ub=-H[:,3],bounds=[(None,None)]*3+[(0,None)])
    if not r.success or r.x[3]<1e-12: return 0.0
    return ConvexHull(HalfspaceIntersection(H,r.x[:3]).intersections).volume
print("turned +y with turned +z: overlap volume", round(overlap(turned(1,1),turned(2,1)),6), "; common part when grown:", None if common(turned(1,1),turned(2,1),1e-5) is None else np.round(common(turned(1,1),turned(2,1),1e-5),6))
print("turned +y with plain +z:  overlap volume", round(overlap(turned(1,1),folded(2,1)),6), "; common part when grown:", None if common(turned(1,1),folded(2,1),1e-5) is None else np.round(common(turned(1,1),folded(2,1),1e-5),6))
print("plain +y with plain +z:   overlap volume", round(overlap(folded(1,1),folded(2,1)),6))
# DICTO: "four can all be turned in but six can't". All pairs among six folded-in roofs, all turned alike / all plain.
keys = [(i, s) for i in range(3) for s in (1, -1)]
for label, mk in (("all six turned 90°", turned), ("all six plain", folded)):
    worst = max(((overlap(mk(*a), mk(*b)), a, b) for a, b in itertools.combinations(keys, 2)), key=lambda t: t[0])
    bad = [(a, b, round(overlap(mk(*a), mk(*b)), 6)) for a, b in itertools.combinations(keys, 2) if overlap(mk(*a), mk(*b)) > 1e-9]
    print(f"{label}: pairs that cross (overlap > 0): {bad if bad else 'none'}")
# four in on ±y, ±z, all turned
four = [(1, 1), (1, -1), (2, 1), (2, -1)]
print("four turned (±y, ±z): crossing pairs:", [(a, b) for a, b in itertools.combinations(four, 2) if overlap(turned(*a), turned(*b)) > 1e-9] or "none")
# DICTO: "with a central band all turned the same way there are shallower walls already created at the two ends that any
# direction will cross". All 64 combinations of plain / turned for the six folded-in roofs: which have no crossing pair?
def ridge_dir(k, t):                 # ridge axis of the roof over face k: plain (k+1) mod 3, turned (k+2) mod 3
    return "xyz"[(k + 1) % 3] if not t else "xyz"[(k + 2) % 3]
good = []
for bits in itertools.product((0, 1), repeat=6):
    T = dict(zip(keys, bits)); mk = lambda a: turned(*a) if T[a] else folded(*a)
    cross = [(a, b) for a, b in itertools.combinations(keys, 2) if overlap(mk(a), mk(b)) > 1e-9]
    if not cross: good.append(bits)
print("combinations with no crossing:", len(good), "of 64")
for g in good:
    print("   ", ", ".join(f"{'+-'[s < 0]}{'xyz'[i]}: ridge along {ridge_dir(i, t)}" for (i, s), t in zip(keys, g)))
# the band (±y, ±z) with all four ridges along the band axis x: y turned, z plain
T = {(1, 1): 1, (1, -1): 1, (2, 1): 0, (2, -1): 0}; mk = lambda a: turned(*a) if T[a] else folded(*a)
print("band with all four ridges along x (y turned, z plain): crossing pairs:", [(a, b) for a, b in itertools.combinations(list(T), 2) if overlap(mk(a), mk(b)) > 1e-9] or "none")
