from fractions import Fraction as F
from itertools import combinations, product
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(u,v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def add(a,b): return tuple(x+y for x,y in zip(a,b))
def det3(u,v,w): return dot(u,cross(v,w))
def solve3(P):
    M=[list(p[0])+[p[1]] for p in P]
    for i in range(3):
        piv=next((r for r in range(i,3) if M[r][i]!=0),None)
        if piv is None: return None
        M[i],M[piv]=M[piv],M[i]
        for r in range(3):
            if r!=i and M[r][i]!=0:
                k=M[r][i]/M[i][i]; M[r]=[x-k*y for x,y in zip(M[r],M[i])]
    return tuple(M[i][3]/M[i][i] for i in range(3))
def verts(H):
    V=[]
    for T in combinations(H,3):
        p=solve3(list(T))
        if p and all(dot(n,p)<=l for n,l in H) and p not in V: V.append(p)
    return V

# ---- spec supplied by the caller: H (half-spaces), mots, basis, PFX, OUT
X=verts(H); print('corners',len(X))
faces=[]
for n,l in H:
    on=[p for p in X if dot(n,p)==l]
    if len(on)>=3 and not any(set(on)==set(o) for _,o in faces): faces.append((n,on))
print('faces',len(faces))
mots=[(tuple(tuple(F(x) for x in r) for r in A),tuple(F(x) for x in t)) for A,t in mots]
basis=[tuple(F(x) for x in b) for b in basis]
def ap(M,v): A,t=M; return tuple(dot(A[i],v)+t[i] for i in range(3))
delta=det3(*basis); print("delta",delta)
copies=[[ap(M,v) for v in X] for M in mots]
def hi(n,U): return max(dot(n,u) for u in U)
def lo(n,U): return min(dot(n,u) for u in U)
def sepN(n,U,W): return hi(n,U)<=lo(n,W) or hi(n,W)<=lo(n,U)
def prim(n):
    from math import gcd
    from functools import reduce
    den=1
    for x in n: den=den*x.denominator//gcd(den,x.denominator)
    m=[int(x*den) for x in n]; g=reduce(gcd,[abs(x) for x in m if x]) if any(m) else 1
    m=[x//g for x in m]
    for x in m:
        if x!=0:
            if x<0: m=[-y for y in m]
            break
    return tuple(F(x) for x in m)
def edges(U):
    E=[]
    for a,b in combinations(U,2): E.append(sub(a,b))
    return E
def cands(U,W):
    C=set()
    for A in (U,W):
        for a,b,c in combinations(A,3):
            n=cross(sub(b,a),sub(c,a))
            if any(n): C.add(prim(n))
    for e in edges(U):
        for f in edges(W):
            n=cross(e,f)
            if any(n): C.add(prim(n))
    return C
normals=[]
def need(U,W):
    for n in normals:
        if sepN(n,U,W): return True
    for n in sorted(cands(U,W)):
        if sepN(n,U,W): normals.append(n); return True
    return False
# reach
def dual(r): return cross(basis[(r+1)%3],basis[(r+2)%3])
allc=[v for c in copies for v in c]
reach=0
while not all(dot(dual(r),u)-dot(dual(r),w) < (reach+1)*delta for r in range(3) for u in allc for w in allc): reach+=1
print("reach",reach)
# start normals with face normals of copies
for c in copies:
    for a,b,d in combinations(c,3):
        n=cross(sub(b,a),sub(d,a))
        if any(n):
            pn=prim(n)
            if all(dot(pn,v)<=dot(pn,a) for v in c) or all(dot(pn,v)>=dot(pn,a) for v in c):
                if pn not in normals: normals.append(pn)
ok=True
rng=range(-reach,reach+1)
for i in range(len(mots)):
    for j in range(len(mots)):
        for a,b,d in product(rng,rng,rng):
            if i==j and a==b==d==0: continue
            s=tuple(a*basis[0][k]+b*basis[1][k]+d*basis[2][k] for k in range(3))
            if not need(copies[i],[add(v,s) for v in copies[j]]): ok=False; print("NOSEP",i,j,a,b,d)
print("sep ok",ok)
# tets: fan from corner 0 over faces not containing it
v0=X[0]; tets=[]
for n,on in faces:
    if v0 in on: continue
    # order the face polygon
    c=tuple(sum(p[k] for p in on)/len(on) for k in range(3))
    # pick axes in the face
    u=sub(on[0],c); w=cross(n,u)
    import math
    on2=sorted(on,key=lambda p: math.atan2(float(dot(sub(p,c),w)),float(dot(sub(p,c),u))))
    for k in range(1,len(on2)-1):
        tets.append((X.index(v0),X.index(on2[0]),X.index(on2[k]),X.index(on2[k+1])))
def tv(a,b,d,e): return abs(det3(sub(b,a),sub(d,b),sub(e,d)))/6
vol=sum(tv(*[X[i] for i in t]) for t in tets); print("tets",len(tets),"vol",vol,"total",len(mots)*vol)
tok=True
for k in range(len(mots)):
    for p,q in combinations(range(len(tets)),2):
        U=[copies[k][i] for i in tets[p]]; W=[copies[k][i] for i in tets[q]]
        if not need(U,W): tok=False; print("TETNOSEP",k,p,q)
print("tetsep ok",tok, "normals",len(normals))
assert ok and tok and len(mots)*vol==abs(delta) and delta>0
def q(x): return str(x) if x.denominator==1 else f"{x.numerator} / {x.denominator}"
def v3(v): return "![" + ", ".join(q(x) for x in v) + "]"
out=[]
out.append("def {P}Corners : List Q3 :=\n  [" + ", ".join(v3(v) for v in X) + "]")
out.append("def {P}Mots : Fin {M} → Mot := ![\n" + ",\n".join(f"  ⟨![{', '.join(v3(r) for r in A)}], {v3(t)}⟩" for A,t in mots) + "]")
out.append("def {P}Normals : List Q3 :=\n  [" + ", ".join(v3(n) for n in normals) + "]")
out.append("def {P}Basis : Fin 3 → Q3 := ![" + ", ".join(v3(b) for b in basis) + "]")
out.append(f"def {{P}}Cert : Cert where\n  corners := {{P}}Corners\n  m := {{M}}\n  mot := {{P}}Mots\n  basis := {{P}}Basis\n  reach := {reach}\n  normals := {{P}}Normals\n  tets := {str(tets).replace(' ', ' ')}")
txt="\n\n".join(out)+"\n"
txt=txt.replace('{P}',PFX).replace('{M}',str(len(mots)))
open(OUT,'w').write(txt)
print('corners',[tuple(str(x) for x in v) for v in X])
