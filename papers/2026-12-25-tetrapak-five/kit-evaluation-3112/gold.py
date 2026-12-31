import sys, itertools
sys.path.insert(0, sys.argv[1])
from exact import *
from fractions import Fraction as Fr
F=Fr; r3=R3
five=[(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(2,0,0)]
V5,F5,_=polytope(five); fv5,sig5,_=fvec(F5,7)
def G(*a): return [F(x) for x in a]
Q=[F(1,7),F(1,4),F(1,3),F(1,2),F(2,3),F(3,4),F(1),F(4,3),F(3,2),F(2),F(5,2),F(3)]
def prismpts(base,h,lat=(0,0)): return [(x,y,0) for x,y in base]+[(x+lat[0],y+lat[1],h) for x,y in base]
# families: name -> list of (points, cuts)
fam={}
def add(n,pts,cuts=()): fam.setdefault(n,[]).append((pts,list(cuts)))
# 7-I-s on splayed pentagon
for a,pa,q,L,m,dx in itertools.product([F(1,2),F(1)],[F(1,4),F(1),F(2)],[F(1,2),F(1),F(2)],[F(1),F(2)],[F(0),F(1,4),F(1,2),F(1),F(2),F(5),F(-1,2),F(-2)],[F(0),F(1,2)]):
    p=a+pa; r=q*(2*p-a)/(p-a)
    pts=[(-p,q,0),(-a,0,0),(a,0,0),(p,q,0),(0,r,0),(-p+dx,q,L),(-a+dx,0,L),(a+dx,0,L),(p+dx,q,L),(dx,r,L)]
    add('7-I-s (all -s on splayed pentagon)',pts,[((-m,0,1),L/2-m*dx/2)])
for H,m in itertools.product([F(1,2),F(1),F(2)],[F(0),F(1,4),F(1,2),F(1),F(3,2),F(2),F(4),F(-1,2),F(-1)]):
    a,p,q,r,dx,L=F(1,2),F(1),F(1,2),F(3,2),F(0),H
    pts=[(-p,q,0),(-a,0,0),(a,0,0),(p,q,0),(0,r,0),(-p+dx,q,L),(-a+dx,0,L),(a+dx,0,L),(p+dx,q,L),(dx,r,L)]
    add('7-IX-s',pts,[((-m,0,1),L/2-m*dx/2)])
def t2(a2,b1,b2,l): return [(0,a2),(b1,b2),(b1-l*(2+b1),b2+l*(a2-b2)),(-1,-a2),(b1-l*(2+b1)+1,-(b2+l*(a2-b2)))]
for H,k in itertools.product([F(1,2),F(1),F(2)],[F(0),F(1,4),F(1,2),F(1),F(2),F(4),F(-1,2),F(-1),F(-3)]):
    add('7-II-s',prismpts(t2(F(3,8),F(-1,4),F(5,8),F(1,2)),H),[((k,-k,1),H/2-F(5,8)*k)])
def t3(e,h): return [(K(0),K(0),K(0)),(K(e/2-1),-r3*(e/2),K(0)),(K(F(-1,2)),-r3/2,K(0)),(K(F(1,2)),-r3/2,K(0)),(K(e/2+F(1,2)),r3*(e/2)-r3/2,K(0))]
def lift(P,h): return P+[(x,y,K(h)) for x,y,_ in P]
for h,m in itertools.product([F(1,2),F(1),F(2)],[F(0),F(1,4),F(1,2),F(2,3),F(1),F(3,2),F(2),F(4),F(-2,3),F(-1)]):
    add('7-III-s',lift(t3(F(1,2),h),h),[((-m*h if False else -m,0,1),h/2)])
    add('7-X drawn / 7-X-0 drawn (m=h)',lift(t3(F(1,2),h),h),[((m,0,1),h/2)])
for b2,h,m in itertools.product([F(0),F(-1,4)],[F(1,2),F(1),F(2)],[F(0),F(1,4),F(1,2),F(1),F(2),F(4),F(-1)]):
    add('7-IV-s',prismpts([(0,0),(F(1,2),b2),(1,0),(b2+1,1-F(1,2)),(-b2,F(1,2))],h),[((-m,0,1),h/2-m/2)])
for w,b,c,L,dx,m in itertools.product([F(1),F(1,2)],[F(1),F(1,2)],[F(1),F(1,3)],[F(1),F(2)],[F(0),F(1,2)],[F(1,4),F(1,2),F(1),F(2),F(5),F(-1)]):
    pts=[(w,0,0),(w,b,0),(0,b+c,0),(-w,b,0),(-w,0,0),(w+dx,0,L),(w+dx,b,L),(dx,b+c,L),(-w+dx,b,L),(-w+dx,0,L)]
    add('7-X',pts,[((-m,0,1),L/2-m*dx/2)])
for s,t,u in itertools.product([F(1),F(1,2)],[F(1),F(1,3)],[F(1),F(2)]):
    add('7-X-0 (reconstruction)',[(-s,0,0),(-2*s,t,0),(-s,2*t,0),(s,0,2*u),(-s,0,2*u),(0,3*t,2*u),(s,2*t,2*u),(-2*s,t,2*u),(0,3*t,u)])
def hexP(w,b,c,L,dx): return [(0,b+c,0),(w,b,0),(w,-b,0),(0,-(b+c),0),(-w,-b,0),(-w,b,0),(dx,b+c,L),(w+dx,b,L),(w+dx,-b,L),(dx,-(b+c),L),(-w+dx,-b,L),(-w+dx,b,L)]
for w,b,c,L,dx in itertools.product([F(1),F(1,2)],[F(1),F(1,2)],[F(1),F(1,3)],[F(1),F(2)],[F(0),F(1,2),F(-1)]):
    add('7-XI',hexP(w,b,c,L,dx),[((L,0,-(2*w+dx)),-(w*L))])
for w,b,c,L,tf in itertools.product([F(1),F(1,2)],[F(1),F(1,2)],[F(1),F(1,3)],[F(1),F(2)],[F(1,4),F(1,2),F(3,4),F(1),F(5,4),F(0)]):
    t=b*tf; add('7-XII / 7-XII-0 (t=b)',hexP(w,b,c,L,0),[((0,L,-2*t),-(t*L))])
def bee(H,u,t): return [(K(0),K(0),K(H+u)),(K(0),K(0),K(-t)),(K(F(1,2)),r3/2,K(H)),(K(F(1,2)),r3/2,K(t)),(K(F(-1,2)),r3/2,K(H-u)),(K(F(-1,2)),r3/2,K(0)),(K(-1),K(0),K(H)),(K(-1),K(0),K(t))]
for H,uf,tf in itertools.product([F(1,2),F(1),F(2)],[F(1,4),F(1,2),F(1)],[F(1,4),F(1,2),F(1)]):
    add('7-XIII / 7-XIII-0 (t=H)',bee(H,H*uf,H*tf))
aug=lambda g:[(-1,-g/2,0),(1,-g/2,0),(-1,g/2,0),(1,g/2,0),(0,(1+g)/2,0),(0,-((1+g)/2),0),(0,1+g/2,1),(0,-(1+g/2),1)]
for g in [F(0),F(1,4),F(1,2),F(1),F(2),F(3)]: add('7-XIV',aug(g))
DS=[(-1,0,0),(0,F(1,2),0),(0,F(-1,2),0),(1,0,0),(0,1,1),(0,-1,1)]
add('7-XIV-0',DS)
def rh(A,B,h,L): return [(A,0,0),(0,-B,0),(0,B,0),(-A,0,0),(A,0,L),(0,-B,L),(0,B,L),(-A,0,L),(A/2,-(B/2),L+h),(-(A/2),B/2,L+h),(A/2,B/2,L+h),(-(A/2),-(B/2),L+h),(0,0,L+2*h)]
for A,B,h,L in itertools.product([F(1),F(2)],[F(1),F(1,2)],[F(1,2),F(1),F(2)],[F(0),F(1,2),F(1),F(2)]):
    add('7-XV / 7-XV-0 (L=0)',rh(A,B,h,L),[((1,0,0),0)])
cube=[(x,y,z) for x in (0,1) for y in (0,1) for z in (0,1)]
for n in itertools.product(range(-2,3),repeat=3):
    if n==(0,0,0): continue
    add('7-XVI / 7-XVII (unit cube; affinely general)',cube,[(n,F(sum(n),2))])
def t18(p,q,H,a,u): return [(0,0,H+a),(0,0,-a),(p,0,0),(p,0,H),(-p,0,0),(-p,0,H),(0,q,0),(0,q,H),(0,-q,0),(0,-q,H),(p/2,q/2,H+u),(p/2,q/2,u-a),(-p/2,-q/2,H+u),(-p/2,-q/2,u-a),(p/2,-q/2,H+a-u),(p/2,-q/2,-u),(-p/2,q/2,H+a-u),(-p/2,q/2,-u)]
for p,q,H,a,uf in itertools.product([F(1),F(2)],[F(1),F(3,2)],[F(0),F(1,2),F(1),F(2)],[F(1),F(2)],[F(1,4),F(1,2),F(2,3)]):
    add('7-XVIII / 7-XVIII-0 (H=0)',t18(p,q,H,a,a*uf),[((-1,0,0),0),((0,-1,0),0)])
gab=lambda a,g1,g2:[(1,1,a),(1,-1,a),(-1,1,a),(-1,-1,a),(1,1,-a),(1,-1,-a),(-1,1,-a),(-1,-1,-a),(1,0,a+g1),(-1,0,a+g1),(0,1,-a-g2),(0,-1,-a-g2)]
for a,g1,g2 in itertools.product([F(1,2),F(1),F(2)],[F(0),F(1,2),F(1),F(2)],[F(0),F(1,2),F(1),F(2)]):
    add('7-XIX',gab(a,g1,g2),[((1,1,0),0)])
cellp=lambda a,b,h,L:[(a,b,0),(a,-b,0),(-a,b,0),(-a,-b,0),(a,b,L),(a,-b,L),(-a,b,L),(-a,-b,L),(a,0,L+h),(-a,0,L+h),(0,b,L+h),(0,-b,L+h),(0,0,L+2*h)]
for a,b,h,L in itertools.product([F(1),F(2)],[F(1),F(1,2)],[F(1,2),F(1),F(2)],[F(0),F(1,2),F(1),F(2)]):
    add('7-XX / 7-XX-0 (L=0)',cellp(a,b,h,L),[((1,0,0),0)])
add('7-XXI',[(2,1,0),(2,0,1),(2,F(1,2),F(-1,2)),(2,F(-1,2),F(1,2)),(F(3,2),F(3,2),0),(F(3,2),0,F(3,2)),(1,1,1),(1,1,-1),(1,-1,1),(0,0,0)])
TO=[]
for p in set(itertools.permutations((0,1,2))):
    for s in itertools.product((1,-1),repeat=2):
        TO.append(tuple(F(v) for v in p))
TO=list({tuple(sg*c for sg,c in zip(signs,pt)) for pt in [(2,1,0),(2,0,1),(1,2,0),(0,2,1),(1,0,2),(0,1,2)] for signs in itertools.product((1,-1),repeat=3)})
for t in [F(1,2),F(2,3),F(3,4),F(1),F(4,3),F(3,2),F(7,4),F(2),F(1,3),F(3)]:
    add('7-XXII / 7-XXII-0 (t=1/2)',TO,[((0,0,-1),0),((t,-1,0),0),((-1,-t,0),0)])
add('7-XXII-0 (Lean corners)',[(2,1,0),(1,2,0),(0,2,1),(-1,2,0),(0,1,2),(F(2,3),F(1,3),2),(F(-1,3),F(2,3),2),(0,0,2),(0,0,0)])
add('7-XXIII',[(-1,0,0),(0,F(1,2),0),(0,F(-1,2),0),(F(-1,2),F(1,2),F(1,2)),(0,F(3,4),F(1,2)),(F(-1,2),F(-1,2),F(1,2)),(0,F(-3,4),F(1,2)),(F(-3,4),0,F(1,2))])
add('7-XXIV',[(-1,0,0),(0,F(1,2),0),(0,F(-1,2),0),(0,1,1),(0,-1,1),(F(-1,2),0,1)])
TS=[F(0),F(1,4),F(1,2),F(1),F(2),F(4),F(-1,4),F(-1,2),F(-1),F(-2),F(-4),F(1,3),F(3)]
for t in TS: add('7-XXV',DS,[((1,t,0),0)])
for g,t in itertools.product([F(1,4),F(1),F(2)],TS): add('7-XXVI',aug(g),[((1,t,0),0)])
pin=lambda f,g,H:[(1-2*f,1,-H),(1,2*f-1,-H),(0,0,0),(1,1,0),(1,1-2*f,H),(1,1,-H-g),(1-2*f,1,-H-g),(1,2*f-1,-H-g),(0,0,-H-g)]
def pin6(f,g,H): return [(K(1-f/2),r3*(f/2),K(-H)),(K(F(1,2)+f/2),-r3/2+r3*(f/2),K(-H)),(K(0),K(0),K(0)),(K(1),K(0),K(0)),(K(1-f/2),-(r3*(f/2)),K(H)),(K(1),K(0),K(-H-g)),(K(1-f/2),r3*(f/2),K(-H-g)),(K(F(1,2)+f/2),-r3/2+r3*(f/2),K(-H-g)),(K(0),K(0),K(-H-g))]
def pin3(f,g,H): return [(K(1-3*f/2),r3*(f/2),K(-H)),(K(3*f/2-F(1,2)),r3*(f/2)-r3/2,K(-H)),(K(0),K(0),K(0)),(K(1),K(0),K(0)),(K(1-3*f/2),-(r3*(f/2)),K(H)),(K(1),K(0),K(-H-g)),(K(1-3*f/2),r3*(f/2),K(-H-g)),(K(3*f/2-F(1,2)),r3*(f/2)-r3/2,K(-H-g)),(K(0),K(0),K(-H-g))]
FS=[F(0),F(1,8),F(1,4),F(1,3),F(3,8),F(1,2)]; HS=[F(1,4),F(1,2),F(1),F(2)]
for f,H in itertools.product(FS,HS):
    add('7-XXVII',pin(f,0,H)); add('7-XXVIII',pin6(f,0,H)); add('7-XXIX',pin3(f,0,H))
    for g in [F(1,2),F(1),F(2)]:
        add('7-XXVII-1',pin(f,g,H)); add('7-XXVIII-1',pin6(f,g,H)); add('7-XXIX-1',pin3(f,g,H))
xxx=lambda a:[(K(F(1,3)),K(0),K(a/3)),(K(F(1,6)),r3/6,K(2*a/3)),(K(F(2,3)),K(0),K(2*a/3)),(K(F(1,3)),r3/3,K(4*a/3)),(K(F(5,6)),r3/6,K(4*a/3)),(K(F(2,3)),K(0),K(5*a/3)),(K(F(2,3)),r3/3,K(5*a/3)),(K(F(1,3)),K(0),K(7*a/3)),(K(F(1,3)),r3/3,K(7*a/3)),(K(F(1,6)),r3/6,K(8*a/3))]
xxxi=lambda a:[(K(F(1,3)),K(0),K(a/3)),(K(F(1,6)),r3/6,K(2*a/3)),(K(F(2,3)),K(0),K(2*a/3)),(K(F(2,3)),K(0),K(7*a/6)),(K(F(1,3)),K(0),K(4*a/3)),(K(F(1,3)),r3/3,K(4*a/3)),(K(F(5,6)),r3/6,K(4*a/3)),(K(F(1,6)),r3/6,K(5*a/3)),(K(F(2,3)),r3/3,K(5*a/3)),(K(F(1,3)),r3/3,K(11*a/6))]
for a in [F(1,4),F(1,2),F(1),F(3,2),F(2),F(3),F(1,10)]: add('7-XXX',xxx(a)); add('7-XXXI',xxxi(a))
HP=[(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(0,0,-2),(0,0,2)]
for lam in [F(1,4),F(1,2),F(1),F(2),F(3),F(1,10)]:
    add('7-XXXII',[tuple(c+(lam-1)/3*sum(p) for c in p) for p in HP])
for t in TS: add('7-XXXIII',HP,[((1,-1,t),0)])
cap=lambda L:[(-1,-1,0),(-1,-1,L),(-1,1,0),(-1,1,L),(1,-1,0),(1,-1,L),(1,1,0),(0,0,L+1),(1,1,L)]
for L,nm in [(1,'7-XXXIV'),(2,'7-XXXIV-1'),(4,'7-XXXIV-2')]:
    for t in TS: add(nm,cap(L),[((t,-1,0),0),((-1,-t,0),0)])
X35=[(1,-1,-1),(0,-1,-1),(1,-1,1),(0,-1,1),(1,1,1),(0,1,1),(0,0,2)]
add('7-XXXV',X35)
tot=0
import re
sel=re.compile(sys.argv[2]) if len(sys.argv)>2 else None
for nm,mem in fam.items():
    if sel and not sel.search(nm): continue
    types={}; n7=0; hits=[]
    for pts,cuts in mem:
        try: V,Fc,H=polytope(pts,cuts)
        except Exception as e: continue
        if len(Fc)!=7: continue
        n7+=1; fv,sig,_=fvec(Fc,len(V)); types[(fv,sig)]=types.get((fv,sig),0)+1
        if fv==fv5 and sig==sig5:
            isos=comb_isos(Fc,len(V),F5,7)
            if isos:
                aff=[p for p in isos if affine_map_ok(V,V5,p)]
                hits.append((len(isos),len(aff),[tuple(v) for v in V]))
    tot+=len(mem)
    print(f"{nm:44} members {len(mem):4} with 7 faces {n7:4} types {dict(sorted(types.items(),key=lambda x:-x[1]))}",flush=True)
    for h in hits[:3]: print("    COMBINATORIAL MATCH: isos",h[0],"affine isos",h[1],"corners",h[2])
    if hits: print("    matches",len(hits),"affine-equivalent members",sum(1 for h in hits if h[1]))
print("five:",fv5,sig5,"; members tested",tot)
