import numpy as np, itertools, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
exec(open('roof_sector.py').read().split("vol=sum")[0])
def faces(h):
    F={}
    for sm,eq in zip(h.simplices,h.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
    out=[]
    for k,f in F.items():
        P=h.points[list(f)]; c=P.mean(0); n=np.array(k[:3]); u=P[0]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
        out.append(P[np.argsort(np.arctan2((P-c)@w,(P-c)@u))])
    return out
fig=plt.figure(figsize=(12,6),dpi=150)
for k,(el,az,title) in enumerate([(22,35,'pitted dodecahedron (60 D pieces) with the cube of O pieces'),(22,35,'one pitted roof over the cube face x = 2/3')]):
    ax=fig.add_subplot(1,2,k+1,projection='3d'); ax.set_box_aspect((1,1,1))
    if k==0:
        for P in Dp: ax.add_collection3d(Poly3DCollection(faces(ConvexHull(P)),facecolor=(0.72,0.6,0.85,0.12),edgecolor=(0.35,0.25,0.5,0.35),lw=0.3))
    c=2/3; C=np.array(list(itertools.product((-c,c),repeat=3)))
    ax.add_collection3d(Poly3DCollection(faces(ConvexHull(C)),facecolor=(0.95,0.75,0.2,0.9),edgecolor='k',lw=0.6))
    if k==1:
        for h in parts: ax.add_collection3d(Poly3DCollection(faces(h),facecolor=(0.45,0.3,0.7,0.85),edgecolor='k',lw=0.4))
    for a in (ax.set_xlim,ax.set_ylim,ax.set_zlim): a(-1.6,1.6)
    ax.view_init(el,az); ax.set_axis_off(); ax.set_title(title,fontsize=10)
fig.text(0.5,0.02,'DICTO · pitted roofs (17 Dec 2026) · with Claude Code',ha='center',fontsize=8)
plt.savefig('pitted_roof.png',bbox_inches='tight')
print('ok')
