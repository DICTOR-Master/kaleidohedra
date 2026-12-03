# Federico complexity (spanning-tree count) of the Narcissus half graph.
# Federico 1975 Table I: heptahedra 39-42 all have faces 34, vertices 34;
# complexities 361, 392, 377, 386. F42 = 386.
import numpy as np
E=[("v0","v1"),("v1","v2"),("v2","v3"),("v3","v0"),("v0","L0"),("v1","L0"),
   ("v1","L2"),("v2","L2"),("v3","L2"),("L0","A"),("L2","A"),("v3","A")]
N=sorted({a for e in E for a in e}); i={n:k for k,n in enumerate(N)}
L=np.zeros((len(N),)*2)
for a,b in E:
    L[i[a],i[b]]-=1; L[i[b],i[a]]-=1; L[i[a],i[a]]+=1; L[i[b],i[b]]+=1
print("spanning trees", round(np.linalg.det(L[1:,1:])))  # prints 386
