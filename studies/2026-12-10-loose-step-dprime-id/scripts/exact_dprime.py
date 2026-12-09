import json, itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull, HalfspaceIntersection
r5=sp.sqrt(5); phi=(1+r5)/2
S=json.load(open("stations.json"))
ex=lambda c: sp.Rational(c[0])+sp.Rational(c[1])*r5
I=[sp.Matrix([ex(c) for c in v]) for v in S["I"]["exact"]]; ID=[sp.Matrix([ex(c) for c in v]) for v in S["ID"]["exact"]]
If=np.array([[float(x) for x in v] for v in I]); IDf=np.array([[float(x) for x in v] for v in ID])
# exact face centres of I -> D' = 2 * face centres
m=min(np.linalg.norm(If[0]-If[k]) for k in range(1,12))
tri=[t for t in itertools.combinations(range(12),3) if all(abs(np.linalg.norm(If[a]-If[b])-m)<1e-9 for a,b in itertools.combinations(t,2))]
Dp=[sp.simplify(2*(I[a]+I[b]+I[c])/3) for a,b,c in tri]; assert len(Dp)==20
RD=sp.sqrt(sp.simplify(Dp[0].dot(Dp[0]))); RD=sp.nsimplify(sp.simplify(RD))
u5=[]; 
for v in I:
    d=v/sp.sqrt(v.dot(v))
    if not any(sp.simplify(d.dot(x)**2-1)==0 for x in u5): u5.append(sp.simplify(d))
u3=[]
for v in Dp:
    d=v/sp.sqrt(v.dot(v))
    if not any(abs(float(d.dot(x))**2-1)<1e-9 for x in u3): u3.append(d)
print("D' corner radius:",sp.simplify(RD), float(RD))
# ID faces exact: planes through 3 corners
hID=ConvexHull(IDf); planes=[]
for eq,s in zip(hID.equations,hID.simplices):
    k=tuple(np.round(eq,8))
    if any(np.allclose(k,q[2]) for q in planes): continue
    a,b,c=[ID[i] for i in s]; n=(b-a).cross(c-a); d=n.dot(a)
    if float(d)<0: n,d=-n,-d
    planes.append((n,d,k))
# Wulff W(b): a corner = one 5-plane and two 3-planes; find numerically which, at b0, then solve exactly
b=sp.Symbol('b',positive=True)
b0=0.838939048243
hs=[[*[float(x) for x in u],-1] for u in u5]+[[*[-float(x) for x in u],-1] for u in u5]+[[*[float(x) for x in u],-b0] for u in u3]+[[*[-float(x) for x in u],-b0] for u in u3]
W=HalfspaceIntersection(np.array(hs),np.zeros(3)).intersections
lam0=float(RD)/b0
x0=W[0]; normals=[(sp.Matrix(u),1) for u in u5]+[(-sp.Matrix(u),1) for u in u5]+[(sp.Matrix(u),b) for u in u3]+[(-sp.Matrix(u),b) for u in u3]
act=[(n,h) for n,h in normals if abs(float(n.dot(sp.Matrix(x0)))-float(h.subs(b,b0) if hasattr(h,'subs') else h))<1e-7]
print("planes active at a corner:",len(act))
A=sp.Matrix([list(n.T) for n,h in act[:3]]); rhs=sp.Matrix([h for n,h in act[:3]])
corner=sp.simplify(A.LUsolve(rhs))                      # corner(b), linear in b
# which ID face does lam0*corner touch?
cf=np.array([float(c.subs(b,b0)) for c in corner])
face=[q for q in planes if abs(float(q[0].dot(sp.Matrix(cf*lam0)))-float(q[1]))<1e-6][0]
lam=RD/b
eq=sp.simplify(face[0].dot(lam*corner)-face[1])
sol=[s for s in sp.solve(sp.Eq(eq,0),b) if s.is_real and abs(float(s)-b0)<1e-6]
bs=sp.nsimplify(sp.radsimp(sp.simplify(sol[0])))
print("b* exact:",bs," =",float(bs))
lams=sp.radsimp(sp.simplify(RD/bs)); print("lambda exact:",lams," =",float(lams))
print("minimal polynomial of b*:",sp.minimal_polynomial(bs,sp.Symbol('x')))
print("minimal polynomial of lambda:",sp.minimal_polynomial(lams,sp.Symbol('x')))
import mpmath as mp
mp.mp.dps=60
fl=lambda x: mp.mpf(str(sp.N(x,70)))
B=bs; L=sp.sqrt((25+11*r5)/40); assert abs(float(L)-float(lams))<1e-12
U5=[[fl(c) for c in u] for u in u5]; U3=[[fl(c) for c in u] for u in u3]; Bf=fl(B); Lf=fl(L)
dot=lambda a,c: sum(x*y for x,y in zip(a,c))
DP=[[fl(c) for c in v] for v in Dp]
P=[([fl(c) for c in q[0]],fl(q[1])) for q in planes]
def certify(name,corners,facets):
    # facets: list of (n, h) with n.x <= h inside; corners scaled by L must be inside ID; D' must be inside L*solid
    g=[max(dot(n,v)/h for n,h in facets) for v in DP]                 # gauge of D' corners
    on_in=sum(1 for x in g if abs(x-Lf)<mp.mpf('1e-40')); gap_in=min((Lf-x) for x in g if Lf-x>mp.mpf('1e-40')) if on_in<20 else None
    worst=max(x for x in g)
    vals=[max(dot(n,[Lf*c for c in x])/h for n,h in P) for x in corners]
    on_out=sum(1 for v in vals if abs(v-1)<mp.mpf('1e-40')); top=max(vals)
    rest=[1-v for v in vals if abs(v-1)>=mp.mpf('1e-40')]
    print(f"{name}: D' gauge max {mp.nstr(worst,30)} vs lambda {mp.nstr(Lf,30)}; D' corners on its faces {on_in}/20; its corners on ID faces {on_out}/{len(corners)}; max reach {mp.nstr(top,25)}; smallest margin elsewhere {mp.nstr(min(rest),5) if rest else 'none'}")
    return abs(worst-Lf)<mp.mpf('1e-40') and abs(top-1)<mp.mpf('1e-40')
