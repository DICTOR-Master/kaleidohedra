"""Tables of all results (reads the results_*.json files)."""
import sys, json, os
d = sys.argv[1]
print("QUESTION 3: convex face-to-face complexes of n tetrapaks")
R = json.load(open(d + "/results_q3.json"))
for n in sorted(R, key=int):
    r = R[n]
    print(" n=%s: %d shapes up to symmetry, %d convex: %d tile face to face, %d do not, %d open" % (n, r["shapes"], r["convex"],
          sum(1 for x in r["rows"] if x["tiles"] is True), sum(1 for x in r["rows"] if x["tiles"] is False), sum(1 for x in r["rows"] if x["tiles"] is None)))
    for x in r["rows"]:
        print("    corners %s: %s" % (" ".join("(%d,%d,%d)" % tuple(v) for v in x["corners"]), "TILES" if x["tiles"] else "DOES NOT TILE"), "-", x["why"])
print()
print("QUESTION 2: corner cuts of k*T; cut code = depth (in pieces along each edge) at the four corners in the order of tp_core.TETS")
tot = [0, 0, 0]
for name in ("S1", "S2", "S3", "S4", "T2"):
    for k in (2, 3, 4):
        res = json.load(open("%s/results_q2_%s_k%d.json" % (d, name, k)))
        y = sorted(key for key, r in res.items() if r["tiles"] is True)
        n = sorted(key for key, r in res.items() if r["tiles"] is False)
        o = sorted(key for key, r in res.items() if r["tiles"] is None)
        u = [key for key in res if res[key]["unit"]]
        tot[0] += len(y); tot[1] += len(n); tot[2] += len(o)
        ne = sum(1 for key in n if not res[key]["edge_test"]); 
        print(" %s k=%d: %3d cuts (%2d by one piece per corner): tile %d, do not tile %d (edge test %d, corona %d), open %d" % (name, k, len(res), len(u), len(y), len(n), ne, len(n)-ne, len(o)))
        for key in y:
            r = res[key]
            extra = ""
            if "complex_of_T" in r: extra = "; " + ("a face-to-face complex of %d copies of %s" % (r["pieces"], name) if r["complex_of_T"] else "not a face-to-face complex of copies of %s" % name)
            print("      TILES %s%s  %s: %s%s" % (key, " (one piece per corner)" if r["unit"] else "", r["desc"], r["why"], extra))
        uy = [key for key in u if res[key]["tiles"] is False and res[key]["edge_test"]]
        if uy: print("      no corona although every edge closes:", " ".join(sorted(key for key in n if res[key]["edge_test"])))
print(" total: tile %d, do not tile %d, open %d" % tuple(tot))
