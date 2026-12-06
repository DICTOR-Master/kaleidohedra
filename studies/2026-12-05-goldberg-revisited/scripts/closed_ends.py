# Goldberg Revisited (DICTO, with Claude (Anthropic)): hull dimension and type at every closed end of the parameter ranges of the Lean definitions (exact, sympy).
import sympy as S, itertools
from sympy import sqrt, Rational as R
r3=sqrt(3)
def P(*a): return S.Matrix(a)
D = {
 '5-I':   (lambda b1,c1,c2,d1,d2,d3:[P(0,0,0),P(b1,0,0),P(c1,c2,0),P(d1,d2,d3),P(b1+d1,d2,d3),P(c1+d1,c2+d2,d3)]),
 '5-II-1':(lambda p,q,s,h0:[P(-p,0,-s*p),P(0,q,0),P(p,0,s*p),P(-p,0,2*h0+s*p),P(0,q,2*h0),P(p,0,2*h0-s*p)]),
 '5-II-0':(lambda p,q,s:[P(-p,0,-s*p),P(0,q,0),P(p,0,s*p),P(-p,0,3*s*p),P(0,q,2*s*p)]),
 '5-III': (lambda r,s:[P(0,0,0),P(r,s,s),P(r+s,r+s,2*s),P(s,r,s),P((r+2*s)/2,(r+2*s)/2,(r+2*s)/2)]),
 '5-IV':  (lambda r,s:[P(0,0,0),P(r+2*s,r+2*s,r+2*s),P(r+s,2*s,r+s),P(s,s,r),P(2*s,r+s,r+s)]),
 '5-VI-1':(lambda k:[P(-1,0,0),P(-R(1,2),R(1,2),R(1,2)),P(-R(1,2),-R(1,2),R(1,2)),P(0,0,0),P(k/2,R(1,2),R(1,2)),P(-k/2,-R(1,2),R(1,2))]),
 '5-VIII-1':(lambda h,c,W:[P(0,0,0),P(0,h,0),P(h*c,0,h),P(W/2-h*c/2,0,0),P(W/2+h*c/2,h,0),P(W/2-h*c/2,0,h)]),
 '5-VIII-0':(lambda h,c:[P(0,0,0),P(0,h,0),P(h*c,0,h),P(h*c,0,0),P(2*h*c,h,0)]),
 '5-IX':  (lambda a:[P(-1,1-a,-1),P(1,a-1,-1),P(0,0,0),P(-1,-1,-1),P(1,-1,-1)]),
 '5-X':   (lambda t:[P(1-t,1+t,1-t),P(1+t,1-t,t-1),P(0,0,0),P(0,2,0),P(1,1,-1)]),
 '5-XI':  (lambda a,l:[P(0,0,0),P((1-l)/2,(1-l)*r3/2,2*a*(1-l)),P(0,0,3*a/2),P(1,0,a),P(R(3,4),r3/4,3*a/2),P(1-l,0,a+2*a*l)]),
 '5-XII': (lambda a,h:[P(0,0,0),P(1,0,a),P(R(1,2),r3/2,2*a),P(0,0,3*a+h),P(1,0,a+h),P(R(1,2),r3/2,2*a+h)]),
 '5-XIII-1':(lambda a,h,k:[P(0,0,0),P(1,0,a),P(R(1,2),r3/2,2*a),P(0,0,(3*a+h)/2),P(1,0,a+h-k),P(R(1,2),r3/2,2*a+k)]),
 '5-XIII-0':(lambda a,h:[P(0,0,0),P(1,0,a),P(R(1,2),r3/2,2*a),P(0,0,(3*a+h)/2),P(1,0,a+h)]),
 '5-XIV-1':(lambda p,q,f:[P(0,0,0),P(1,0,p),P(R(1,2),r3/2,p+q),P(0,0,2*p+q+f),P(1,0,2*p+2*q+f),P(R(1,2),r3/2,p+q+f)]),
 '5-XIV-0':(lambda p,q:[P(0,0,0),P(1,0,p),P(R(1,2),r3/2,p+q),P(0,0,2*p+q),P(1,0,2*p+2*q)]),
}
# endpoint cases: (family, label, generic args at the end) ; generic values chosen inside the remaining open range;
# each case evaluated at two different generic points
X=S.symbols('X')
cases = [
 ('5-I','b1 = 0',[(0,R(2,7),R(3,5),R(1,3),R(2,9),R(5,4)),(0,-R(1,3),R(7,5),R(4,3),-R(1,9),R(3,4))]),
 ('5-I','c2 = 0',[(R(3,2),R(2,7),0,R(1,3),R(2,9),R(5,4)),(R(5,7),-R(1,3),0,R(4,3),-R(1,9),R(3,4))]),
 ('5-I','d3 = 0',[(R(3,2),R(2,7),R(3,5),R(1,3),R(2,9),0),(R(5,7),-R(1,3),R(7,5),R(4,3),-R(1,9),0)]),
 ('5-II-1','p = 0',[(0,R(3,2),R(2,3),R(5,4)),(0,R(1,3),R(7,2),R(1,9))]),
 ('5-II-1','q = 0',[(R(3,2),0,R(2,3),R(5,4)),(R(1,3),0,R(7,2),R(11,9))]),
 ('5-II-1','s = 0',[(R(3,2),R(4,3),0,R(5,4)),(R(1,3),R(5,2),0,R(1,9))]),
 ('5-II-1','h0 = s p',[(R(3,2),R(4,3),R(2,3),1),(R(1,3),R(5,2),R(7,2),R(7,6))]),
 ('5-II-0','p = 0',[(0,R(3,2),R(2,3)),(0,R(1,3),R(7,2))]),
 ('5-II-0','q = 0',[(R(3,2),0,R(2,3)),(R(1,3),0,R(7,2))]),
 ('5-II-0','s = 0',[(R(3,2),R(4,3),0),(R(1,3),R(5,2),0)]),
 ('5-III','r = s',[(R(3,2),R(3,2)),(-R(2,3),-R(2,3))]),
 ('5-III','r = -2s',[(-3,R(3,2)),(R(4,3),-R(2,3))]),
 ('5-IV','r = s',[(R(3,2),R(3,2)),(-R(2,3),-R(2,3))]),
 ('5-IV','r = -2s',[(-3,R(3,2)),(R(4,3),-R(2,3))]),
 ('5-VI-1','k = 0',[(0,),(0,)]),
 ('5-VI-1','k = 1',[(1,),(1,)]),
 ('5-VIII-1','h = 0',[(0,R(2,3),R(5,1)),(0,R(7,3),R(1,2))]),
 ('5-VIII-1','c = 0',[(R(3,2),0,R(5,1)),(R(1,3),0,R(1,2))]),
 ('5-VIII-1','W = 3hc',[(R(3,2),R(2,3),3),(R(1,3),R(7,3),R(7,3))]),
 ('5-VIII-0','h = 0',[(0,R(2,3)),(0,R(7,3))]),
 ('5-VIII-0','c = 0',[(R(3,2),0),(R(1,3),0)]),
 ('5-IX','a = 0',[(0,),(0,)]),
 ('5-IX','a = 2',[(2,),(2,)]),
 ('5-X','t = 0',[(0,),(0,)]),
 ('5-X','t = 1',[(1,),(1,)]),
 ('5-XI','a = 0',[(0,R(1,3)),(0,R(5,7))]),
 ('5-XI','l = 0',[(R(2,3),0),(R(7,2),0)]),
 ('5-XI','l = 1',[(R(2,3),1),(R(7,2),1)]),
 ('5-XII','a = 0',[(0,R(5,3)),(0,R(2,7))]),
 ('5-XII','h = 0',[(R(2,3),0),(R(7,2),0)]),
 ('5-XIII-1','a = 0',[(0,R(5,3),R(1,2)),(0,R(2,7),R(1,5))]),
 ('5-XIII-1','h = 0 (so k = 0)',[(R(2,3),0,0),(R(7,2),0,0)]),
 ('5-XIII-1','k = 0',[(R(2,3),R(5,3),0),(R(7,2),R(2,7),0)]),
 ('5-XIII-1','k = h',[(R(2,3),R(5,3),R(5,3)),(R(7,2),R(2,7),R(2,7))]),
 ('5-XIII-0','a = 0',[(0,R(5,3)),(0,R(2,7))]),
 ('5-XIII-0','h = 0',[(R(2,3),0),(R(7,2),0)]),
 ('5-XIV-1','p = 0',[(0,R(5,3),R(1,2)),(0,R(2,7),R(9,4))]),
 ('5-XIV-1','q = 0',[(R(5,3),0,R(1,2)),(R(2,7),0,R(9,4))]),
 ('5-XIV-1','f = 0',[(R(5,3),R(1,2),0),(R(2,7),R(9,4),0)]),
 ('5-XIV-0','p = 0',[(0,R(5,3)),(0,R(2,7))]),
 ('5-XIV-0','q = 0',[(R(5,3),0),(R(2,7),0)]),
]
def distinct(pts):
    out=[]
    for p in pts:
        if not any(S.simplify(p-q)==S.zeros(3,1) for q in out): out.append(p)
    return out
