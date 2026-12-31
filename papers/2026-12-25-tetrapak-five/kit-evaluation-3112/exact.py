"""Exact polytope tools over Q(sqrt3). No floats."""
from fractions import Fraction as Fr
import itertools
class K:
    __slots__=('a','b')
    def __init__(s,a=0,b=0): s.a=Fr(a); s.b=Fr(b)
    @staticmethod
    def c(x): return x if isinstance(x,K) else K(x)
    def __add__(s,o): o=K.c(o); return K(s.a+o.a,s.b+o.b)
    __radd__=__add__
    def __neg__(s): return K(-s.a,-s.b)
    def __sub__(s,o): return s+(-K.c(o))
    def __rsub__(s,o): return K.c(o)-s
    def __mul__(s,o): o=K.c(o); return K(s.a*o.a+3*s.b*o.b,s.a*o.b+s.b*o.a)
    __rmul__=__mul__
    def inv(s):
        d=s.a*s.a-3*s.b*s.b; return K(s.a/d,-s.b/d)
    def __truediv__(s,o): return s*K.c(o).inv()
    def __rtruediv__(s,o): return K.c(o)*s.inv()
    def sign(s):
        a,b=s.a,s.b
        if b==0: return (a>0)-(a<0)
        if a==0: return (b>0)-(b<0)
        if (a>0)==(b>0): return 1 if a>0 else -1
        # a + b r3, opposite signs: compare a^2 with 3b^2
        d=a*a-3*b*b
        return ((a>0)-(a<0)) if d>0 else (-((a>0)-(a<0)) if d<0 else 0)
    def __eq__(s,o): o=K.c(o); return s.a==o.a and s.b==o.b
    def __hash__(s): return hash((s.a,s.b))
    def __repr__(s): return str(s.a) if s.b==0 else f"({s.a}+{s.b}r3)"
R3=K(0,1)
def vec(p): return tuple(K.c(x) for x in p)
def sub(u,v): return tuple(a-b for a,b in zip(u,v))
def dot(u,v): return sum((a*b for a,b in zip(u,v)),K(0))
def cross(u,v): return (u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0])
def det3(u,v,w): return dot(u,cross(v,w))
def normplane(n,d):
    # scale so first nonzero coefficient is 1
    for x in n:
        if x.sign()!=0: f=x.inv(); return (tuple(y*f for y in n),d*f)
def hull_planes(P):
    """facet planes n.x<=d of conv(P), P list of K-3-tuples (full-dimensional)."""
    P=list(dict.fromkeys(P)); pl={}
    for a,b,c in itertools.combinations(range(len(P)),3):
        n=cross(sub(P[b],P[a]),sub(P[c],P[a]))
        if all(x.sign()==0 for x in n): continue
        d=dot(n,P[a]); s=[ (dot(n,p)-d).sign() for p in P]
        if all(x<=0 for x in s): key=(n,d)
        elif all(x>=0 for x in s): key=(tuple(-x for x in n),-d)
        else: continue
        nn,dd=key; # canonical: positive multiple
        f=None
        for x in nn:
            if x.sign()!=0: f=(K(1)/x) if x.sign()>0 else (K(-1)/x); break
        k=(tuple(y*f for y in nn),dd*f); pl[k]=1
    return list(pl)
def solve3(A,b):
    D=det3(*A)
    if D.sign()==0: return None
    cols=list(zip(*A))
    res=[]
    for k in range(3):
        M=[list(r) for r in A]
        for i in range(3): M[i][k]=b[i]
        res.append(det3(*[tuple(r) for r in M])/D)
    return tuple(res)
def vertices_from_planes(H):
    V={}
    for (n1,d1),(n2,d2),(n3,d3) in itertools.combinations(H,3):
        x=solve3([n1,n2,n3],[d1,d2,d3])
        if x is None: continue
        if all((dot(n,x)-d).sign()<=0 for n,d in H): V[x]=1
    return list(V)
