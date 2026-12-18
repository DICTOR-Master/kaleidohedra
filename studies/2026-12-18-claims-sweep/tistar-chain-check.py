# Star chain of Prop 4 (TI Star paper, #78): S0 = TI, S_{n+1} = hull of tips s*foot(face). Which truncation is S2?
import numpy as np, itertools
from scipy.spatial import ConvexHull
p=(1+5**.5)/2
def evenperm(v):
    out=[]
    for c in [(0,1,2),(1,2,0),(2,0,1)]:
        w=[v[i] for i in c]
        for sg in itertools.product([1,-1],repeat=3):
            out.append(tuple(a*b for a,b in zip(w,sg)))
    return out
V=set()
for v in [(0,1,3*p),(1,2+p,2*p),(p,2,2*p+1)]:
    V|=set(evenperm(v))
V=np.array(sorted(V)); assert len(V)==60
def faces(P):
    h=ConvexHull(P); planes={}
    for eq in h.equations:
        k=tuple(np.round(eq,7)); planes[k]=eq
    return list(planes.values())
def step(P,s):
    return np.array([s*(-eq[3])*eq[:3] for eq in faces(P)])
def describe(P):
    F=faces(P); ds=[-e[3] for e in F]
    # count face sizes
    h=ConvexHull(P); out=[]
    for eq in F:
        on=[i for i in range(len(P)) if abs(P[i]@eq[:3]+eq[3])<1e-6]
        out.append(len(on))
    return len(P), sorted(set(out)), {n:out.count(n) for n in set(out)}
def trunc_depth(P):
    # icosahedral truncation: edge lengths on hexagons; pentagon edges vs hex-hex edges
    h=ConvexHull(P); F=faces(P); fv=[]
    for eq in F:
        fv.append(frozenset(i for i in range(len(P)) if abs(P[i]@eq[:3]+eq[3])<1e-6))
    E={}
    for a,b in itertools.combinations(range(len(fv)),2):
        c=fv[a]&fv[b]
        if len(c)==2:
            i,j=tuple(c); L=np.linalg.norm(P[i]-P[j]); E[(a,b)]=(L,len(fv[a]),len(fv[b]))
    pent=[L for L,x,y in E.values() if 5 in (x,y)]; hh=[L for L,x,y in E.values() if x==6 and y==6]
    return np.mean(pent), np.mean(hh)
for s in [p,2.0]:
    S=[V]
    for n in range(4): S.append(step(S[-1],s))
    for n,P in enumerate(S):
        d=describe(P); line=f"s={s:.3f} S{n}: {d}"
        if d[0]==60 and d[1]==[5,6]:
            a,b=trunc_depth(P); line+=f"  pentagon-edge/hex-hex-edge = {a/b:.6f}"
        print(line)
# reference: icosahedron truncated at t of each edge: pentagon edge = t*e, hex-hex edge = (1-2t)*e
for t,name in [((10-5**.5)/19,"(10-sqrt5)/19"),(1/p**3,"1/phi^3"),(1/3,"1/3")]:
    print(name, f"t={t:.6f}", f"pent/hexhex = {t/(1-2*t):.6f}")
