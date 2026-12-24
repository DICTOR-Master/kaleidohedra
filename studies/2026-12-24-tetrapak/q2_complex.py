"""Question 2, complex status: is the enlarged tetrahedron k*T, and each corner
cut of it that tiles face to face, a face-to-face union of copies of T?
(S1: always, the cells of the tetrapak tiling.  S2, S3: searched in K.)"""
import sys, json, time, glob
sys.path.insert(0, sys.argv[1])
from tp_core import *
from tp_complex import *
out = {}
for name in ("S1", "S2", "S3"):
    T = TETS[name]
    for k in (2, 3, 4):
        t0 = time.time()
        r = dissect([tuple(k*x for x in v) for v in T], T)
        line = "%s k=%d: %d*T into %s copies face to face: %s" % (name, k, k, k**3, "yes" if r and len(r) == k**3 else "NO")
        res = json.load(open("%s/results_q2_%s_k%d.json" % (sys.argv[1], name, k)))
        pos = []
        for key, row in sorted(res.items()):
            if row["tiles"] is True:
                d = dissect(corner_cut(T, k, tuple(row["depth"])), T)
                n = k**3 - sum(x**3 for x in row["depth"])
                pos.append("%s:%s" % (key, ("%d copies" % len(d)) if d and len(d) == n else "NOT a complex"))
                row["complex_of_T"] = bool(d and len(d) == n); row["pieces"] = n
        json.dump(res, open("%s/results_q2_%s_k%d.json" % (sys.argv[1], name, k), "w"), default=list)
        print(line, "| tiling cuts:", ", ".join(pos), "(%.0f s)" % (time.time()-t0), flush=True)
