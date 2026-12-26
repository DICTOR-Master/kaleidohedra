# 8-XXXVI, DICTO 26 Dec: "the top of an angled prism seen at an angle, six sides from the top".
# Exact 16-I (Part IV: tetrahedron +-3, truncation 1/3, caps 1/4); view along the 2-fold axis z (front edge (1,1,3)-(-1,-1,3));
# the upper front hexagon is the face on the side x > y. Quarter Q = 16-I with z >= 0 and x >= y: faces, corners, code, and
# the projection of its corners along z (what the drawing would show).
import itertools
from fractions import Fraction as F
T = [(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)]
def sixteen(t=F(1,3), cap=F(1,4)):
    P = []
    for a in T:
        for b in T:
            if a != b: P.append(tuple(x + t*(y-x) for x,y in zip(a,b)))
        cen = tuple(a[i] + t*(F(sum(b[i] for b in T if b != a),3) - a[i]) for i in range(3))
        P.append(tuple(cen[i] + cap*(a[i]-cen[i]) for i in range(3)))
    return P
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(u,v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def planes(P):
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
def clip(P, extra):
    H = planes(P) + extra; V=set()
    for (n1,d1),(n2,d2),(n3,d3) in itertools.combinations(H,3):
        det=dot(n1,cross(n2,n3))
        if det==0: continue
        M=[n1,n2,n3]; col=(d1,d2,d3)
        def rep(i):
            R=[list(r) for r in M]
            for k in range(3): R[k][i]=col[k]
            return R
        p=tuple(dot(rep(i)[0],cross(rep(i)[1],rep(i)[2]))/det for i in range(3))
        if all(dot(n,p)<=d for n,d in H): V.add(p)
    return sorted(V)
def info(V):
    P=planes(V); fs=[]
    for n,d in P: fs.append([v for v in V if dot(n,v)==d])
    deg={v:0 for v in V}; E=0
    for i,j in itertools.combinations(range(len(V)),2):
        if sum(1 for n,d in P if dot(n,V[i])==d and dot(n,V[j])==d)>=2: deg[V[i]]+=1; deg[V[j]]+=1; E+=1
    from collections import Counter
    fc=Counter(len(f) for f in fs); dc=Counter(deg.values())
    fmt=lambda C: ''.join(str(C[k]) for k in range(max(C),2,-1))
    return len(V), E, len(P), f"{fmt(fc)}-{fmt(dc)}", fs, deg
S = sixteen()
for name, extra in [('16-I', []), ('X: z>=0', [((0,0,-1),0)]), ('Y: x>=y', [((-1,1,0),0)]), ('Q: z>=0, x>=y', [((0,0,-1),0), ((-1,1,0),0)])]:
    V = clip(S, extra); nV,E,nF,code,fs,deg = info(V)
    print(name, 'corners',nV,'edges',E,'faces',nF,'code',code)
    if name.startswith('Q'):
        for f in fs: print('   face', len(f), [tuple(map(str,p)) for p in f])
        # projection along z, in the frame: horizontal = (x - y)... front edge along (1,1): u=(1,1,0)/sqrt2, w=(1,-1,0)/sqrt2 (w>0 = side x>y = up in the drawing)
        for v in V: print('   corner', tuple(map(str,v)), 'deg', deg[v], ' proj (u, w) ~', round(float((v[0]+v[1])/2**.5),3), round(float((v[0]-v[1])/2**.5),3))