def dim(pts):
    if len(pts)==1: return 0
    M=S.Matrix.hstack(*[p-pts[0] for p in pts[1:]]); return M.rank(simplify=True)
def sgn(x):
    x=S.radsimp(S.expand(x))
    if S.simplify(x)==0: return 0
    v=S.N(x,60); return 1 if v>0 else -1
def facets(pts):
    F=[]
    for a,b,c in itertools.combinations(range(len(pts)),3):
        n=(pts[b]-pts[a]).cross(pts[c]-pts[a])
        if S.simplify(n.norm())==0: continue
        sg=[sgn(n.dot(p-pts[a])) for p in pts]
        if all(x>=0 for x in sg) or all(x<=0 for x in sg):
            on=frozenset(i for i,x in enumerate(sg) if x==0)
            if on not in F: F.append(on)
    return F
def extreme(pts,F):
    # in 3D a point is a vertex iff it is the intersection of the facets through it: lies on >=3 facets with
    # independent normals; simpler: vertex iff it is not in the relative interior of an edge/face; check via facet count
    V=[]
    for i in range(len(pts)):
        fs=[f for f in F if i in f]
        if len(fs)>=3: V.append(i)
    return V
def sq(u): return S.simplify(u.dot(u))
def congruent(A,B):
    if len(A)!=len(B): return False
    for perm in itertools.permutations(range(len(B))):
        if all(S.simplify(sq(A[i]-A[j])-sq(B[perm[i]]-B[perm[j]]))==0 for i in range(len(A)) for j in range(i+1,len(A))): return True
    return False
