import numpy as np, itertools
from scipy.spatial import ConvexHull
phi=(1+5**.5)/2
def cut(T):
    O,X,Y,Z=[np.array(p,float) for p in T]; P=[O]
    for A,B,C in ((X,Y,Z),(Y,Z,X),(Z,X,Y)):
        for W in (O,B,C): P.append(A+(W-A)/3)
    return np.array(P)
DV=[np.array(v,float) for v in itertools.product((1,-1),repeat=3)]
for s1,s2 in itertools.product((1,-1),repeat=2):
    for k in range(3):
        w=[0,s1/phi,s2*phi]; DV.append(np.array([w[(i-k)%3] for i in range(3)]))
DV=np.array(DV); h=ConvexHull(DV); faces={}
for sm,eq in zip(h.simplices,h.equations): faces.setdefault(tuple(np.round(eq,6)),set()).update(sm)
Dp=[]
for f in faces.values():
    f=list(f); Fc=DV[f].mean(0)
    for a,b in itertools.combinations(f,2):
        if abs(np.linalg.norm(DV[a]-DV[b])-2/phi)<1e-9: Dp.append(cut([np.zeros(3),Fc,DV[a],DV[b]]))
CV=np.array(list(itertools.product((1,-1),repeat=3)),float); Cp=[]
for ax in range(3):
    for sg in (1,-1):
        F=np.zeros(3); F[ax]=sg; fv=[v for v in CV if v[ax]==sg]
        for a,b in itertools.combinations(fv,2):
            if abs(np.linalg.norm(a-b)-2)<1e-9: Cp.append(cut([np.zeros(3),F,a,b]))
print(len(Dp),'D pieces',len(Cp),'C pieces (cube on 8 dodecahedron vertices)')
def hs(P): H=ConvexHull(P); return H.equations, H.volume
DH=[hs(P) for P in Dp]; CH=[hs(P) for P in Cp]
vD=sum(v for _,v in DH); vC=sum(v for _,v in CH)
print('volume pitted D',round(vD,6),' pitted C',round(vC,6),' dodecahedron',round(ConvexHull(DV).volume,6),' cube 8')
def inside(x,H): return any(np.all(E[:,:3]@x+E[:,3]<=1e-9) for E,_ in H)
rng=np.random.default_rng(0); N=0; out=0; tot=0
for x in rng.uniform(-1,1,(N,3)):
    if inside(x,CH):
        tot+=1
        if not inside(x,DH): out+=1
print('sample points in pitted C:',tot,' of them outside pitted D:',out)
# where are the outside points? fraction near cube faces vs pits
# DICTO 16 Dec: the cube need not be pitted: from O pieces (two O pieces = a whole cube). Largest s with s x Euclid cube inside pitted D
def cube_in(s, n=9):
    g=np.linspace(-s,s,n); pts=[np.array(p) for p in itertools.product(g,repeat=3) if max(abs(np.array(p)))>=s-1e-12]
    return all(inside(x,DH) for x in pts)
lo,hi=0.5,1.0
for _ in range(30):
    m=(lo+hi)/2
    if cube_in(m): lo=m
    else: hi=m
print('largest s (cube half-edge, Euclid cube = 1) with the whole cube inside pitted D, surface grid 9x9:',round(lo,6),' cube volume',round(8*lo**3,6),' shell volume',round(vD-8*lo**3,6))
for s in (lo,):
    for v in [np.array(p)*s for p in itertools.product((1,-1),repeat=3)][:1]: print('corner inside:',inside(v,DH))
