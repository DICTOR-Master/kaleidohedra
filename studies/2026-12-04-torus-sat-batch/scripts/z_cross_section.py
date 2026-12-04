import json, numpy as np, itertools
from fractions import Fraction as Fr
A=np.array([[1,.5,0],[0,3**.5/2,0],[0,0,(2/3)**.5]])@np.diag([1/3,1/3,1/4])
d=json.load(open("data/z_clusters.json"))
cl=d["classes"][0]; V=np.array([[float(Fr(x)) for x in p] for p in cl["V"]])@A.T
# side direction: the shortest-free check: pairs of vertices differing by the common side vector
D=[V[j]-V[i] for i,j in itertools.permutations(range(6),2)]
for v in D:
    if sum(1 for i,j in itertools.permutations(range(6),2) if np.allclose(V[j]-V[i],v))==3: s=v; break
s=s/np.linalg.norm(s)
P=[p-(p@s)*s for p in V]; P=[p for k,p in enumerate(P) if not any(np.allclose(p,q) for q in P[:k])]
print("side direction (true coords):", np.round(s,6), "| angle to hcp c-axis:", round(float(np.degrees(np.arccos(abs(s[2])))),4))
print("right-angle cross-section sides:", sorted(round(float(np.linalg.norm(P[i]-P[j])),6) for i,j in itertools.combinations(range(3),2)))
