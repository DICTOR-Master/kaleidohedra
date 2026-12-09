import json, numpy as np
from scipy.spatial import ConvexHull
p=(1+5**.5)/2
def rot(ax,t):
  ax=np.array(ax,float);ax/=np.linalg.norm(ax);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def group(g):
  G=[np.eye(3)]
  while True:
    add=[x for x in [a@b for a in G for b in g] if not any(np.allclose(x,y) for y in G)]
    if not add: return G
    for x in add:
      if not any(np.allclose(x,y) for y in G): G.append(x)
S=json.load(open("stations.json")); O=np.array(S["O"]["float"],float); R=np.array(S["rTI"]["float"],float)
q=1/p; V=[(x,y,z) for x in(1,-1) for y in(1,-1) for z in(1,-1)]
for a in(1,-1):
  for b in(1,-1): V+=[(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
V=np.array(V); n=np.ones(3)/3**.5; H=V[np.abs(V@n-3**.5/3)<1e-6]-3**.5/3*n
I=group([rot((0,p,1),2*np.pi/5),rot((1,1,1),2*np.pi/3)])
_A=np.vstack([(g@(rot(n,np.arctan(3**.5*(5**.5-2)/3))@H.T)).T for g in I]); U=[]
for x in _A:
  if not any(np.linalg.norm(x-y)<1e-9 for y in U): U.append(x)
U=np.array(U); print("corners",len(U))
h=ConvexHull(U); pl={}
for e in h.equations: pl.setdefault(tuple(np.round(e,6)),e)
D=np.array([e[:3]/(-e[3]) for e in pl.values()])
hD=ConvexHull(D); Dv=D[hD.vertices]; eqD=np.array(list({tuple(np.round(e,6)):e for e in hD.equations}.values()))
hR=ConvexHull(R); eqR=np.array(list({tuple(np.round(e,6)):e for e in hR.equations}.values()))
ratios=np.array([((eqD[:,:3]@o)/(-eqD[:,3])).max() for o in O]); smin=ratios.max()
sup=np.array([(-e[3])/(Dv@e[:3]).max() for e in eqR]); smax=sup.min()
print("scale to hold O  %.12f\nscale inside rTI %.12f\ndifference %.2e"%(smin,smax,smin-smax))
print("O corners touching the dual faces:",int((ratios>smin-1e-9).sum()),"of",len(O))
print("rTI faces touched by the dual:",int((sup<smax+1e-9).sum()),"of",len(eqR))
Dc=smin*Dv
print("dual corners on rTI faces:",sum(1 for x in Dc if np.abs(eqR[:,:3]@x+eqR[:,3]).min()<1e-9),"of",len(Dv))
print("O corner radii", sorted(set(np.round(np.linalg.norm(O,axis=1),5))), " rTI corner radii", sorted(set(np.round(np.linalg.norm(R,axis=1),5))))
print("dual corner radii, scaled", sorted(set(np.round(np.linalg.norm(Dc,axis=1),5))))
