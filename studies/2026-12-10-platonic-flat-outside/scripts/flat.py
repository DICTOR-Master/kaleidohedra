# Version 2 of DICTO's #126 Platonic bodies (DICTO 10 Dec 2026: "yes build version 2 for all five"): fill every pit with its
# corner star so the outside is the solid itself. #126 cut: tetrahedra (O, triangle) for T, O, I; (O, face centre, edge ends) for C, D;
# keep O, cut the three outer corners at a third. The star at an outer point X = union of the cut corners X + (T - X)/3 over the
# tetrahedra T at X. Checks: each star convex; heptahedra + stars = the solid (volume, remainder < 1e-12); star kinds (congruence);
# dihedral angles of each star, rational multiples of pi or not (Dehn: a star with an irrational-angle edge family is no union of heptahedra
# unless the irrational parts cancel; reported, the exact Dehn sum is the next step).
import itertools, json, numpy as np
from scipy.spatial import ConvexHull
p=(1+5**.5)/2
def solid(name):
    if name=="tetrahedron": V=[(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]
    if name=="octahedron": V=[(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
    if name=="cube": V=list(itertools.product((-1,1),repeat=3))
    if name=="icosahedron":
        V=[]
        for a in (1,-1):
            for b in (1,-1): V+=[(0,a,b*p),(a,b*p,0),(b*p,0,a)]
    if name=="dodecahedron":
        q=1/p; V=list(itertools.product((-1,1),repeat=3))
        for a in (1,-1):
            for b in (1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
    return np.array(V,float)
def tets(V):
    h=ConvexHull(V); F={}
    for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,9)),set()).update(s)
    out=[]
    for key,vs in F.items():
        n=np.array(key[:3]); vs=list(vs); C=V[vs].mean(0); u=V[vs[0]]-C; u/=np.linalg.norm(u); w=np.cross(n,u)
        vs.sort(key=lambda i: np.arctan2((V[i]-C)@w,(V[i]-C)@u))
        if len(vs)==3: out.append((V[vs[0]],V[vs[1]],V[vs[2]]))
        else:
            for a,b in zip(vs,vs[1:]+vs[:1]): out.append((C,V[a],V[b]))
    return out, h.volume
def vol(T): return abs(np.linalg.det(np.array([T[1]-T[0],T[2]-T[0],T[3]-T[0]])))/6
def sig(P): return tuple(sorted(np.round([np.linalg.norm(a-b) for a,b in itertools.combinations(P,2)],7)))
def dihedrals(P):
    h=ConvexHull(P); F={}
    for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,9)),(eq[:3],set()))[1].update(s)
    fl=list(F.values()); angs=set()
    for (n1,s1),(n2,s2) in itertools.combinations(fl,2):
        if len(s1&s2)>=2:
            ang=np.degrees(np.pi-np.arccos(np.clip(n1@n2,-1,1))); angs.add(round(ang,6))
    return sorted(angs)
def rational_pi(deg):  # angle/180 = small rational?
    from fractions import Fraction
    f=Fraction(deg/180).limit_denominator(120); return abs(float(f)*180-deg)<1e-6
O=np.zeros(3); report={}
for name in ("tetrahedron","octahedron","cube","icosahedron","dodecahedron"):
    V=solid(name); TT,vsol=tets(V)
    hep=0.0; corners={}
    for T in TT:
        tet=np.array([O,*T]); hep+=vol(tet)
        for X in T:
            cut=np.array([X+(Y-X)/3 for Y in tet]); hep-=vol(cut)
            corners.setdefault(tuple(np.round(X,9)),[]).append(cut)
    stars=[]; ok_convex=True
    for X,cs in corners.items():
        P=np.unique(np.round(np.vstack(cs),12),axis=0); h=ConvexHull(P); v=sum(vol(c) for c in cs)
        if abs(h.volume-v)>1e-9: ok_convex=False
        stars.append(P[h.vertices])
    vstar=sum(vol(c) for cs in corners.values() for c in cs)          # stars = unions of disjoint cut corners (a star may be non-convex)
    kinds={}
    for s in stars: kinds.setdefault(sig(s),[]).append(s)
    kinfo=[]
    for k,ss in kinds.items():
        s=ss[0]; h=ConvexHull(s); F={}
        for eq,sm in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,9)),set()).update(sm)
        angs=dihedrals(s); irr=[a for a in angs if not rational_pi(a)]
        kinfo.append({"count":len(ss),"corners":len(s),"faces":len(F),"dihedrals_deg":angs,"irrational_multiples_of_pi":irr})
    report[name]={"heptahedra":len(TT),"stars":len(stars),"star_kinds":len(kinds),"stars_convex":ok_convex,
                  "volume_check":abs(hep+vstar-vsol),"kinds":kinfo}
    print(f"{name}: {len(TT)} heptahedra + {len(stars)} stars ({len(kinds)} kinds), stars convex {ok_convex}, heptahedra+stars-solid = {hep+vstar-vsol:.2e}")
    for ki in kinfo: print(f"   star kind x{ki['count']}: {ki['corners']} corners, {ki['faces']} faces; dihedral angles {ki['dihedrals_deg']}; not rational multiples of pi: {ki['irrational_multiples_of_pi']}")
json.dump(report,open("flat.json","w"),indent=1)
ok=all(r["volume_check"]<1e-9 for r in report.values()) and all(report[n]["stars_convex"] for n in ("octahedron","cube","icosahedron","dodecahedron")) and not report["tetrahedron"]["stars_convex"]
# expected: the tetrahedron's star is NOT convex (a small tetrahedron with a notch); the other four stars are convex
# control: a heptahedron count check (#126: T 4, O 8, C 24, I 20, D 60)
ok=ok and [report[n]["heptahedra"] for n in ("tetrahedron","octahedron","cube","icosahedron","dodecahedron")]==[4,8,24,20,60]
print("FINAL ok" if ok else "FINAL FAIL")
