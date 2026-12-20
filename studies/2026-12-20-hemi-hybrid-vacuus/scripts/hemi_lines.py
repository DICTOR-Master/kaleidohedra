# Hybrid-Vacuus (P, t; face kind) on the three convex quasiregular hulls: does the t = 0 member close into whole central
# polygons (the uniform hemipolyhedra), and where is the equal-edge stop? Exact in Q(sqrt5) (sympy); floats only to list faces.
import itertools, sympy as sp, numpy as np
from scipy.spatial import ConvexHull
r5=sp.sqrt(5); phi=(1+r5)/2
def cyc(p): return [p,(p[1],p[2],p[0]),(p[2],p[0],p[1])]
def signs(p):
    out=set()
    for s in itertools.product([1,-1],repeat=3):
        out.add(tuple(sp.nsimplify(s[i])*p[i] for i in range(3)))
    return list(out)
def uniq(L):
    o=[]
    for v in L:
        if not any(all(sp.simplify(a-b)==0 for a,b in zip(v,w)) for w in o): o.append(v)
    return o
hulls={}
hulls['octahedron']=uniq([tuple(s*sp.Integer(1) if i==j else sp.Integer(0) for j in range(3)) for i in range(3) for s in (1,-1)])
hulls['cuboctahedron']=uniq([q for p in [(1,1,0)] for c in cyc(tuple(map(sp.Integer,p))) for q in signs(c)])
hulls['icosidodecahedron']=uniq([q for c in cyc((sp.Integer(0),sp.Integer(0),phi)) for q in signs(c)]+
                                 [q for c in cyc((sp.Rational(1,2),phi/2,phi**2/2)) for q in signs(c)])
def M(v): return sp.Matrix(v)
def det3(a,b,c): return sp.simplify(sp.Matrix([list(a),list(b),list(c)]).det())
def faces_of(V):
    F=np.array([[float(x) for x in v] for v in V]); h=ConvexHull(F); groups={}
    for eq in h.equations:
        key=tuple(np.round(eq,6)); groups.setdefault(key,eq)
    faces=[]
    for eq in groups.values():
        idx=[i for i in range(len(V)) if abs(F[i]@eq[:3]+eq[3])<1e-9]
        c=F[idx].mean(0); n=eq[:3]; u=F[idx[0]]-c; w=np.cross(n,u)
        idx.sort(key=lambda i: np.arctan2((F[i]-c)@w,(F[i]-c)@u)); faces.append(idx)
    return faces
res=[]
for name,V in hulls.items():
    faces=faces_of(V); edges={}
    for fi,f in enumerate(faces):
        for k in range(len(f)):
            e=tuple(sorted((f[k],f[(k+1)%len(f)]))); edges.setdefault(e,[]).append(fi)
    assert all(len(x)==2 for x in edges.values())
    # exact: every face planar (all corners on one plane)
    for f in faces:
        a,b,c=[M(V[i]) for i in f[:3]]; n=(b-a).cross(c-a)
        assert all(sp.simplify(n.dot(M(V[i])-a))==0 for i in f)
    # face kinds: octahedron by sign parity, else by number of sides
    if name=='octahedron':
        kind=lambda f: 'A' if sp.sign(sum(V[f[0]])*sum(V[f[1]])*sum(V[f[2]]))>0 else 'B'
    else:
        kind=lambda f: {3:'triangles',4:'squares',5:'pentagons'}[len(f)]
    kinds=sorted(set(kind(f) for f in faces))
    alt=all(kind(faces[a])!=kind(faces[b]) for a,b in edges.values())
    # central planes through the edges (exact grouping)
    planes=[]
    for e in edges:
        a,b=V[e[0]],V[e[1]]
        for P in planes:
            if det3(P[0],P[1],a)==0 and det3(P[0],P[1],b)==0: P[2].append(e); break
        else: planes.append([a,b,[e]])
    eq_ok=True; polys=[]
    for a,b,E in planes:
        vin=[i for i in range(len(V)) if det3(a,b,V[i])==0]
        deg={i:0 for i in vin}
        for e in E: deg[e[0]]+=1; deg[e[1]]+=1
        # one closed polygon through all vertices of the plane, its sides hull edges
        eq_ok &= all(d==2 for d in deg.values()) and len(E)==len(vin)
        polys.append(len(vin))
    for dug in kinds:
        kept=[k for k in kinds if k!=dug]
        D=[f for f in faces if kind(f)==dug]
        # walls at t=0: triangles (O,a,b) over the edges of the dug faces; each edge once?
        cnt={}
        for f in D:
            for k in range(len(f)):
                e=tuple(sorted((f[k],f[(k+1)%len(f)]))); cnt[e]=cnt.get(e,0)+1
        walls_once = set(cnt)==set(edges) and all(c==1 for c in cnt.values())
        # equal-edge stop: apex t*c_F with |apex - v| = edge
        f=D[0]; c=sum((M(V[i]) for i in f),sp.zeros(3,1))/len(f); v=M(V[f[0]])
        l2=sp.simplify((M(V[f[0]])-M(V[f[1]])).dot(M(V[f[0]])-M(V[f[1]])))
        t=sp.symbols('t',positive=True); sol=[sp.nsimplify(sp.simplify(s)) for s in sp.solve(sp.Eq(((t*c-v).T*(t*c-v))[0],l2),t)]
        sol=[s for s in sol if 0<float(s)<1]
        nk=sum(1 for f in faces if kind(f)!=dug)
        res.append((name,dug,len(D),nk,len(planes),polys[0],alt,eq_ok,walls_once,sol))
print('hull | dug | n dug | n kept | central planes | polygon sides | alternating | equators whole | walls once | equal-edge t in (0,1)')
for r in res: print(' | '.join(map(str,r)))
ok=all(r[6] and r[7] and r[8] for r in res)
ico=[r for r in res if r[0]=='icosidodecahedron' and r[1]=='pentagons'][0]
print('#62 control: icosidodecahedron pentagons equal-edge t =',ico[9],' 1/phi =',sp.nsimplify(1/phi), ' match:',any(sp.simplify(s-1/phi)==0 for s in ico[9]))
# control that must fail: the rhombic dodecahedron-free case: truncated octahedron has edges not on central planes forming equators
V=uniq([q for p in [(0,1,2),(0,2,1)] for c in cyc(tuple(map(sp.Integer,p))) for q in signs(c)])
faces=faces_of(V); E=set()
for f in faces:
    for k in range(len(f)): E.add(tuple(sorted((f[k],f[(k+1)%len(f)]))))
bad=0
for e in E:
    a,b=V[e[0]],V[e[1]]; vin=[i for i in range(len(V)) if det3(a,b,V[i])==0]
    inplane=[x for x in E if x[0] in vin and x[1] in vin]
    deg={i:0 for i in vin}
    for x in inplane: deg[x[0]]+=1; deg[x[1]]+=1
    if not all(d==2 for d in deg.values()): bad+=1
print('control (truncated octahedron, not quasiregular): edges whose central plane is NOT a whole equator:',bad,'of',len(E),'(must be > 0)')
print('FINAL ok' if ok and bad>0 and any(sp.simplify(s-1/phi)==0 for s in ico[9]) else 'FINAL FAIL')
