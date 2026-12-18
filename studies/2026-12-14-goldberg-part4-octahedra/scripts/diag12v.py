import itertools, re
src = open("gen_12v.py").read()
import re; src = re.sub(r"for s in \(-1, 1\):[^\n]*", "for s in (S_ORDER):", src).split("cells = [[act(f, v) for v in V] for f in mots]")[0]
for order in ("1,", "-1,"):
    g = {"S_ORDER": eval("(" + order + ")")}
    try:
        exec(src.replace("(S_ORDER)", "(" + order + ")"), g)
    except AssertionError as e:
        print("s", order, "no layer map", e); continue
    mots, B, V, act, dot = g["mots"], g["B"], g["V"], g["act"], g["dot"]
    cells = [[act(f, v) for v in V] for f in mots]
    lat = lambda x: tuple(sum(x[r] * B[r][i] for r in range(3)) for i in range(3))
    allp = lambda P: P
    bad = 0; tot = 0
    for q, q2 in itertools.product(range(len(mots)), repeat=2):
        for x in itertools.product(range(-2, 3), repeat=3):
            if q == q2 and x == (0, 0, 0): continue
            Bx = [tuple(v[i] + lat(x)[i] for i in range(3)) for v in cells[q2]]
            A = cells[q]
            if any(max(v[i] for v in A) < min(v[i] for v in Bx) or max(v[i] for v in Bx) < min(v[i] for v in A) for i in range(3)): continue
            tot += 1
            pts = A + Bx; found = False
            for a, b, c in itertools.combinations(pts, 3):
                u = [b[i]-a[i] for i in range(3)]; w = [c[i]-a[i] for i in range(3)]
                n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
                if not any(n): continue
                d = dot(n, a)
                if (all(dot(n, v) <= d for v in A) and all(dot(n, v) >= d for v in Bx)) or (all(dot(n, v) >= d for v in A) and all(dot(n, v) <= d for v in Bx)): found = True; break
            if not found: bad += 1; print("  overlap?", q, q2, x)
    print("s", order, "near pairs", tot, "unseparated", bad)
