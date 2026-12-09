# Every plane through exactly 6 vertices of the regular dodecahedron (cube edge 2), central or not, with the hexagon's exact shape.
import itertools, math, sympy as sp
r5=sp.sqrt(5); p=(1+r5)/2
V=[sp.Matrix(v) for v in itertools.product((1,-1),repeat=3)]
for s1,s2 in itertools.product((1,-1),repeat=2):
    for c in range(3):
        w=[0, s1/p, s2*p]; V.append(sp.Matrix(w[-c:]+w[:-c]))
S=lambda x: sp.nsimplify(sp.radsimp(sp.expand(x)))
planes={}
for a,b,c in itertools.combinations(range(20),3):
    n=(V[b]-V[a]).cross(V[c]-V[a]); n=n.applyfunc(S)
    if all(x==0 for x in n): continue
    on=frozenset(i for i in range(20) if S(n.dot(V[i]-V[a]))==0)
    planes[on]=(n, S(n.dot(V[a])))
six=[(on,nd) for on,nd in planes.items() if len(on)==6]
out={}
for on,(n,d) in six:
    P=[V[i] for i in on]; c=sum(P,sp.zeros(3,1))/6
    u=P[0]-c; w=n.cross(u)
    P=sorted(P,key=lambda q: math.atan2(float((q-c).dot(w)),float((q-c).dot(u))))
    sides=tuple(S((P[(j+1)%6]-P[j]).dot(P[(j+1)%6]-P[j])) for j in range(6))
    ang=tuple(round(math.degrees(math.acos(float((P[j-1]-P[j]).dot(P[(j+1)%6]-P[j])/sp.sqrt((P[j-1]-P[j]).dot(P[j-1]-P[j])*(P[(j+1)%6]-P[j]).dot(P[(j+1)%6]-P[j]))))),6) for j in range(6))
    central = d==0
    nn=[float(x) for x in n]; L=math.sqrt(sum(x*x for x in nn)); nn=[abs(x)/L for x in nn]
    dist=abs(float(d))/L
    key=(central, tuple(sorted(str(s) for s in sides)), tuple(sorted(ang)))
    out.setdefault(key,[]).append((round(dist,6), [round(x,4) for x in sorted(nn)]))
for (central,sides,ang),lst in sorted(out.items(), key=lambda kv: (not kv[0][0], kv[0][1])):
    print('CENTRAL' if central else 'off-centre', '| planes:', len(lst), '| squared sides', sides, '| angles', ang, '| distance', lst[0][0], '| |normal| (sorted)', lst[0][1])
print('total 6-vertex planes:', len(six), '; edge^2 dodeca', S((2/p)**2))
