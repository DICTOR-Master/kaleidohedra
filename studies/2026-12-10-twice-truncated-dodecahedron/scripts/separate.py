# DICTO 10 Dec: "it isn't zero space, it is overlap". Exact test, no tolerance: two convex hollows do not overlap iff some plane
# has one on each side. For every pair among six folded-in roofs, try every face plane of either hollow; check all corners of
# the other exactly (sympy, Q(√5)). Band = ±y, ±z folded as on the dodecahedron (cycle 2: y-ridges along x, z-ridges along y);
# ends ±x folded two ways: ridges along z (completes the dodecahedral cycle) or along y (the other direction). With Claude (Anthropic).
import sympy as sp, itertools
r5=sp.sqrt(5); p=(1+r5)/2; q=1/p
def roof(k,s,ridge):                                   # corners of the roof over face x_k = s, ridge along axis `ridge`
    i=[a for a in range(3) if a!=k]; other=[a for a in i if a!=ridge][0]
    pts=[]
    for a in (1,-1):
        for b in (1,-1):
            v=[0,0,0]; v[k]=s; v[i[0]]=a; v[i[1]]=b; pts.append(sp.Matrix(v))
    for c in (1,-1):                                   # ridge ends: x_k = s(1+1/φ) = sφ, ridge coordinate ±1/φ, other 0
        v=[0,0,0]; v[k]=s*p; v[ridge]=c*q; v[other]=0; pts.append(sp.Matrix(v))
    return pts
def fold(P,k,s): return [sp.Matrix([2*s-x if t==k else x for t,x in enumerate(v)]) for v in P]
def faces(P):                                          # all planes through 3 corners with every corner on one side
    out=[]
    for a,b,c in itertools.combinations(range(len(P)),3):
        n=(P[b]-P[a]).cross(P[c]-P[a])
        if n==sp.zeros(3,1): continue
        d=[sp.simplify(n.dot(v-P[a])) for v in P]
        if all(sp.N(x)<=1e-12 for x in d): out.append((n,P[a]))
        elif all(sp.N(x)>=-1e-12 for x in d): out.append((-n,P[a]))
    return out
def separated(A,B):
    for X,Y in ((A,B),(B,A)):
        for n,o in faces(X):
            vals=[sp.nsimplify(sp.simplify(n.dot(v-o))) for v in Y]
            if all(sp.simplify(v)>=0 for v in vals):            # exact: every corner of Y on the outer side (≥ 0)
                return True, ("touch" if any(v==0 for v in vals) else "gap")
    return False, None
band={(1,1):0,(1,-1):0,(2,1):1,(2,-1):1}               # ridge axes: y-faces along x (0), z-faces along y (1)
for label,xr in (("ends' ridges along z (dodecahedral cycle)",2),("ends' ridges along y (the other way)",1)):
    R=dict(band); R[(0,1)]=xr; R[(0,-1)]=xr
    H={f:fold(roof(f[0],f[1],R[f]),f[0],f[1]) for f in R}
    res={}
    for a,b in itertools.combinations(H,2):
        ok,how=separated(H[a],H[b]); res[(a,b)]="OVERLAP" if not ok else how
    over=[k for k,v in res.items() if v=="OVERLAP"]; touch=[k for k,v in res.items() if v=="touch"]
    print(f"{label}: pairs overlapping: {len(over)} {over}; touching: {len(touch)}; apart: {sum(v=='gap' for v in res.values())}")
