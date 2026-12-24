import sys, time, json
sys.path.insert(0, sys.argv[1])
from tp_core import *
from tp_generic import *
cases = [("S1", S1, 1, (0,0,0,0)), ("Seamons Q", S1, 2, (1,0,0,0)), ("five (2T, three corners cut)", S1, 2, (0,1,1,1)), ("H3", S1, 3, (0,1,1,1)),
         ("S1 k2 0011", S1, 2, (0,0,1,1)), ("S2 k3 1011", S2, 3, (1,0,1,1))]
for name, T, k, d in cases:
    t0 = time.time()
    pts = corner_cut(T, k, d) if any(d) else T
    G = Generic(pts)
    ok = G.corona(1)
    print(name, G.P.describe(), "irrational gluings skipped:", G.irrational, "| corona:", ok, "nodes", G.nodes, "tiles", len(G.placed), "t=%.1f" % (time.time()-t0), flush=True)
    if ok:
        r = periodic(pts, 2)
        print("    periodic:", {k: v for k, v in r.items() if k != "tiles"} if r else None, "t=%.1f" % (time.time()-t0), flush=True)
