"""Question 3: every convex face-to-face complex of n tetrapaks, n = 1..NMAX,
decided: does it tile space face to face?"""
import sys, time, json
sys.path.insert(0, sys.argv[1])
NMAX = int(sys.argv[2]) if len(sys.argv) > 2 else 7
from tp_core import *
from tp_complex import *

def reflect(v, a, b, c):
    n = primitive(cross(sub(b, a), sub(c, a)))
    q, r = divmod(2*dot(n, sub(v, a)), dot(n, n)); assert r == 0
    return sub(v, tuple(q*x for x in n))
def neighbours(cell):
    out = []
    for v in cell:
        o = [w for w in cell if w != v]
        out.append(tuple(sorted(o + [reflect(v, *o)])))
    return out
def canon(cells):
    best = None
    for g in OH:
        cs = [tuple(act(g, v) for v in c) for c in cells]
        m = min(v for c in cs for v in c)
        cand = tuple(sorted(tuple(sorted(sub(v, m) for v in c)) for c in cs))
        if best is None or cand < best: best = cand
    return best
base = tuple(sorted(S1))
level = {canon([base])}
t0 = time.time()
results = {}
for n in range(1, NMAX+1):
    if n > 1:
        new = set()
        for form in level:
            fs = set(form)
            for c in form:
                for d in neighbours(c):
                    if d not in fs: new.add(canon(list(form) + [d]))
        level = new
    convex = []
    for form in sorted(level):
        pts = sorted(set(v for c in form for v in c))
        P = Poly(pts)
        if P.volume6() == 4*n: convex.append(form)
    print("n=%d: %d shapes up to symmetry, %d convex  (t=%.0f s)" % (n, len(level), len(convex), time.time()-t0), flush=True)
    rows = []
    for form in convex:
        pts = sorted(set(v for c in form for v in c))
        T = Tile(pts)
        assert T.aligned()
        ec = T.poly.edge_cycles()
        A = all(ok for _, _, ok, _ in ec)
        row = {"n": n, "corners": T.poly.V, "cells": form, "desc": T.poly.describe(), "edge_test": A}
        if not A:
            row["tiles"] = False; row["why"] = "an edge cannot be surrounded (edge-cycle test)"
        else:
            ok, s = corona_exists(T)
            if not ok:
                row["tiles"] = False; row["why"] = "no face-to-face first corona (exhaustive, %d nodes)" % s.nodes
            else:
                r = find_periodic(T, max_index=48)
                if r:
                    L, pl, m = r
                    cnt = verify_periodic(pts, L, pl)
                    row["tiles"] = True; row["lattice"] = L; row["placements"] = pl; row["contacts"] = cnt
                    row["why"] = "periodic face-to-face tiling, %d copies per period, verified" % len(pl)
                else:
                    row["tiles"] = None; row["why"] = "UNDECIDED"
        print("   %s -> %s: %s" % (row["desc"], row["tiles"], row["why"]), flush=True)
        rows.append(row)
    results[n] = {"shapes": len(level), "convex": len(convex), "rows": rows}
    json.dump(results, open(sys.argv[1] + "/results_q3.json", "w"), default=list)
print("done t=%.0f" % (time.time()-t0))
