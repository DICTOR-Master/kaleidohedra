# Version 2 corrected (DICTO 10 Dec 2026: "these are smooth platonic solids though"): the sphere's fill H, not S.
# Fill only the pits up to the convex hull of the heptahedral body; outside = hull of the body (not the parent solid).
# Pit piece at X = (star at X) ∩ hull, computed per cut corner (halfspace intersection). Check: heptahedra + pit pieces = hull volume.
exec(open(__file__.replace("hullfill.py","flat.py")).read().split("O=np.zeros(3); report={}")[0])
from scipy.spatial import HalfspaceIntersection
O=np.zeros(3); res={}
def clip(P,H):  # convex polytope P (points) ∩ hull H -> points
    hp=ConvexHull(P); eqs=np.vstack([hp.equations,H.equations]); c=P.mean(0)
    # interior point: average of P shrunk toward a point inside both
    for t in np.linspace(0,1,41):
        q=c*(1-t)+t*np.zeros(3)*0
        if np.all(eqs[:,:3]@q+eqs[:,3]< -1e-9): break
    else:
        from scipy.optimize import linprog
        A=np.hstack([eqs[:,:3],np.linalg.norm(eqs[:,:3],axis=1)[:,None]]); r=linprog([0,0,0,-1],A_ub=A,b_ub=-eqs[:,3],bounds=[(None,None)]*3+[(0,None)])
        if r.x[3]<1e-10: return None
        q=r.x[:3]
    hs=HalfspaceIntersection(eqs,q); return ConvexHull(hs.intersections)
for name in ("tetrahedron","octahedron","cube","icosahedron","dodecahedron"):
    V=solid(name); TT,_=tets(V); hv=[]; hep=0; corners={}
    for T in TT:
        tet=np.array([O,*T]); hep+=vol(tet); hv.append(O)
        for X in T:
            cut=np.array([X+(Y-X)/3 for Y in tet]); hep-=vol(cut); hv+=[X+(Y-X)/3 for Y in tet if not np.allclose(Y,X)]
            corners.setdefault(tuple(np.round(X,9)),[]).append(cut)
    H=ConvexHull(np.array(hv)); pits=[]; vp=0
    for X,cs in corners.items():
        pv=0; pts=[]
        for c in cs:
            h=clip(c,H)
            if h is not None and h.volume>1e-12: pv+=h.volume; pts.append(h.points[h.vertices])
        if pv>1e-12: pits.append((X,pv,np.unique(np.round(np.vstack(pts),9),axis=0)))
        vp+=pv
    kinds={}
    for X,pv,P in pits: kinds.setdefault(round(pv,9),[]).append(P)
    nf=len({tuple(np.round(e,7)) for e in H.equations})
    res[name]=dict(heptahedra=len(TT),hull_faces=nf,hull_corners=len(H.vertices),pit_pieces=len(pits),pit_kinds=len(kinds),
                   check=abs(hep+vp-H.volume),pit_share=vp/H.volume)
    print(f"{name}: {len(TT)} heptahedra + {len(pits)} pit pieces ({len(kinds)} kinds) = hull with {len(H.vertices)} corners, {nf} faces; remainder {hep+vp-H.volume:.1e}; pits = {100*vp/H.volume:.2f}% of volume")
    for v,ps in kinds.items():
        hk=ConvexHull(ps[0]); fk=len({tuple(np.round(e,7)) for e in hk.equations}); print(f"   pit kind x{len(ps)}: {len(hk.vertices)} corners, {fk} faces, volume {v:.6f}")
json.dump(res,open("hullfill.json","w"),indent=1)
print("FINAL ok" if all(r["check"]<1e-9 for r in res.values()) else "FINAL FAIL")
