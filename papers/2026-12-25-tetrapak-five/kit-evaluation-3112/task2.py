import sys, itertools, json
sys.path.insert(0, sys.argv[1]); kitdir=sys.argv[2]
from exact import *
from fractions import Fraction as Fr
Z=K(0)
five_lean=[(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(2,0,0)]
V5,F5,H5=polytope(five_lean)
fv5,sig5,E5=fvec(F5,len(V5))
print("five (Lean):",fv5,sig5,"volume",volume(V5,F5))
# edge lengths^2 and dihedral cos^2 per edge
def nrm2(u): return dot(u,u)
for (a,b) in sorted(E5):
    fs=[k for k,f in enumerate(F5) if a in f and b in f]
    n1,n2=H5[fs[0]][0],H5[fs[1]][0]
    c=dot(n1,n2); cos2=c*c/(nrm2(n1)*nrm2(n2))
    # interior dihedral: angle between outward normals is pi - theta; sign of c tells
    print("  edge",V5[a],V5[b],"len^2",nrm2(sub(V5[a],V5[b])),"cos(outer normals)^2",cos2,"sign",c.sign())
# kit solid and mapping (x,y,z)->(z,x,y)
kit=json.load(open(kitdir+"/solid.json"))
Vk=[tuple(v) for v in kit["vertices"]]
M=lambda p:(p[2],p[0],p[1])
print("kit->Lean by (x,y,z)->(z,x,y) maps corners onto five corners:", sorted(M(p) for p in Vk)==sorted(five_lean))
table={(0,0,0):(0,0,0),(0,0,2):(2,0,0),(0,2,0):(0,0,2),(-1,-1,1):(1,-1,-1),(-1,1,1):(1,-1,1),(1,-1,1):(1,1,-1),(1,1,1):(1,1,1)}
print("README table agrees with that rotation:", all(M(k)==v for k,v in table.items()), "det of map = +1 (cyclic permutation)")
# kit faces vs hull
Vk2,Fk,Hk=polytope(Vk)
print("kit faces as listed match hull facets:", sorted(sorted(tuple(Vk[i]) for i in f) for f in kit["faces"])==sorted(sorted(tuple(map(lambda x:int(x.a),Vk2[i])) for i in f) for f in Fk))
# parallelepiped in Lean coords: 0<=x+y<=2, 0<=x-y<=2, 0<=x+z<=2 ; five adds x-z<=2
cuts=[((-1,-1,0),0),((1,1,0),2),((-1,1,0),0),((1,-1,0),2),((-1,0,-1),0),((1,0,1),2)]
PV,PF,PH=polytope([],()) if False else (None,None,None)
Hp=[(vec(n),K(d)) for n,d in cuts]
Pv=vertices_from_planes(Hp); print("parallelepiped corners",sorted(tuple(int(x.a) for x in p) for p in Pv))
Pvv,Pff,_=polytope(Pv); print("parallelepiped volume",volume(Pvv,Pff))
cut=[p for p in Pv if (p[0]-p[2]).sign()>0]; pass
tet=[p for p in Pv if (p[0]-p[2]-2).sign()>=0]
print("corner tetra corners (x-z>=2):",[tuple(int(x.a) for x in p) for p in tet])
Tv,Tf,_=polytope(tet); print(" its volume",volume(Tv,Tf)," edges^2",sorted(nrm2(sub(a,b)).a for a,b in itertools.combinations(Tv,2)))
FiveFromP=vertices_from_planes(Hp+[(vec((1,0,-1)),K(2))])
print("parallelepiped ∩ {x-z<=2} corners == five corners:",set(FiveFromP)==set(vec(p) for p in five_lean))
print("Lean InFive is exactly these 7 inequalities: 0<=x+y,0<=x-y,0<=x+z,x-y<=2,x+y<=2,x-z<=2,x+z<=2")
# six tetrapaks in parallelepiped: bcc points in P, tetrapak cells
pts=[p for p in itertools.product(range(-3,4),repeat=3) if len({c%2 for c in p})==1 and all((dot(n,vec(p))-d).sign()<=0 for n,d in Hp)]
cells=[t for t in itertools.combinations(pts,4) if sorted(sum((a[i]-b[i])**2 for i in range(3)) for a,b in itertools.combinations(t,2))==[3,3,3,3,4,4]]
print("bcc points in parallelepiped",len(pts),"tetrapak 4-sets",len(cells))
# which tetrapak sets have disjoint interiors and fill: try exact cover by volume via sampling barycentres? do exact: choose 6 with total vol 4 and pairwise interior-disjoint (separating plane check)
def tetH(t): v,f,h=polytope(t); return h
def disjoint(t1,t2):
    for n,d in tetH(t1)+tetH(t2):
        a=[(dot(n,vec(p))-d) for p in t1]; b=[(dot(n,vec(p))-d) for p in t2]
        if (all(x.sign()<=0 for x in a) and all(x.sign()>=0 for x in b)) or (all(x.sign()>=0 for x in a) and all(x.sign()<=0 for x in b)): return True
    return False
sols=[c for c in itertools.combinations(cells,6) if all(disjoint(a,b) for a,b in itertools.combinations(c,2))]
print("sets of 6 interior-disjoint tetrapaks in the parallelepiped (vol 6*2/3=4 = vol P, so a dissection):",len(sols))
for s in sols: print("  contains the corner tetra:", tuple(sorted(tuple(int(x.a) for x in p) for p in tet)) in [tuple(sorted(c)) for c in s])
