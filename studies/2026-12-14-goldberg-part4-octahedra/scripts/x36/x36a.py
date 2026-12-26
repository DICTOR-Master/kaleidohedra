# 8-XXXVI from the drawing: the 11-faced half H = 16-I ∩ {z >= 0} (axis z) cut by the plane through the axis and the
# top edge (x = y), and nearby cuts; count faces/edges/vertex degrees; Goldberg: F8 E16, 2 hex 0 pent 2 quad 4 tri, 28.
import itertools
from fractions import Fraction as F
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(a,b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hull_facets(P):
    out = {}
    for i,j,k in itertools.combinations(range(len(P)),3):
        n = cross(sub(P[j],P[i]), sub(P[k],P[i]))
        if n == (0,0,0): continue
        s = [dot(n, sub(p,P[i])) for p in P]
        if all(x<=0 for x in s) or all(x>=0 for x in s):
            key = frozenset(q for q in range(len(P)) if s[q]==0)
            if all(x>=0 for x in s): n = tuple(-x for x in n)
            out.setdefault(key, (n, dot(n, P[i])))
    # keep maximal keys
    keys = [k for k in out if not any(k < k2 for k2 in out)]
    return [(out[k][0], out[k][1]) for k in keys]
def clip(P, n, c):   # keep n.x <= c
    H = hull_facets(P) + [(n, c)]
    V = set()
    for (a,ca),(b,cb),(d,cd) in itertools.combinations(H,3):
        M = [a,b,d]; det = dot(a, cross(b,d))
        if det == 0: continue
        # Cramer
        x = tuple(F(dot([ca,cb,cd], col), det) for col in [cross(b,d), cross(d,a), cross(a,b)])
        x = (F(ca*cross(b,d)[0] + cb*cross(d,a)[0] + cd*cross(a,b)[0], det),
             F(ca*cross(b,d)[1] + cb*cross(d,a)[1] + cd*cross(a,b)[1], det),
             F(ca*cross(b,d)[2] + cb*cross(d,a)[2] + cd*cross(a,b)[2], det))
        if all(dot(h, x) <= ch for h, ch in H): V.add(x)
    return sorted(V)
def describe(V):
    Fc = hull_facets(V)
    faces = []
    for n, c in Fc:
        faces.append(sum(1 for v in V if dot(n, v) == c))
    E = sum(faces)//2
    deg = {}
    cnt = [faces.count(k) for k in (6,5,4,3)]
    # vertex degree = number of faces at the vertex
    degs = [sum(1 for n,c in Fc if dot(n,v)==c) for v in V]
    code = "".join(str(x) for x in cnt).lstrip("0") + "-" + "".join(str(degs.count(d)) for d in (4,3)).lstrip("0")
    return len(Fc), E, len(V), code
def sixteen(t, capfrac):
    T = [(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)]
    P = []
    for a in T:
        for b in T:
            if a != b: P.append(tuple(F(x) + t*(F(y)-F(x)) for x,y in zip(a,b)))
        # cap apex along the corner direction
        s = F(1) - capfrac   # point between truncation centre and the corner
        cen = tuple(F(x)*(1-2*t) + 0 for x in a)  # centre of truncation triangle: a + t*(mean of others - a)*... approx
        cen = tuple(F(a[i]) + t*(sum(F(b[i]) for b in T if b != a)/3 - F(a[i])) for i in range(3))
        P.append(tuple(cen[i] + capfrac*(F(a[i]) - cen[i]) for i in range(3)))
    return sorted(set(P))
for t, cap in [(F(1,3), F(1,4)), (F(1,4), F(1,4)), (F(1,4), F(1,3)), (F(1,3), F(1,3))]:
    S = sixteen(t, cap)
    print("16-I t=%s cap=%s:" % (t, cap), describe(S))
    Hh = clip(S, (0,0,-1), 0)
    print("   half z>=0:", describe(Hh))
    for n in [(1,-1,0), (1,-2,0), (2,-1,0), (1,0,0), (0,1,0)]:
        print("   quarter cut", n, describe(clip(Hh, n, 0)))
