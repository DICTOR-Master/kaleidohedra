# Float pilot (exploration only): regular hexagonal prism (side 1, height h) cut by two planes containing a horizontal axis
# through the centre, tilted +phi and -phi from horizontal; the four pieces: face counts by sides, edges, vertices, volumes,
# congruence (sorted edge lengths). Target Goldberg 8-XXX: 8 faces, 18 edges, 12 vertices, faces 3 tri, 1 quad, 1 pent, 3 hex.
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
def prism_hs(h):
    hs=[]
    for k in range(6):
        a=np.pi/6+k*np.pi/3; n=np.array([np.cos(a),np.sin(a),0]); hs.append([*n,-np.sqrt(3)/2])
    hs+= [[0,0,1,-h/2],[0,0,-1,-h/2]]; return hs
def piece(h, planes):
    hs=prism_hs(h)+planes
    hi=HalfspaceIntersection(np.array(hs),np.array([0,0,0])+interior(h,planes)); return hi.intersections
def interior(h,planes):
    # find a strictly interior point by LP-ish sampling
    rng=np.random.default_rng(0)
    for _ in range(20000):
        p=rng.uniform([-1,-1,-h/2],[1,1,h/2])
        if all(np.dot(a[:3],p)+a[3]<-1e-6 for a in prism_hs(h)+planes): return p
    raise RuntimeError
def faces(V):
    H=ConvexHull(V); eq=np.round(H.equations,7); groups={}
    for i,e in enumerate(eq): groups.setdefault(tuple(e),set()).update(H.simplices[i])
    fs=[len(g) for g in groups.values()]; nV=len(V); nF=len(fs); nE=nV+nF-2
    return sorted(fs), nV, nE, H.volume
def run(axis, h, phi):
    u=np.array(axis,float); u/=np.linalg.norm(u); w=np.cross([0,0,1],u)  # horizontal perpendicular
    n1=np.cos(phi)*np.array([0,0,1])-np.sin(phi)*w; n2=np.cos(phi)*np.array([0,0,1])+np.sin(phi)*w   # normals of the two planes
    out=[]
    for s1,s2 in itertools.product([1,-1],[1,-1]):
        planes=[[*(s1*n1),0],[*(s2*n2),0]]
        try: V=piece(h,planes)
        except Exception: return None
        out.append(faces(V))
    return out
res={}
for axis,name in [((1,0,0),'through corners'),((0,1,0),'through edge midpoints')]:
    for h in np.linspace(0.3,4,75):
        for phi in np.linspace(0.03,1.54,152):
            r=run(axis,h,phi)
            if not r: continue
            vols=[x[3] for x in r]; eqv=max(vols)-min(vols)<0.01*max(vols)
            for fs,nV,nE,vol in r:
                c=tuple(sorted({k:fs.count(k) for k in set(fs)}.items()))
                key=(name,c,nV,nE,eqv); res.setdefault(key,[]).append((round(h,2),round(phi,3)))
for k,v in sorted(res.items(),key=lambda kv:-len(kv[1])):
    if len(dict(k[1]))>0: print(k, len(v), v[:2])