def is_prism(V,F):
    tri=[f for f in F if len(f)==3]
    if len(V)!=6 or len(F)!=5 or len(tri)!=2: return False
    A=[V[i] for i in sorted(tri[0])]; B=[V[i] for i in sorted(tri[1])]
    for perm in itertools.permutations(B):
        d=perm[0]-A[0]
        if all(S.simplify(perm[i]-A[i]-d)==S.zeros(3,1) for i in range(3)): return True
    return False
res=[]; agree=[]
for fam,lab,args in cases:
    outs=[]
    for a in args:
        a=tuple(S.sympify(x) for x in a)   # exact: no Python float from int/int
        pts=distinct(D[fam](*a)); d=dim(pts)
        if d<3: outs.append((d,None)); continue
        F=facets(pts); Vi=extreme(pts,F); V=[pts[i] for i in Vi]; F2=facets(V)
        kind={4:'tetrahedron',5:'pentahedron'}.get(len(F2),'%d faces'%len(F2))
        if kind=='pentahedron':
            kind += ' (%s)'%('triangular prism' if is_prism(V,F2) else '%d corners, faces %s'%(len(V),sorted(len(f) for f in F2)))
        outs.append((d,kind,V,F2))
    res.append((fam,lab,outs))
    agree.append(all((o[0],o[1])==(outs[0][0],outs[0][1]) for o in outs))
    print(fam,'|',lab,'|','; '.join('dim %d %s'%(o[0],o[1] or '') for o in outs),flush=True)
import pickle; pickle.dump([(f,l,[(o[0],o[1],[list(v) for v in o[2]] if len(o)>2 else None) for o in os_]) for f,l,os_ in res],open('ends.pkl','wb'))
same_ok=[]
def same(A,B):
    A=distinct(A);B=distinct(B)
    return len(A)==len(B) and all(any(S.simplify(a-b)==S.zeros(3,1) for b in B) for a in A)
a,h,p,q,s,c=R(2,3),R(5,3),R(3,2),R(4,3),R(2,3),R(2,3)
r_=same(D['5-II-1'](p,q,s,s*p), D['5-II-0'](p,q,s)); same_ok.append(r_); print('5-II-1 h0=sp == 5-II-0:', r_)
r_=same(D["5-VI-1"](S.Integer(1)), [P(-1,0,0),P(-R(1,2),R(1,2),R(1,2)),P(-R(1,2),-R(1,2),R(1,2)),P(0,0,0),P(R(1,2),R(1,2),R(1,2))]); same_ok.append(r_); print('5-VI-1 k=1 == 5-VI-0:', r_)
r_=same(D['5-VIII-1'](h,c,3*h*c), D['5-VIII-0'](h,c)); same_ok.append(r_); print('5-VIII-1 W=3hc == 5-VIII-0:', r_)
r_=same(D['5-XIII-1'](a,h,0), D['5-XIII-0'](a,h)); same_ok.append(r_); print('5-XIII-1 k=0 == 5-XIII-0:', r_)
r_=same(D['5-XIV-1'](p,q,0), D['5-XIV-0'](p,q)); same_ok.append(r_); print('5-XIV-1 f=0 == 5-XIV-0:', r_)
for aa,hh in [(R(2,3),R(5,3)),(R(7,2),R(2,7))]:
    A=distinct(D['5-XIII-1'](aa,hh,hh)); B=distinct(D['5-XIII-0'](aa,hh))
    print('5-XIII-1 k=h congruent to 5-XIII-0 (a,h)=',aa,hh,':',congruent(A,B))
ok = all(agree) and all(same_ok) and len(same_ok) == 5
print('FINAL ok' if ok else 'FINAL FAIL (samples disagree or a reduction failed)')
