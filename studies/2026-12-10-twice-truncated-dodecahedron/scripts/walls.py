import numpy as np, itertools
from scipy.spatial import ConvexHull
from shapely.geometry import Polygon
p=(1+5**.5)/2
V=[np.array(v,float) for v in itertools.product((-1,1),repeat=3)]
for a in (-1,1):
    for b in (-1,1): V+=[np.array(v,float) for v in ((0,a*p,b/p),(b/p,0,a*p),(a*p,b/p,0))]
V=np.array(V)
def roof_faces(k,s):
    P=V[s*V[:,k]>=1-1e-12]; h=ConvexHull(P); F={}
    for eq,sm in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,8)),set()).update(sm)
    out=[]
    for key,vs in F.items():
        n=np.array(key[:3])
        if abs(abs(n[k])-1)<1e-9: continue
        Q=P[list(vs)].copy(); Q[:,k]=2*s-Q[:,k]          # folded in
        out.append(Q)
    return out
faces=[(k,s,Q) for k in range(3) for s in (1,-1) for Q in roof_faces(k,s)]
print("folded-in faces:", len(faces))
planes={}
for k,s,Q in faces:
    n=np.cross(Q[1]-Q[0],Q[2]-Q[0]); n/=np.linalg.norm(n); n*=np.sign(n[np.argmax(np.abs(n)>1e-9)]); d=round(float(n@Q[0]),7)
    planes.setdefault((tuple(np.round(n,7)),d),[]).append((k,s,Q))
print("distinct planes:", len(planes), " faces per plane:", sorted(len(v) for v in planes.values()))
walls=flaps=0; kinds=set()
for (n,d),L in planes.items():
    n=np.array(n); a=np.cross(n,[1,0,0]) if abs(n[0])<.9 else np.cross(n,[0,1,0]); a/=np.linalg.norm(a); b=np.cross(n,a)
    polys=[Polygon([(q@a,q@b) for q in Q]).convex_hull for _,_,Q in L]
    if len(polys)==2:
        A,B=polys; inter=A.intersection(B).area; small=min(A.area,B.area)
        contained = abs(inter-small)<1e-9
        rest=(A.symmetric_difference(B))
        walls += 1 if rest.geom_type=='Polygon' else len(rest.geoms); flaps += 1 if inter>1e-9 else 0
        kinds.add((round(A.area,6),round(B.area,6),round(inter,6),contained, rest.geom_type, len(list(rest.exterior.coords))-1 if rest.geom_type=='Polygon' else None))
print("per plane (area A, area B, overlap, smaller inside larger, wall shape, wall corners):", kinds)
print("real walls:", walls, " flaps (zero thickness):", flaps)
