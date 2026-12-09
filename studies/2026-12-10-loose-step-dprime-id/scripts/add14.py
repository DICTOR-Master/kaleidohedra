import json, numpy as np, sys
from scipy.spatial import ConvexHull, HalfspaceIntersection
exec(open("search.py").read().split("# A Dancing copies")[0].replace("S=json.load(open(sys.argv[1]))","S=json.load(open('stations.json'))"))
def solid(P,dec=6):
    h=ConvexHull(P); F={}
    for eq,s in zip(h.equations,h.simplices): F.setdefault(tuple(np.round(eq,dec)),set()).update(s)
    idx={int(i):k for k,i in enumerate(h.vertices)}; V=P[h.vertices]; faces=[]
    for key,vs in F.items():
        n=np.array(key[:3]); vs=list(vs); c=P[vs].mean(0); u=P[vs[0]]-c; u/=np.linalg.norm(u); w=np.cross(n,u)
        vs.sort(key=lambda i: np.arctan2((P[i]-c)@w,(P[i]-c)@u)); faces.append([idx[int(i)] for i in vs])
    return {"v":np.round(V,9).tolist(),"f":faces}
bstar=(20/3-8*5**.5/3)**.5; lam=((25+11*5**.5)/40)**.5
hs=[[*u,-1] for u in u5]+[[*(-u),-1] for u in u5]+[[*u,-bstar] for u in u3]+[[*(-u),-bstar] for u in u3]
KS=lam*np.unique(np.round(HalfspaceIntersection(np.array(hs),np.zeros(3)).intersections,12),axis=0)
CS=lam*np.vstack([u5,-u5,bstar*u3,-bstar*u3])
# Dancing Sun at its closing scale (study frame = Dharma frame)
q=1/p; V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
    for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V); n=np.ones(3)/3**.5; H=V[np.abs(V@n-3**.5/3)<1e-6]-3**.5/3*n
def rot(ax,t):
    ax=np.array(ax,float);ax/=np.linalg.norm(ax);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
G=[np.eye(3)]; gens=[rot((0,p,1),2*np.pi/5),rot((1,1,1),2*np.pi/3)]
while True:
    add=[x for x in [a@b for a in G for b in gens] if not any(np.allclose(x,y) for y in G)]
    if not add: break
    for x in add:
        if not any(np.allclose(x,y) for y in G): G.append(x)
A=np.vstack([(g@(rot(n,np.arctan(3**.5*(5**.5-2)/3))@H.T)).T for g in G]); U=[]
for x in A:
    if not any(np.linalg.norm(x-y)<1e-9 for y in U): U.append(x)
U=np.array(U); hU=ConvexHull(U); pl={}
for e in hU.equations: pl.setdefault(tuple(np.round(e,6)),e)
DS=np.array([e[:3]/(-e[3]) for e in pl.values()])*(30**.5/6+6**.5/2)
J=json.load(open("full-cycle.json"))
J["st"]["KS"]=solid(KS); J["st"]["CS"]=solid(CS); J["st"]["DS"]=solid(DS,4)
# nesting checks on the render data: D' inside KS inside ID; O inside DS inside rTI (radii as a quick sanity check)
r=lambda k: max(np.linalg.norm(np.array(J["st"][k]["v"]),axis=1))
print("radii: KS %.4f CS %.4f DS %.4f | ID %.4f O %.4f rTI %.4f"%(r("KS"),r("CS"),r("DS"),r("ID"),r("O"),r("rTI")))
print("faces: KS",len(J["st"]["KS"]["f"]),"CS",len(J["st"]["CS"]["f"]),"DS",len(J["st"]["DS"]["f"]))
json.dump(J,open("full-cycle-14.json","w"))
