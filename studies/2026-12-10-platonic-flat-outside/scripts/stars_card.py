exec(open("flat.py").read().split("O=np.zeros(3); report={}")[0])
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
O=np.zeros(3); Lt=np.array([0.4,0.5,0.75]); Lt/=np.linalg.norm(Lt)
COL={"dodecahedron":"#8a5cc8","icosahedron":"#3f78c8","cube":"#4a9a4a","tetrahedron":"#c8463c","octahedron":"#d8b83a"}
def polys(P):
    h=ConvexHull(P); F={}
    for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,9)),set()).update(s)
    out=[]
    for key,vs in F.items():
        n=np.array(key[:3]); vs=list(vs); c=P[vs].mean(0); u=P[vs[0]]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
        vs.sort(key=lambda i: np.arctan2((P[i]-c)@w,(P[i]-c)@u)); out.append((n,P[vs]))
    return out
def sh(c,n): k=0.45+0.55*max(0,n@Lt); c=np.array(matplotlib.colors.to_rgb(c)); return tuple(np.clip(c*k,0,1))
items=[]
for name in ("dodecahedron","icosahedron","cube","tetrahedron","octahedron"):
    V=solid(name); TT,_=tets(V); corners={}
    for T in TT:
        tet=np.array([O,*T])
        for X in T: corners.setdefault(tuple(np.round(X,9)),[]).append(np.array([X+(Y-X)/3 for Y in tet]))
    kinds={}
    for X,cs in corners.items():
        P=np.unique(np.round(np.vstack(cs),12),axis=0); kinds.setdefault(sig(ConvexHull(P).points[ConvexHull(P).vertices]),[]).append((np.array(X),cs))
    for k,lst in kinds.items():
        X,cs=lst[0]; Rv=np.linalg.norm(V,axis=1).max()
        where="corner" if any(np.allclose(X,v) for v in V) else "face centre"
        items.append((name,where,len(lst),cs,X))
VERD={"tetrahedron":"not convex; edge 70.53° = arccos 1/3: not made of heptahedra",
      "octahedron":"edges 54.74°, 109.47°: not made of heptahedra",
      "icosahedron":"edges 69.09°, 138.19°: not made of heptahedra",
      "dodecahedron":"edges 58.28°/116.57°: not made of heptahedra",
      "cube":"angles 45°, 90°, 120° (all rational): moot, the cube divides into cubes"}
fig=plt.figure(figsize=(21,7.6),facecolor="white")
n=len(items)
for j,(name,where,cnt,cs,X) in enumerate(items):
    ax=fig.add_axes([j/n,0.24,1/n,0.66],projection="3d"); ax.set_box_aspect((1,1,1)); ax.axis("off")
    d=-X/np.linalg.norm(X); el=np.degrees(np.arcsin(d[2])); az=np.degrees(np.arctan2(d[1],d[0]))
    ax.view_init(elev=el+25,azim=az+30)
    P=[];C=[]; allp=np.vstack(cs); c0=allp.mean(0); r=np.linalg.norm(allp-c0,axis=1).max()
    for k,cc in enumerate(cs):
        for nrm,poly in polys(cc): P.append(poly); C.append(sh(COL[name] if k%2==0 else "#f0e6c8",nrm))
    ax.add_collection3d(Poly3DCollection(P,facecolors=C,edgecolors="#2a221a",linewidths=0.6))
    for f,i in ((ax.set_xlim,0),(ax.set_ylim,1),(ax.set_zlim,2)): f(c0[i]-r,c0[i]+r)
    fig.text(j/n+0.5/n,0.93,f"{name}",ha="center",fontsize=13,fontweight="bold",color="#222")
    fig.text(j/n+0.5/n,0.895,f"{where} star ×{cnt}",ha="center",fontsize=11.5,color="#444")
    fig.text(j/n+0.5/n,0.17,f"{len(cs)} cut corners",ha="center",fontsize=11,color="#555")
for j,name in enumerate(["dodecahedron","icosahedron","cube","tetrahedron","octahedron"]):
    pass
fig.text(0.5,0.095,"The pit stars of the five #126 Platonic bodies, each drawn from its cut corners (alternate corners in the solid's colour and cream).",ha="center",fontsize=12,color="#333")
fig.text(0.5,0.055,"Every DICTO heptahedron has Dehn invariant 0. A star with an edge at an irrational multiple of π has Dehn invariant ≠ 0, so it is not a union of heptahedra:",ha="center",fontsize=11,color="#555")
fig.text(0.5,0.025,"tetrahedron (70.53°), octahedron (54.74°), icosahedron (69.09°), dodecahedron (58.28°). The cube's stars (45°, 90°, 120°) are not excluded, and need not be: the cube divides into cubes.",ha="center",fontsize=11,color="#555")
fig.text(0.997,0.003,"DICTO · dictospheres.com",ha="right",fontsize=9,color="#888")
fig.savefig("stars_card.png",dpi=120); print(n,"star kinds drawn")
