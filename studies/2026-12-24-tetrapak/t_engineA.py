import sys
sys.path.insert(0, sys.argv[1])
from tp_core import *
# Seamons' Q
Q = Poly([(0,0,0),(0,0,2),(1,-1,1),(1,1,-1),(1,1,3),(3,-1,1)])
print("Q", Q.describe(), "vol", Fr(Q.volume6(), 6))
for e, a, ok, c in Q.edge_cycles(): print(" ", Q.V[e[0]], Q.V[e[1]], a, ok)
for name, T in TETS.items():
    P = Poly(T)
    print(name, P.describe(), "vol6", P.volume6(), "angles", sorted(a for _, a, _, _ in P.edge_cycles()),
          "all edges close:", all(ok for _, _, ok, _ in P.edge_cycles()))
H = Poly(corner_cut(S1, 3, (0, 1, 1, 1)))
print("H3", H.describe(), "vol", Fr(H.volume6(), 6))
for e, a, ok, c in H.edge_cycles(True): print(" ", H.V[e[0]], H.V[e[1]], d2(H.V[e[0]], H.V[e[1]]), a, ok, len(c) if c else None)
