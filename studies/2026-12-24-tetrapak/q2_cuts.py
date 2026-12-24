"""Question 2: corner cuts of enlarged Sommerville tetrahedra.
usage: q2_cuts.py DIR NAME K [seconds]
For the tetrahedron NAME (S1..S4, T2) enlarged K times, every choice of corner
cuts: at corner i a homothetic corner of depth d_i/K, d_i in 0..K-1, pairwise
d_i + d_j <= K, not all zero.  "Unit" cuts (d_i in {0,1}) are the cuts by one
piece asked for; the deeper ones complete the family.  Cases that are a smaller
K scaled up (common divisor of K and all d_i) are skipped.
Decision: edge-cycle test (any tetrahedron); for S1, S2, S3 (unions of atoms of
K) also the alignment check, the exhaustive first corona, and a periodic
face-to-face tiling with independent verification."""
import sys, time, json, os
from math import gcd
from itertools import product
sys.path.insert(0, sys.argv[1])
from tp_core import *
from tp_complex import *
name, k = sys.argv[2], int(sys.argv[3])
budget = float(sys.argv[4]) if len(sys.argv) > 4 else 240
T = TETS[name]
out = "%s/results_q2_%s_k%d.json" % (sys.argv[1], name, k)
res = json.load(open(out)) if os.path.exists(out) else {}
t0 = time.time()
for depth in product(range(k), repeat=4):
    key = "".join(map(str, depth))
    if key in res and res[key].get("tiles", 0) is not None: continue
    if not any(depth): continue
    if any(depth[i] + depth[j] > k for i in range(4) for j in range(i)): continue
    g = k
    for d in depth: g = gcd(g, d)
    if g > 1: continue
    if time.time() - t0 > budget: print("budget reached; rerun to continue"); break
    t1 = time.time()
    pts = corner_cut(T, k, depth)
    P = Poly(pts)
    ec = P.edge_cycles()
    bad = [(P.V[e[0]], P.V[e[1]], a) for e, a, ok, _ in ec if not ok]
    row = {"depth": depth, "unit": max(depth) == 1, "desc": P.describe(), "vol6": P.volume6(),
           "edge_test": not bad, "bad_edges": bad, "irrational": P.irrational}
    if bad:
        row["tiles"] = False; row["why"] = "edge-cycle test: %d of %d edges cannot be surrounded" % (len(bad), len(ec))
    elif name in ("S1", "S2", "S3"):
        Tl = Tile(pts)
        row["atoms"] = len(Tl.keys); row["aligned"] = Tl.aligned()
        ok, s = corona_exists(Tl)
        if not ok:
            row["tiles"] = False if row["aligned"] else None
            row["why"] = "no face-to-face first corona (exhaustive, %d nodes)" % s.nodes
        else:
            r = find_periodic(Tl, max_index=int(os.environ.get("MAXINDEX", "24")), node_limit=20000)
            if r:
                L, pl, m = r
                row["contacts"] = verify_periodic(pts, L, pl)
                row["tiles"] = True; row["lattice"] = L; row["placements"] = pl
                row["why"] = "periodic face-to-face tiling, %d copies per period, verified" % len(pl)
            else:
                row["tiles"] = None; row["why"] = "UNDECIDED (corona exists, no periodic tiling found yet)"
    else:
        row["tiles"] = None; row["why"] = "passes the edge-cycle test; not decided"
    res[key] = row
    print("%s k=%d cut %s%s: %s -> %s: %s  (%.1f s)" % (name, k, key, " unit" if row["unit"] else "", row["desc"], row["tiles"], row["why"], time.time()-t1), flush=True)
    json.dump(res, open(out, "w"), default=list)
json.dump(res, open(out, "w"), default=list)
n = len(res); print("%s k=%d: %d cases; tile %d, do not tile %d, open %d" % (name, k, n,
    sum(1 for r in res.values() if r["tiles"] is True), sum(1 for r in res.values() if r["tiles"] is False), sum(1 for r in res.values() if r["tiles"] is None)))
