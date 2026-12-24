"""Question 2, the cases left open by the edge-cycle test (and, for S1..S3, by
the lattice search): decided with the generic gluing engine.
usage: q2_open.py DIR NAME K [layers]"""
import sys, time, json
sys.path.insert(0, sys.argv[1])
from tp_core import *
from tp_generic import *
name, k = sys.argv[2], int(sys.argv[3]); layers = int(sys.argv[4]) if len(sys.argv) > 4 else 2
out = "%s/results_q2_%s_k%d.json" % (sys.argv[1], name, k)
res = json.load(open(out))
for key, row in sorted(res.items()):
    if row["tiles"] is not None: continue
    t0 = time.time()
    pts = corner_cut(TETS[name], k, tuple(row["depth"]))
    G = Generic(pts)
    ok = G.corona(1, node_limit=400000)
    row["generic_irrational_gluings"] = G.irrational
    if not ok:
        if G.irrational:
            row["why"] = "no corona by rational gluings; irrational gluings exist, UNDECIDED"
        else:
            row["tiles"] = False; row["why"] = "no face-to-face first corona (generic gluing engine, exhaustive, %d nodes)" % G.nodes
    else:
        r = periodic(pts, layers)
        if r:
            row["tiles"] = True; row["generic"] = r
            row["why"] = "periodic face-to-face tiling, %d copies per period, verified (generic engine; coordinates x%d)" % (r["copies"], r["scale"])
        else:
            row["why"] = "UNDECIDED (corona exists; no periodic tiling read off a %d-layer patch)" % layers
    print("%s k=%d cut %s%s: %s -> %s: %s (%.0f s)" % (name, k, key, " unit" if row["unit"] else "", row["desc"], row["tiles"], row["why"], time.time()-t0), flush=True)
    json.dump(res, open(out, "w"), default=list)
