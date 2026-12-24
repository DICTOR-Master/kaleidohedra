# Search the cut-prism family for Goldberg's 13-I face formula: hexagons 1, pentagons 10, quadrilaterals 2,
# triangles 0; 32 edges; 21 vertices (one 4-valent). Cell = intersection of half-spaces:
# 5 vertical lateral planes of P moved out by c (base plane at 0), 4 top + 4 bottom roof planes through the
# top/bottom edges of P at height +-h with slope tan(theta) (sigma = +1 rises inward), 2 truncation planes |z| <= h + tau.
import numpy as np, itertools, json, math
from scipy.spatial import HalfspaceIntersection, ConvexHull
def pent(al):
    a=math.radians(al)/2; C=np.array([0,0.]); B=np.array([math.sin(a),-math.cos(a)]); D=B*[-1,1]
    u=B-C; A=B+np.array([u[1],-u[0]]); E=A*[-1,1]; return [C,B,A,E,D]
P=pent(133.5); cen=sum(P)/5
edges=[(P[i],P[(i+1)%5]) for i in range(5)]   # 0 CB,1 BA,2 AE base,3 ED,4 DC
N=[];Dd=[]
for p,q in edges:
    n=np.array([q[1]-p[1],-(q[0]-p[0])]); n/=np.linalg.norm(n)
    if n@cen>n@p: n=-n
    N.append(n); Dd.append(n@p)
def cell(t,h,c,tau,sig):
    H=[]
    for i in range(5):
        cc=0 if i==2 else c
        H.append([N[i][0],N[i][1],0,-(Dd[i]+cc)])          # n.x <= d + c
    for i in (0,1,3,4):
        # top: z <= h + sig*(d - n.x)*t  ->  sig*t*n.x + z - h - sig*t*d <= 0
        H.append([sig*t*N[i][0],sig*t*N[i][1],1,-h-sig*t*Dd[i]])
        H.append([sig*t*N[i][0],sig*t*N[i][1],-1,-h-sig*t*Dd[i]])
    H.append([0,0,1,-(h+tau)]); H.append([0,0,-1,-(h+tau)])
    H=np.array(H,float)
    try:
        hs=HalfspaceIntersection(H,np.array([cen[0],cen[1],0.0]))
    except Exception: return None
    V=hs.intersections
    try: hull=ConvexHull(V)
    except Exception: return None
    # merge coplanar facets
    eq=np.round(hull.equations,7); planes={}
    for k,s in enumerate(hull.simplices): planes.setdefault(tuple(eq[k]),set()).update(s)
    faces=[]
    for pl,vs in planes.items():
        faces.append(len(vs))
    Vn=len(hull.vertices); F=len(faces); E=Vn+F-2
    from collections import Counter
    return F,E,Vn,Counter(faces)
target=(13,32,21)
hits=[]
for sig in (1,-1):
  for t in (0.3,0.5,0.7,1.0,1.4,2.0,3.0):
    for h in (0.05,0.15,0.3,0.6):
      for c in (0,0.05,0.15,0.3):
        for tau in (0.05,0.1,0.2,0.4,0.8):
          r=cell(t,h,c,tau,sig)
          if r and r[:3]==target:
            hits.append(dict(sig=sig,t=t,h=h,c=c,tau=tau,faces=dict(r[3])))
print(len(hits)); [print(x) for x in hits[:15]]
json.dump(hits,open('hits13.json','w'))
from collections import Counter
seen=Counter(); ex={}
for sig in (1,-1):
  for t in (0.3,0.5,0.7,1.0,1.4,2.0,3.0):
    for h in (0.05,0.15,0.3,0.6):
      for c in (0,0.05,0.15,0.3):
        for tau in (0.05,0.1,0.2,0.4,0.8):
          r=cell(t,h,c,tau,sig)
          if r:
            k=(r[0],r[1],tuple(sorted(r[3].items())));seen[k]+=1; ex.setdefault(k,(sig,t,h,c,tau))
for k,v in sorted(seen.items(),key=lambda x:-x[1])[:25]: print(v,k,ex[k])
