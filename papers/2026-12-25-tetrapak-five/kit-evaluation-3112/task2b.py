import sys, itertools
sys.path.insert(0, sys.argv[1])
from exact import *
S=list(itertools.permutations(range(4)))
pairs=[(a,b) for a in range(4) for b in range(4) if a!=b]
posets=[]
for m in range(1<<12):
    R={pairs[i] for i in range(12) if m>>i&1}
    if any((b,a) in R for a,b in R): continue
    if any((a,d) not in R for a,b in R for c,d in R if b==c and a!=d): continue
    if any((a,a) in R for a in range(4)): continue
    posets.append(frozenset(R))
canon=lambda R:min(tuple(sorted((p[a],p[b]) for a,b in R)) for p in S)
cls={}
for R in posets: cls.setdefault(canon(R),R)
print("labelled posets",len(posets),"iso classes",len(cls))
# chamber sigma: x_{s0}<=x_{s1}<=x_{s2}<=x_{s3}; a<b in P requires x_a<=x_b: s.index(a)<s.index(b)
def lin(R): return frozenset(s for s in S if all(s.index(a)<s.index(b) for a,b in R))
dual=lambda R:frozenset((b,a) for a,b in R)
classes=sorted(cls.values(),key=lambda R:-len(lin(R)))
isodual=set()
for R in classes: isodual.add(min(canon(R),canon(dual(R))))
print("classes up to iso and duality",len(isodual))
print("e(P) multiset",sorted(len(lin(R)) for R in classes))
# group of 48 acting on chambers: coordinate permutation g (x'_{g(i)}=x_i) and reversal
def act(g,rev,C):
    out=set()
    for s in C:
        t=tuple(g[i] for i in s)
        out.add(t[::-1] if rev else t)
    return frozenset(out)
def copies(C): return {act(g,r,C) for g in S for r in (0,1)}
def cover(cells,places):
    cells=set(cells); places=[p for p in places]
    sol=[]
    def rec(rem):
        if not rem: return True
        c=min(rem)
        for p in places:
            if c in p and p<=rem:
                sol.append(p)
                if rec(rem-p): return True
                sol.pop()
        return False
    return sol if rec(frozenset(cells)) else None
B=[(1,1,-1,-1),(1,-1,1,-1),(1,-1,-1,1)]
proj=lambda v:tuple(sum(b[i]*v[i] for i in range(4)) for b in B)
RDv,RDf,_=polytope([proj(v) for v in itertools.product((0,1),repeat=4)])
rdvol=volume(RDv,RDf); print("shadow of tesseract: corners",len(RDv),"faces",len(RDf),sorted(map(len,RDf)),"volume",rdvol)
five_lean=[(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(2,0,0)]
V5,F5,_=polytope(five_lean)
for R in classes:
    C=lin(R); e=len(C)
    verts=[v for v in itertools.product((0,1),repeat=4) if all(v[a]<=v[b] for a,b in R)]
    Vs,Fs,_=polytope([proj(v) for v in verts]) if len({proj(v) for v in verts})>=4 else ([],[],None)
    vol=volume(Vs,Fs) if Vs else 0
    sol=cover(S,copies(C)) if 24%e==0 else None
    print(f"P={sorted(R)} e={e} selfdual={canon(R)==canon(dual(R))} shadow corners={len(Vs)} faces={sorted(map(len,Fs))} vol={vol} = e*2/3? {vol==K(e)*K(2)/3} tesseract tiled by copies(48 group)={'yes '+str(len(sol)) if sol else ('no (5∤24)' if 24%e else 'no')}")
    if e==5:
        isos=comb_isos(Fs,len(Vs),F5,len(V5))
        ok=[p for p in isos if affine_map_ok(Vs,V5,p) and all(dot(sub(Vs[i],Vs[j]),sub(Vs[i],Vs[j]))==dot(sub(V5[p[i]],V5[p[j]]),sub(V5[p[i]],V5[p[j]])) for i in range(len(Vs)) for j in range(len(Vs)))]
        print("   N-poset shadow: combinatorial isos to five",len(isos),"; isometries",len(ok))
        print("   shadow corners",[tuple(int(x.a) for x in v) for v in Vs])
        # chamber images are tetrapaks
        for s in sorted(C):
            pts=[proj(tuple(1 if s.index(i)>=4-k else 0 for i in range(4))) for k in range(4)]
            print("   chamber",s,"->",pts," edges^2",sorted(sum((a[i]-b[i])**2 for i in range(3)) for a,b in itertools.combinations(pts,2)))
