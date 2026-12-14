# Exact test (arithmetic in Z[phi], integers only; volumes cross-checked with sympy):
# does the rhombic triacontahedron (RT) appear in the icosahedral network as a union of
# prolate (cone) and oblate (wall) golden rhombohedra, as in Kowalewski's 10 + 10 dissection?
import itertools, sys
from math import isqrt
def add(x,y): return (x[0]+y[0], x[1]+y[1])
def sub(x,y): return (x[0]-y[0], x[1]-y[1])
def mul(x,y): return (x[0]*y[0]+x[1]*y[1], x[0]*y[1]+x[1]*y[0]+x[1]*y[1])   # phi^2 = phi+1
def sgn(x):
    p,q = 2*x[0]+x[1], x[1]            # x = (p + q sqrt5)/2
    if p>=0 and q>=0: return 0 if (p==0 and q==0) else 1
    if p<=0 and q<=0: return -1
    d = p*p-5*q*q
    if p>0: return 1 if d>0 else -1    # q<0
    return -1 if d>0 else 1            # p<0, q>0
Z=(0,0); O=(1,0); M=(-1,0); P=(0,1)
v=[(Z,O,P),(Z,M,P),(O,P,Z),(M,P,Z),(P,Z,O),(P,Z,M)]
def vadd(a,b): return tuple(add(a[i],b[i]) for i in range(3))
def vneg(a): return tuple(sub(Z,a[i]) for i in range(3))
def dot(a,b):
    r=Z
    for i in range(3): r=add(r,mul(a[i],b[i]))
    return r
def cross(a,b):
    return (sub(mul(a[1],b[2]),mul(a[2],b[1])), sub(mul(a[2],b[0]),mul(a[0],b[2])), sub(mul(a[0],b[1]),mul(a[1],b[0])))
def det(a,b,c): return dot(a,cross(b,c))
faces=[[(1,0),(1,1),(1,4)],[(1,0),(1,1),(0,5)],[(1,0),(1,2),(1,3)],[(1,0),(1,2),(1,4)],[(1,0),(1,3),(0,5)],
 [(0,0),(0,1),(0,4)],[(0,0),(0,1),(1,5)],[(0,0),(0,2),(0,3)],[(0,0),(0,2),(0,4)],[(0,0),(0,3),(1,5)],
 [(1,1),(0,2),(0,3)],[(1,1),(0,2),(0,5)],[(1,1),(0,3),(1,4)],[(0,1),(1,2),(1,3)],[(0,1),(1,2),(1,5)],
 [(0,1),(1,3),(0,4)],[(1,2),(1,4),(1,5)],[(0,2),(0,4),(0,5)],[(1,3),(0,4),(0,5)],[(0,3),(1,4),(1,5)]]
faceset={frozenset(f) for f in faces}
triples=list(itertools.combinations(range(6),3))
ftri={tuple(sorted(k for _,k in f)) for f in faces}
prol=[T for T in triples if T in ftri]; obl=[T for T in triples if T not in ftri]
print("axis triples:",len(triples),"prolate (face) triples:",len(prol),"oblate:",len(obl))
# shape check: sign of the product of the three dot products
for T in triples:
    i,j,k=T; s=sgn(dot(v[i],v[j]))*sgn(dot(v[i],v[k]))*sgn(dot(v[j],v[k]))
    assert (s>0)==(T in ftri)
# volumes: |det| ; prolate = phi * oblate
def absx(x): return x if sgn(x)>=0 else sub(Z,x)
vp={absx(det(*[v[k] for k in T])) for T in prol}; vo={absx(det(*[v[k] for k in T])) for T in obl}
assert len(vp)==1 and len(vo)==1
VP=vp.pop(); VO=vo.pop()
print("vol prolate (a+b phi):",VP," vol oblate:",VO," prolate == phi*oblate:", mul(P,VO)==VP)
VRT=(10*VP[0]+10*VO[0],10*VP[1]+10*VO[1])
# VRT / VP = 10 + 10/phi = 10 phi ?
print("vol RT = 10 P + 10 O =",VRT,"; equals 10*phi*volP:", mul((0,10),VP)==VRT, "(10 phi irrational: RT is no whole number of cells or half-cells)")
# 1. sign patterns: how many of the 10 face triples can be faces at once
best=0; hist={}
for s in itertools.product((1,0),repeat=6):
    c=sum(1 for T in prol if frozenset((s[k],k) for k in T) in faceset)
    hist[c]=hist.get(c,0)+1; best=max(best,c)
print("over the 64 sign choices of six axes: number of face triples that are faces ->",dict(sorted(hist.items()))," max:",best)
# 2. all dissections of the RT  Z = sum_k [0,1] v_k  into the 20 projected 3-faces of the 6-cube (one per axis triple)
tiles=[]
for T in triples:
    off=[k for k in range(6) if k not in T]
    for xs in itertools.product((0,1),repeat=3):
        x=[0]*6
        for k,b in zip(off,xs): x[k]=b
        base=(Z,Z,Z)
        for k in off:
            if x[k]: base=vadd(base,v[k])
        verts=[]
        for ts in itertools.product((0,1),repeat=3):
            p=base
            for k,b in zip(T,ts):
                if b: p=vadd(p,v[k])
            verts.append(p)
        tiles.append((T,tuple(x),verts))
