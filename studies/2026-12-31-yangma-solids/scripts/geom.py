# exact hull data for the 19 yangma solids (integer corners)
import json, itertools, sys
from fractions import Fraction as Fr
from math import gcd
import sympy as sp
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(a,b): return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def red(n):
    g=0
    for x in n: g=gcd(g,abs(x))
    return tuple(x//g for x in n)
def hull(P):
    P=[tuple(p) for p in P]; F={}
    for a,b,c in itertools.combinations(P,3):
        n=cross(sub(b,a),sub(c,a))
        if n==(0,0,0): continue
        n=red(n); d=dot(n,a); s=[dot(n,p)-d for p in P]
        if all(x<=0 for x in s): pass
        elif all(x>=0 for x in s): n=tuple(-x for x in n); d=-d
        else: continue
        F[n]=d
    faces=[]
    for n,d in F.items():
        vs=[p for p in P if dot(n,p)==d]
        # order cyclically: drop points not extreme within face
        faces.append((n,d,vs))
    # vertices: on >=3 faces with independent normals
    V=[p for p in P if sum(1 for n,d,_ in faces if dot(n,p)==d)>=3]
    faces=[(n,d,[p for p in vs if p in V]) for n,d,vs in faces]
    return V,faces
def edges(V,faces):
    E=set()
    for (n1,d1,v1),(n2,d2,v2) in itertools.combinations(faces,2):
        c=[p for p in v1 if p in v2]
        if len(c)==2: E.add(tuple(sorted(c)))
    return E
def vol(V,faces):
    c=tuple(Fr(sum(p[i] for p in V),len(V)) for i in range(3)); tot=Fr(0)
    for n,d,vs in faces:
        # order face vertices around
        cen=tuple(Fr(sum(p[i] for p in vs),len(vs)) for i in range(3))
        import math
        e1=sub(vs[0],cen); e2=cross(n,e1)
        vs=sorted(vs,key=lambda p: math.atan2(float(dot(sub(p,cen),e2)),float(dot(sub(p,cen),e1))))
        for i in range(1,len(vs)-1):
            a,b,cc=vs[0],vs[i],vs[i+1]
            tot+=abs(Fr(dot(sub(a,c),cross(sub(b,c),sub(cc,c)))))/6
    return tot
def info(P):
    V,F=hull(P); E=edges(V,F)
    deg={v:sum(1 for e in E if v in e) for v in V}
    fs=sorted((len(vs) for _,_,vs in F),reverse=True)
    def form(L):
        m=max(L); return ''.join(str(L.count(k)) for k in range(m,2,-1))
    dih={}
    for (n1,d1,v1),(n2,d2,v2) in itertools.combinations(F,2):
        c=tuple(sorted(p for p in v1 if p in v2))
        if len(c)==2:
            ang=sp.acos(sp.Rational(-dot(n1,n2))/sp.sqrt(dot(n1,n1)*dot(n2,n2)))
            dih[c]=sp.nsimplify(ang/sp.pi) if (ang/sp.pi).is_rational else ang
    lens=sorted(dot(sub(*e),sub(*e)) for e in E)
    return dict(V=V,F=F,E=E,nf=len(F),nv=len(V),ne=len(E),faceform=form(fs),vertform=form(sorted(deg.values(),reverse=True)),vol=vol(V,F),dih=dih,len2=lens)
if __name__=='__main__':
    S=json.load(open(sys.argv[1]))
    for s in S:
        I=info(s['corners'])
        dset={}
        for e,a in I['dih'].items():
            k=str(sp.deg(a*sp.pi)) if isinstance(a,sp.Rational) else str(a)
            dset[k]=dset.get(k,0)+1
        print(s['id'],'F',I['nf'],'V',I['nv'],'E',I['ne'],'formula',I['faceform']+'-'+I['vertform'],'vol',I['vol'],'yangmas',I['vol']*3,'| len2',I['len2'],'| dihedrals',dset)
