import sys, itertools
sys.path.insert(0, sys.argv[1])
from exact import *
S=list(itertools.permutations(range(4)))
B=[(1,1,-1,-1),(1,-1,1,-1),(1,-1,-1,1)]
proj=lambda v:tuple(sum(b[i]*v[i] for i in range(4)) for b in B)
named={'tetrapak':[(0,0,0),(0,0,2),(1,-1,1),(1,1,1)],
'two':[(0,0,0),(0,0,2),(1,-1,1),(1,1,1),(2,0,0)],
'three':[(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,1),(2,0,0)],
'fourA':[(0,0,0),(0,0,2),(1,-1,-1),(1,1,1),(2,-2,0),(2,0,0)],
'fourB':[(0,0,0),(0,0,2),(1,-1,1),(1,1,1),(2,0,0),(2,0,2)],
'five':[(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(2,0,0)]}
NP={k:polytope(v) for k,v in named.items()}
def congruent(A,Bp):
    Va,Fa,_=A; Vb,Fb,_=Bp
    for p in comb_isos(Fa,len(Va),Fb,len(Vb)):
        if all(dot(sub(Va[i],Va[j]),sub(Va[i],Va[j]))==dot(sub(Vb[p[i]],Vb[p[j]]),sub(Vb[p[i]],Vb[p[j]])) for i in range(len(Va)) for j in range(i)): return True
    return False
posets={'chain':[(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)],'e2a':[(0,1),(0,2),(0,3),(1,2),(1,3)],'e2b':[(0,1),(0,2),(0,3),(1,3),(2,3)],'e2c':[(0,2),(0,3),(1,2),(1,3),(2,3)],
'e3a':[(0,1),(0,2),(0,3),(1,2)],'e3b':[(0,1),(0,3),(1,3),(2,3)],'e4a(3-chain+point)':[(0,1),(0,2),(1,2)],'e4b(2+2 complete bip.)':[(0,2),(0,3),(1,2),(1,3)],'N':[(0,2),(0,3),(1,2)]}
for nm,R in posets.items():
    verts=[v for v in itertools.product((0,1),repeat=4) if all(v[a]<=v[b] for a,b in R)]
    sh=polytope([proj(v) for v in verts])
    print(nm, "shadow congruent to:", [k for k,P in NP.items() if congruent(sh,P)] or "none")