def lt_le(a,b): return sgn(sub(a,b))<=0
def separated(A,B):
    (TA,_,VA),(TB,_,VB)=A,B
    axes=[cross(v[TA[i]],v[TA[j]]) for i,j in ((0,1),(0,2),(1,2))]+[cross(v[TB[i]],v[TB[j]]) for i,j in ((0,1),(0,2),(1,2))]
    axes+=[cross(v[a],v[b]) for a in TA for b in TB if a!=b]
    for n in axes:
        if all(sgn(c)==0 for c in n): continue
        pa=[dot(n,p) for p in VA]; pb=[dot(n,p) for p in VB]
        def mx(l):
            m=l[0]
            for y in l[1:]:
                if sgn(sub(y,m))>0: m=y
            return m
        def mn(l):
            m=l[0]
            for y in l[1:]:
                if sgn(sub(y,m))<0: m=y
            return m
        if lt_le(mx(pa),mn(pb)) or lt_le(mx(pb),mn(pa)): return True
    return False
N=len(tiles); ok=[[False]*N for _ in range(N)]
for a in range(N):
    for b in range(a+1,N):
        if tiles[a][0]!=tiles[b][0] and separated(tiles[a],tiles[b]): ok[a][b]=ok[b][a]=True
byT=[[i for i in range(N) if tiles[i][0]==T] for T in triples]
sols=[]
def dfs(d,ch):
    if d==20: sols.append(tuple(ch)); return
    for i in byT[d]:
        if all(ok[i][j] for j in ch):
            ch.append(i); dfs(d+1,ch); ch.pop()
dfs(0,[])
print("dissections of the RT into 20 projected 3-faces of the 6-cube (10 prolate + 10 oblate):",len(sols))
# 3. RT with lower corner at the integer point m: which tiles are cells of the network?
def selected(y):   # sel_iff
    nz=frozenset(((1 if y[k]>0 else 0),k) for k in range(6) if y[k]!=0)
    return any(nz<=f for f in faceset)
def is_cell(T,x,m):
    if any(m[k]+x[k]!=0 for k in range(6) if k not in T): return False
    return frozenset(((1 if m[k]>=0 else 0),k) for k in T) in faceset
bestc=-1; arg=None; dist={}
for m in itertools.product((-2,-1,0,1),repeat=6):
    for s in sols:
        c=sum(1 for i in s if tiles[i][0] in ftri and is_cell(tiles[i][0],tiles[i][1],m))
        dist[c]=dist.get(c,0)+1
        if c>bestc: bestc=c; arg=(m,s)
print("prolate tiles that are cells of the network, over all positions m and all dissections: max =",bestc," histogram:",dict(sorted(dist.items())))
m,s=arg
print("an optimal position m =",m)
for i in s:
    T,x,_=tiles[i]
    kind="prolate" if T in ftri else "oblate"
    nv=0
    for ts in itertools.product((0,1),repeat=3):
        y=[m[k]+x[k] for k in range(6)]
        for k,b in zip(T,ts): y[k]+=b
        nv+=selected(y)
    print("  ",kind,T,"x=",x,"network cell:",(T in ftri and is_cell(T,x,m)),"corners that are network vertices:",nv,"/ 8")
# all 32 corners of the RT at that position
cnt=0; tot=set()
for i in s:
    T,x,_=tiles[i]
    for ts in itertools.product((0,1),repeat=3):
        y=[m[k]+x[k] for k in range(6)]
        for k,b in zip(T,ts): y[k]+=b
        tot.add(tuple(y))
print("vertices of that dissection:",len(tot),"of which network vertices:",sum(selected(y) for y in tot))
# max over positions/dissections of the number of dissection vertices that are network vertices
# 4. wall rhombohedron at the centre: corners a, c, d ; c + d is not a network vertex
bad=0; walls=0
for f in faces:
    for g in faces:
        sh=[c for c in f if c in g]
        if len(sh)==2:
            walls+=1
            c=[q for q in f if q not in g][0]; d=[q for q in g if q not in f][0]
            y=[0]*6; y[c[1]]+= 1 if c[0] else -1; y[d[1]]+= 1 if d[0] else -1
            bad+= (not selected(y))
print("ordered walls:",walls," walls where c+d is NOT a network vertex:",bad)
try:
    import sympy as sp
    ph=(1+sp.sqrt(5))/2
    vv=[sp.Matrix(r) for r in [[0,1,ph],[0,-1,ph],[1,ph,0],[-1,ph,0],[ph,0,1],[ph,0,-1]]]
    tot=sum(abs(sp.simplify(sp.Matrix.hstack(vv[i],vv[j],vv[k]).det())) for i,j,k in triples)
    pv=abs(sp.simplify(sp.Matrix.hstack(vv[0],vv[1],vv[4]).det()))
    print("sympy: vol RT / vol prolate =",sp.nsimplify(sp.simplify(tot/pv)), "=", sp.simplify(tot/pv-10*ph)==0 and "10*phi")
except Exception as e: print("sympy check skipped",e)
