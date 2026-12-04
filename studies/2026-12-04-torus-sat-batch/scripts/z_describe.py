import json, numpy as np, itertools
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
A=np.array([[1,.5,0],[0,3**.5/2,0],[0,0,(2/3)**.5]])@np.diag([1/3,1/3,1/4])
d=json.load(open("data/z_clusters.json"))
for k,cl in enumerate(d["classes"]):
    V=np.array([[float(Fr(x)) for x in p] for p in cl["V"]])@A.T
    h=ConvexHull(V); fs={}
    for eq,s in zip(h.equations,h.simplices): fs.setdefault(tuple(np.round(eq,6)),set()).update(s)
    tris=[sorted(f) for f in fs.values() if len(f)==3]; quads=[f for f in fs.values() if len(f)==4]
    n1,n2=[(lambda t: np.cross(V[t[1]]-V[t[0]],V[t[2]]-V[t[0]])/np.linalg.norm(np.cross(V[t[1]]-V[t[0]],V[t[2]]-V[t[0]])))(t) for t in tris]; print("  |n1.n2| =", round(float(abs(n1@n2)),9), " triangle 2 - triangle 1 by side edges: translate" if False else "")
    E=set(); Q=[]
    for e,f in fs.items():
        f=list(f); c=V[f].mean(0); n=np.array(e[:3]); u=V[f[0]]-c; w=np.cross(n,u)
        f.sort(key=lambda i: np.arctan2((V[i]-c)@w,(V[i]-c)@u))
        if len(f)==4: Q.append(f)
        for i in range(len(f)): E.add(frozenset((f[i-1],f[i])))
    lat=[tuple(e) for e in E if len(set(e)&set(tris[0]))==1 and len(set(e)&set(tris[1]))==1]
    dirs=[(V[b]-V[a]) if a in tris[0] else (V[a]-V[b]) for a,b in lat]
    par=all(np.linalg.norm(np.cross(dirs[0],x))<1e-9 for x in dirs)
    print("class", k, cl["pieces"], "pieces; triangles parallel:", abs(abs(n1@n2)-1)<1e-9, "; side edges parallel:", par)
    print("  triangle sides", [sorted(round(float(np.linalg.norm(V[a]-V[b])),4) for a,b in itertools.combinations(t,2)) for t in tris])
    print("  side edges", sorted(round(float(np.linalg.norm(x)),4) for x in dirs), "angle to triangle-1 normal", [round(float(np.degrees(np.arccos(min(1,abs(n1@x)/np.linalg.norm(x))))),3) for x in dirs])
    print("  quads (sides in order)", [[round(float(np.linalg.norm(V[q[i]]-V[q[(i+1)%4]])),4) for i in range(4)] for q in Q])
    for q in Q:
        s=[V[q[(i+1)%4]]-V[q[i]] for i in range(4)]
        print("   quad parallel pairs:", [bool(np.linalg.norm(np.cross(s[i],s[i+2]))<1e-9) for i in (0,1)], "right angles:", [bool(abs(s[i]@s[(i+1)%4])<1e-9) for i in range(4)])
