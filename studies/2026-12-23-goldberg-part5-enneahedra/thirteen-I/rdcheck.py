import numpy as np, math
from scipy.spatial import ConvexHull
from overlay import hex_tiles
# heights from the solver: centre O class 0 -> 0, class (1/3,1/3) -> -d, class (2/3,2/3) -> -2d (upper-cell centres)
d=1/math.sqrt(8); H=math.sqrt(2); v=np.array([0.0,1.0])
T,L=hex_tiles(); Linv=np.linalg.inv(L)
def f(x):
    # piecewise affine: evaluate via the three-class heights on the overlay; use min over the 3 cap planes (concave top)
    c=Linv@np.asarray(x); k=int(round(((c[0]+c[1])%1)*3))%3   # class of a vertex point
    return [0,-2*d,-d][k]
P=[(math.cos(math.radians(30+60*k)),math.sin(math.radians(30+60*k))) for k in range(6)]+[(0.0,0.0)]
pts=[]
for x in P:
    pts.append((x[0],x[1],f(x))); pts.append((x[0],x[1],f((x[0]+v[0],x[1]+v[1]))-H))
pts=np.array(pts); hull=ConvexHull(pts)
eq=np.round(hull.equations,6); planes={tuple(e) for e in eq}
V=set(map(tuple,np.round(pts[hull.vertices],6)))
lens=sorted(set(round(np.linalg.norm(pts[a]-pts[b]),6) for s in hull.simplices for a,b in [(s[0],s[1]),(s[1],s[2]),(s[0],s[2])]))
print('faces',len(planes),'vertices',len(V),'volume',round(hull.volume,6))
# RD with circumradius-1 hexagon along [111]: scale s = 1/sqrt(8/3); RD (vertices (±1,±1,±1),(±2,0,0)..) volume 16
print('RD volume at this scale', round(16*(1/math.sqrt(8/3))**3,6))
# all faces rhombi? edge lengths of face polygons
import itertools
for e in list(planes)[:12]:
    n=np.array(e[:3]); onf=[p for p in pts if abs(n@p+e[3])<1e-6]
    onf=np.unique(np.round(onf,6),axis=0)
    print(len(onf), np.round(n,4))
