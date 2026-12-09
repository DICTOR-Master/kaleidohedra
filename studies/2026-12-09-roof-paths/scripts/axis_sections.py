import itertools, math, sympy as sp
r5=sp.sqrt(5); p=(1+r5)/2
V=[sp.Matrix(v) for v in itertools.product((1,-1),repeat=3)]
for s1,s2 in itertools.product((1,-1),repeat=2):
    for c in range(3):
        w=[0, s1/p, s2*p]; V.append(sp.Matrix(w[-c:]+w[:-c]))
S=lambda x: sp.nsimplify(sp.radsimp(sp.expand(x)))
E2=S((2/p)**2); E=[(i,j) for i,j in itertools.combinations(range(20),2) if S((V[i]-V[j]).dot(V[i]-V[j]))==E2]
for name,n in (('3-fold (1,1,1)',sp.Matrix([1,1,1])),('5-fold (0,phi,1)',sp.Matrix([0,p,1])),('2-fold (1,0,0)',sp.Matrix([1,0,0]))):
    on=[i for i in range(20) if S(n.dot(V[i]))==0]; pts=[V[i] for i in on]
    for i,j in E:
        si,sj=S(n.dot(V[i])),S(n.dot(V[j]))
        if float(si)*float(sj)<0: t=S(si/(si-sj)); pts.append((V[i]+t*(V[j]-V[i])).applyfunc(S))
    c=sum(pts,sp.zeros(3,1))/len(pts); u=pts[0]-c; w=n.cross(u)
    pts=sorted(pts,key=lambda q: math.atan2(float((q-c).dot(w)),float((q-c).dot(u)))); k=len(pts)
    sides=[S((pts[(j+1)%k]-pts[j]).dot(pts[(j+1)%k]-pts[j])) for j in range(k)]
    ang=[round(math.degrees(math.acos(float((pts[j-1]-pts[j]).dot(pts[(j+1)%k]-pts[j])/sp.sqrt((pts[j-1]-pts[j]).dot(pts[j-1]-pts[j])*(pts[(j+1)%k]-pts[j]).dot(pts[(j+1)%k]-pts[j]))))),4) for j in range(k)]
    print(name, '| vertices on plane', len(on), '|', k, '-gon | squared sides', [str(s) for s in sides], '| angles', ang)
