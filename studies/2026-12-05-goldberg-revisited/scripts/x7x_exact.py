# 7-X and 7-X-0 as Goldberg drew them (1978 p. 176): halves of the right prism on the symmetric type-3 pentagon (Part III's
# 7-III at e = 1/2) by planes m x + z = h/2 through its 2-fold axis. Exact, in the frame (x, y/sqrt3, z) (same incidences).
# Face counts, edges, corners and the Federico face/vertex data for slopes m (h = 1; the family scales with h: m -> m h).
import itertools
from fractions import Fraction as F
pent = [(F(0),F(0)), (F(-3,4),F(-1,4)), (F(-1,2),F(-1,2)), (F(1,2),F(-1,2)), (F(3,4),F(-1,4))]   # A B C D E (A apex), y/sqrt3
prism = [(x,y,F(0)) for x,y in pent] + [(x,y,F(1)) for x,y in pent]
def sub(a,b): return tuple(p-q for p,q in zip(a,b))
def dot(a,b): return sum(p*q for p,q in zip(a,b))
def cross(u,v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def hull_planes(P):
    out=[]
    for a,b,c in itertools.combinations(P,3):
        n=cross(sub(b,a),sub(c,a))
        if not any(n): continue
        d=dot(n,a); s=[dot(n,p)-d for p in P]
        if all(x<=0 for x in s) or all(x>=0 for x in s):
            if all(x>=0 for x in s): n,d=tuple(-x for x in n),-d
            g=max(abs(x) for x in n); key=(tuple(x/g for x in n), d/g)
            if key not in out: out.append(key)
    return out
H0 = hull_planes(prism)
def cut(m):
    H = H0 + [((m,F(0),F(1)), F(1,2))]
    V=set()
    for (n1,d1),(n2,d2),(n3,d3) in itertools.combinations(H,3):
        M=[n1,n2,n3]; det=dot(n1,cross(n2,n3))
        if det==0: continue
        # Cramer
        def rep(i,col): 
            R=[list(r) for r in M]; 
            for k in range(3): R[k][i]=col[k]
            return R
        col=(d1,d2,d3); p=tuple(dot(rep(i,col)[0],cross(rep(i,col)[1],rep(i,col)[2]))/det for i in range(3))
        if all(dot(n,p)<=d for n,d in H): V.add(p)
    V=sorted(V); P=hull_planes(V)
    fs=[sum(1 for v in V if dot(n,v)==d) for n,d in P]
    E=sum(fs)//2
    deg={v:0 for v in V}
    for i,j in itertools.combinations(range(len(V)),2):
        if sum(1 for n,d in P if dot(n,V[i])==d and dot(n,V[j])==d)>=2: deg[V[i]]+=1; deg[V[j]]+=1
    from collections import Counter
    fc=Counter(fs); dc=Counter(deg.values())
    fmt=lambda C: ''.join(str(C[k]) for k in range(max(C),2,-1))
    return len(P), E, len(V), f"{fmt(fc)}-{fmt(dc)}"
for m in [F(1,2), F(2,3), F(3,4), F(5,6), F(9,10), F(1), F(11,10), F(3,2), F(2), F(5)]:
    print("m =", m, " faces, edges, corners, formula:", cut(m))
