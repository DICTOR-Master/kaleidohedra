import json, itertools, sys
d=json.load(open(sys.argv[1]))
V=[tuple(v) for v in d['vertices']]; L=d['lattice_rows']
pts=[p for p in itertools.product(range(-3,4),repeat=3) if len({c%2 for c in p})==1]
def inside(p):x,y,z=p;return 0<=x+y<=2 and 0<=x-y<=2 and 0<=x+z<=2 and x-z<=2
P=[p for p in pts if inside(p)]
d2=lambda a,b:sum((x-y)**2 for x,y in zip(a,b))
cells=[t for t in itertools.combinations(P,4) if sorted(d2(a,b) for a,b in itertools.combinations(t,2))==[3,3,3,3,4,4]]
assert len(cells)==5
def ap(M,t,p): return tuple(sum(M[i][j]*p[j] for j in range(3))+t[i] for i in range(3))
copies={}
R=range(-6,7)
for k,g in enumerate(d['motions']):
    for a,b,c in itertools.product(range(-12,13),range(-12,13),range(-3,4)):
        sh=tuple(a*L[0][i]+b*L[1][i]+c*L[2][i] for i in range(3))
        cs=[tuple(sorted(ap(g['matrix'],tuple(g['translation'][i]+sh[i] for i in range(3)),p) for p in cell)) for cell in cells]
        if all(abs(x)<=14 for cc in cs for p in cc for x in p): copies[(k,a,b,c)]=cs
def bdry(cs):
    cnt={}
    for c in cs:
        for tr in itertools.combinations(c,3): cnt[tr]=cnt.get(tr,0)+1
    return {tr for tr,n in cnt.items() if n==1}
def plane(tr):
    a,b,c=tr; u=[b[i]-a[i] for i in range(3)]; v=[c[i]-a[i] for i in range(3)]
    n=(u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0])
    from math import gcd
    g=gcd(gcd(abs(n[0]),abs(n[1])),abs(n[2])); n=tuple(x//g for x in n)
    if next(x for x in n if x)<0: n=tuple(-x for x in n)
    return (n,sum(n[i]*a[i] for i in range(3)))
B={k:bdry(cs) for k,cs in copies.items()}
owner={}
for k,bs in B.items():
    for tr in bs: owner.setdefault(tr,[]).append(k)
for k0 in range(6):
    A=(k0,0,0,0); faces={}
    for tr in B[A]: faces.setdefault(plane(tr),set()).add(tr)
    assert all(len(owner[tr])==2 for tr in B[A]), "uncovered"; whole=0; touching=set()
    for pl,trs in faces.items():
        nb={o for tr in trs for o in owner[tr] if o!=A}
        touching|=nb
        if len(nb)==1:
            Bk=nb.pop(); Bf={tr for tr in B[Bk] if plane(tr)==pl}
            if Bf==trs: whole+=1
    # neighbours meeting in polygon = copies sharing at least one boundary triangle
    print(f"copy {k0}: faces {len(faces)}, whole-face contacts {whole}, copies sharing a face-triangle {len(touching)}")