# Wulff W(b*): corners via numeric hull, then refined with 60-digit solves of their three planes
hsN=np.array([[*[float(x) for x in u],-1] for u in u5]+[[*[-float(x) for x in u],-1] for u in u5]+[[*[float(x) for x in u],-float(B)] for u in u3]+[[*[-float(x) for x in u],-float(B)] for u in u3])
Wn=HalfspaceIntersection(hsN,np.zeros(3)).intersections; Wn=np.unique(np.round(Wn,9),axis=0)
FAC=[(u,mp.mpf(1)) for u in U5]+[([-c for c in u],mp.mpf(1)) for u in U5]+[(u,Bf) for u in U3]+[([-c for c in u],Bf) for u in U3]
Wc=[]
for x in Wn:
    act=[(n,h) for n,h in FAC if abs(dot(n,[mp.mpf(float(c)) for c in x])-h)<mp.mpf('1e-6')][:3]
    A=mp.matrix([n for n,h in act]); r=mp.matrix([h for n,h in act]); Wc.append(list(mp.lu_solve(A,r)))
ok1=certify(f"truncated-icosahedron form ({len(Wc)} corners)",Wc,FAC)
# axis hull H(b*): corners u5 and b* u3; facets from numeric hull, normalised exactly by 60-digit solves through 3 corners
Hc=[u for u in U5]+[[-c for c in u] for u in U5]+[[Bf*c for c in u] for u in U3]+[[-Bf*c for c in u] for u in U3]
Hn=np.array([[float(c) for c in x] for x in Hc]); hh=ConvexHull(Hn); HF=[]
for eq,s in zip(hh.equations,hh.simplices):
    a,bq,c=[Hc[i] for i in s]; n=[ (bq[1]-a[1])*(c[2]-a[2])-(bq[2]-a[2])*(c[1]-a[1]), (bq[2]-a[2])*(c[0]-a[0])-(bq[0]-a[0])*(c[2]-a[2]), (bq[0]-a[0])*(c[1]-a[1])-(bq[1]-a[1])*(c[0]-a[0])]
    h=dot(n,a)
    if h<0: n=[-t for t in n]; h=-h
    HF.append((n,h))
ok2=certify("pentakis form (32 corners)",Hc,HF)
print("FINAL ok" if (ok1 and ok2) else "FINAL FAIL")
