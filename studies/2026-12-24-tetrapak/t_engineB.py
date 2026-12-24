import sys, time
sys.path.insert(0, sys.argv[1])
from tp_core import *
from tp_complex import *
for name, pts in [("S1", S1), ("S2", S2), ("S3", S3),
                  ("2xS1", [tuple(2*x for x in v) for v in S1]),
                  ("Q", [(0,0,0),(0,0,2),(1,-1,1),(1,1,-1),(1,1,3),(3,-1,1)]),
                  ("H3", corner_cut(S1, 3, (0,1,1,1)))]:
    t0 = time.time()
    T = Tile(pts)
    print(name, T.poly.describe(), "atoms", len(T.keys), "orientations", len(T.orient), "aligned", T.aligned(), flush=True)
    A = all(ok for _, _, ok, _ in T.poly.edge_cycles())
    ok, s = corona_exists(T)
    print("   edge test", A, "| corona exists", ok, "nodes", s.nodes, "maxdepth", s.maxdepth, "t=%.1f" % (time.time()-t0), flush=True)
    if ok:
        r = find_periodic(T, max_index=32)
        print("   periodic:", (r[0], len(r[1]), r[2]) if r else None, "t=%.1f" % (time.time()-t0), flush=True)
