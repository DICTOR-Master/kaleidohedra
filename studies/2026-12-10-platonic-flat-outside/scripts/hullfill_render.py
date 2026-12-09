src=open(__file__.replace("hullfill_render.py","hullfill.py")).read().split("for name in (")[0]
src=src.replace('__file__.replace("hullfill.py","flat.py")','__file__.replace("hullfill_render.py","flat.py")'); exec(src)
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
Lt=np.array([0.4,0.5,0.75]); Lt/=np.linalg.norm(Lt)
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
names=["dodecahedron","icosahedron","cube","tetrahedron","octahedron"]
NOTE={"dodecahedron":"32 pit pieces (2 kinds)","icosahedron":"12 pit pieces (1 kind)","cube":"14 pit pieces (2 kinds)","tetrahedron":"no pits: already convex","octahedron":"no pits: already convex"}
fig=plt.figure(figsize=(20,9.4),facecolor="white")
for j,name in enumerate(names):
    V=solid(name); TT,_=tets(V); heps=[]; corners={}; hv=[]
    for T in TT:
        tet=np.array([O,*T]); pts=[O]
        for X in T:
            cut=np.array([X+(Y-X)/3 for Y in tet]); pts+=[X+(Y-X)/3 for Y in tet if not np.allclose(Y,X)]
            corners.setdefault(tuple(np.round(X,9)),[]).append(cut)
        heps.append(np.array(pts)); hv+=pts
    H=ConvexHull(np.array(hv)); pits=[]
    for X,cs in corners.items():
        for c in cs:
            h=clip(c,H)
            if h is not None and h.volume>1e-12: pits.append(h.points[h.vertices])
    R=np.linalg.norm(V,axis=1).max()
    for row in (0,1):
        ax=fig.add_axes([0.08+j*0.184,0.52-row*0.44,0.184,0.42],projection="3d"); ax.set_box_aspect((1,1,1)); ax.axis("off"); ax.view_init(elev=20,azim=32)
        for f in (ax.set_xlim,ax.set_ylim,ax.set_zlim): f(-R*0.8,R*0.8)
        P=[];C=[]
        for Hh in heps:
            for n,poly in polys(Hh): P.append(poly); C.append(sh(COL[name],n))
        if row==1:
            for pp in pits:
                for n,poly in polys(pp): P.append(poly); C.append(sh("#f0e6c8",n))
        ax.add_collection3d(Poly3DCollection(P,facecolors=C,edgecolors="#2a221a",linewidths=0.3))
    fig.text(0.08+j*0.184+0.092,0.965,name,ha="center",fontsize=15,fontweight="bold",color="#222")
    fig.text(0.08+j*0.184+0.092,0.07,NOTE[name],ha="center",fontsize=11.5,color="#444")
fig.text(0.005,0.73,"DICTO heptahedra\n(pits)",fontsize=12,color="#444",va="center")
fig.text(0.005,0.29,"version 2:\npits filled to\nthe hull (cream)",fontsize=12,color="#444",va="center")
fig.text(0.5,0.025,"As for the heptahedral sphere: only the pits are filled, up to the convex hull of the heptahedra, so the outside is the hull, not the parent solid.",ha="center",fontsize=11.5,color="#555")
fig.text(0.997,0.003,"DICTO · dictospheres.com",ha="right",fontsize=9,color="#888")
fig.savefig("hullfill_card.png",dpi=120); print("ok")
