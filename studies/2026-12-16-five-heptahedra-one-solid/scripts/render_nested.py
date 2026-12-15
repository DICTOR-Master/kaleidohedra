import numpy as np, itertools, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
from scipy.spatial import ConvexHull
exec(open('roof_pitted.py').read().split("print(len(Dp)")[0])
phi=(1+5**.5)/2
COL={'D':(138/255,92/255,196/255),'I':(58/255,112/255,205/255),'C':(72/255,142/255,72/255),'T':(205/255,62/255,40/255),'O':(232/255,200/255,82/255)}
def hullfaces(V):
    h=ConvexHull(V); F={}
    for sm,eq in zip(h.simplices,h.equations): F.setdefault(tuple(np.round(eq,6)),set()).update(sm)
    out=[]
    for k,f in F.items():
        P=h.points[list(f)]; c=P.mean(0); n=np.array(k[:3]); u=P[0]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
        out.append((P[np.argsort(np.arctan2((P-c)@w,(P-c)@u))],n))
    return out
L=np.array([0.4,-0.5,0.75]); L/=np.linalg.norm(L)
def shade(col,n): k=0.45+0.55*max(0,n@L); return tuple(min(1,x*k+0.08) for x in col)
c=2/3
Dp2=DV*c
Cu=np.array(list(itertools.product((-c,c),repeat=3)))
Te=np.array([v for v in Cu if np.prod(np.sign(v))>0])
Oc=np.array([(a+b)/2 for a,b in itertools.combinations(Te,2)])
s=Oc[:,0].max()+Oc[:,1].max()  # octahedron |x|+|y|+|z| <= R
R=np.abs(Oc).sum(1).max()
Ic=[]
for v in [(0,1,phi),(0,-1,phi),(0,1,-phi),(0,-1,-phi)]:
    for k in range(3): Ic.append(np.roll(v,k))
Ic=np.array(Ic,float)*R/(phi**2)
SOL=[('pitted dodecahedron (60 D pieces)',None,'D'),('dodecahedron at 2/3 (pieces cut at the cap planes)',Dp2,'D'),('Euclid cube (= 2 O pieces)',Cu,'C'),('tetrahedron',Te,'T'),('octahedron',Oc,'O'),('icosahedron (the octet)',Ic,'I')]
def draw(ax,V,col,alpha=1.0,edges=True,lw=1.6):
    for P,n in hullfaces(V):
        ax.add_collection3d(Poly3DCollection([P],facecolor=shade(col,n)+(alpha,),edgecolor=(0.1,0.1,0.1,1) if edges else (0,0,0,0),lw=lw))
def wire(ax,V,col,lw=1.6):
    segs=[]
    for P,n in hullfaces(V): segs+= [[P[i],P[(i+1)%len(P)]] for i in range(len(P))]
    ax.add_collection3d(Line3DCollection(segs,colors=[tuple(x*0.75 for x in col)],lw=lw))
fig=plt.figure(figsize=(15,10),dpi=160)
for k in range(5):
    ax=fig.add_subplot(2,3,k+1,projection='3d'); ax.set_box_aspect((1,1,1))
    (to,Vo,co),(ti,Vi,ci)=SOL[k],SOL[k+1]
    draw(ax,Vi,COL[ci])
    if Vo is None:
        for P in Dp:
            for F,n in hullfaces(P): ax.add_collection3d(Poly3DCollection([F],facecolor=COL['D']+(0.07,),edgecolor=tuple(x*0.7 for x in COL['D'])+(0.55,),lw=0.6))
    else: wire(ax,Vo,COL[co],lw=1.8)
    m=1.65 if k<2 else 0.95
    for f in (ax.set_xlim,ax.set_ylim,ax.set_zlim): f(-m,m)
    ax.view_init(20,30); ax.set_axis_off(); ax.set_title(f'{ti}\ninside {to}',fontsize=9)
ax=fig.add_subplot(2,3,6,projection='3d'); ax.set_box_aspect((1,1,1))
for P in Dp:
    for F,n in hullfaces(P): ax.add_collection3d(Poly3DCollection([F],facecolor=COL['D']+(0.04,),edgecolor=tuple(x*0.7 for x in COL['D'])+(0.3,),lw=0.4))
for t,V,cc in SOL[1:]: wire(ax,V,COL[cc],lw=1.8)
draw(ax,Ic,COL['I'])
for f in (ax.set_xlim,ax.set_ylim,ax.set_zlim): f(-1.65,1.65)
ax.view_init(20,30); ax.set_axis_off(); ax.set_title('the whole chain D ⊃ C ⊃ T ⊃ O ⊃ I\ninside the pitted dodecahedron',fontsize=9)
fig.text(0.5,0.02,'DICTO · all five Platonic solids nested, cut from the 60 D pieces (16 Dec 2026) · with Claude Code',ha='center',fontsize=9)
plt.savefig('nested_chain.png',bbox_inches='tight'); print('ok', round(R,6))