def polytope(points,cuts=()):
    """returns (vertices, facets as frozensets of vertex indices). cuts: (n,d) meaning n.x<=d"""
    P=[vec(p) for p in points]
    if cuts:
        H=hull_planes(P)+[(vec(n),K.c(d)) for n,d in cuts]
        P=vertices_from_planes(H)
    P=list(dict.fromkeys(P))
    H=hull_planes(P)
    F=[frozenset(i for i,p in enumerate(P) if (dot(n,p)-d).sign()==0) for n,d in H]
    # vertices = points that are intersection of facets with rank-3 normals
    V=[]
    for i,p in enumerate(P):
        ns=[n for (n,d),f in zip(H,F) if i in f]
        if any(det3(a,b,c).sign()!=0 for a,b,c in itertools.combinations(ns,3)): V.append(i)
    m={i:k for k,i in enumerate(V)}
    Pv=[P[i] for i in V]
    F2=[frozenset(m[i] for i in f if i in m) for f in F]
    return Pv,F2,H
def fvec(F,nv):
    E=set()
    for f in F:
        for a,b in itertools.combinations(sorted(f),2):
            # edge iff in exactly two facets together
            if sum(1 for g in F if a in g and b in g)==2: E.add((a,b))
    return (nv,len(E),len(F)),tuple(sorted(len(f) for f in F)),E
def comb_isos(F1,n1,F2,n2):
    """vertex bijections mapping facet set F1 onto F2"""
    if n1!=n2 or sorted(map(len,F1))!=sorted(map(len,F2)): return []
    S2=set(F2); out=[]
    deg1=[sum(i in f for f in F1) for i in range(n1)]; deg2=[sum(i in f for f in F2) for i in range(n2)]
    if sorted(deg1)!=sorted(deg2): return []
    for p in itertools.permutations(range(n2)):
        if any(deg1[i]!=deg2[p[i]] for i in range(n1)): continue
        if all(frozenset(p[i] for i in f) in S2 for f in F1): out.append(p)
    return out
def affine_map_ok(V1,V2,perm):
    """is there an affine map sending V1[i] -> V2[perm[i]] for all i?"""
    n=len(V1)
    for base in itertools.combinations(range(n),4):
        o=V1[base[0]]; A=[sub(V1[j],o) for j in base[1:]]
        if det3(*A).sign()!=0: break
    o2=V2[perm[base[0]]]; B=[sub(V2[perm[j]],o2) for j in base[1:]]
    # linear L with L(A_k)=B_k: rows of L: solve A^T l_r = B_r components
    At=[tuple(A[k][i] for k in range(3)) for i in range(3)]  # columns as rows -> A as matrix with rows A_k
    # L x = sum coeffs; express x in basis A: x = sum c_k A_k ; L x = sum c_k B_k
    for i in range(n):
        x=sub(V1[i],o)
        c=solve3([tuple(A[k][r] for k in range(3)) for r in range(3)],list(x))
        y=tuple(sum((c[k]*B[k][r] for k in range(3)),K(0)) for r in range(3))
        if sub(y,sub(V2[perm[i]],o2))!=(K(0),K(0),K(0)): return False
    return True
def volume(V,F,H=None):
    # cone from vertex 0 over triangulated facets (facet vertices ordered via fan after sorting by angle -> use triangulate by all triples? use signed tets from centroid)
    c=tuple(sum((v[k] for v in V),K(0))/len(V) for k in range(3))
    vol=K(0)
    for f in F:
        pts=[V[i] for i in f]
        # triangulate convex polygon: order around its centroid using exact cyclic sort via cross signs
        o=pts[0]; rest=pts[1:]
        n=cross(sub(rest[0],o),sub(rest[1],o)) if len(rest)>1 else None
        # find a nonzero normal
        for a,b in itertools.combinations(rest,2):
            n=cross(sub(a,o),sub(b,o))
            if any(x.sign() for x in n): break
        import functools
        def cmp(a,b):
            s=dot(n,cross(sub(a,o),sub(b,o))).sign(); return -s
        rest=sorted(rest,key=functools.cmp_to_key(cmp))
        for a,b in zip(rest,rest[1:]):
            t=det3(sub(o,c),sub(a,c),sub(b,c)); vol=vol+(t if t.sign()>0 else -t)
    return vol/6
