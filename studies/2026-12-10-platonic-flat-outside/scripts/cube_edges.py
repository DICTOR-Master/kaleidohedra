import numpy as np, itertools
from scipy.spatial import ConvexHull
O=np.zeros(3); F=np.array([0,0,1.]); A=np.array([1,1,1.]); B=np.array([-1,1,1.])
tet=np.array([O,F,A,B])
pts=[O]
for X in (F,A,B): pts+=[X+(Y-X)/3 for Y in tet if not np.allclose(Y,X)]
H=np.array(pts)
def dihedrals(P):
    h=ConvexHull(P); Fc={}
    for eq,s in zip(h.equations,h.simplices): Fc.setdefault(tuple(np.round(eq,9)),(eq[:3],set()))[1].update(s)
    fl=list(Fc.values()); out={}
    for (n1,s1),(n2,s2) in itertools.combinations(fl,2):
        if len(s1&s2)>=2:
            a=round(float(np.degrees(np.pi-np.arccos(np.clip(n1@n2,-1,1)))),6); out[a]=out.get(a,0)+1
    return dict(sorted(out.items())), len(Fc)
hd,nf=dihedrals(H); print("cube heptahedron: faces",nf,"dihedral angles (deg: count)",hd)
# the two stars
C=np.array(list(itertools.product((-1,1),repeat=3)),float)
def star(X,tets):
    cs=[np.array([X+(Y-X)/3 for Y in t]) for t in tets]; P=np.unique(np.round(np.vstack(cs),12),axis=0); return P
faceT=[(O,F,a,b) for a,b in itertools.combinations([v for v in C if v[2]==1],2) if np.sum(np.abs(a-b))==2]
fs=star(F,[np.array(t) for t in faceT]); print("face star dihedrals",dihedrals(fs)[0])
X=np.array([1,1,1.]); tl=[]
for ax in range(3):
    Fx=np.zeros(3); Fx[ax]=1
    fv=[v for v in C if v[ax]==1]
    for a,b in itertools.combinations(fv,2):
        if np.sum(np.abs(a-b))==2 and (np.allclose(a,X) or np.allclose(b,X)): tl.append(np.array([O,Fx,a,b]))
cs=star(X,tl); print("corner star dihedrals",dihedrals(cs)[0])
mins=min(hd); print("smallest heptahedron dihedral %.4f deg"%mins)
# which star edge angles can be written as sums of heptahedron dihedrals (with repetition)?
angs=sorted(hd)
def sums(target,depth=8):
    res=[]
    def go(rem,start,combo):
        if abs(rem)<1e-6: res.append(combo); return
        if rem<0 or len(combo)>=depth: return
        for i in range(start,len(angs)): go(rem-angs[i],i,combo+[angs[i]])
    go(target,0,[]); return res
for a in sorted(set(list(dihedrals(fs)[0])+list(dihedrals(cs)[0]))):
    s=sums(a); print("star edge %.4f deg: fillings by heptahedron dihedrals ->"%a, s[:4] if s else "NONE")
