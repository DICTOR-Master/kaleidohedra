#!/usr/bin/env python3
"""Polish the registry coordinates of the 92 Johnson solids to high precision (edge 1, planar
regular faces) and save them about the corner centroid. Numerical step only: it supplies the
values from which the number field and the exact Gram matrix are recognised (exact_vacuus.py);
every claim rests on the exact checks there, not on this file.

usage: polish.py DPS OUT.json [J ...]   (no J: all 92)"""
import json, sys
sys.set_int_max_str_digits(0)
import numpy as np, mpmath as mp
from scipy.spatial import ConvexHull

reg = json.load(open("data/johnson-float-source.json"))
alias = {"D6": "J12_TRIANGULAR_BIPYRAMID", "D10": "J13_PENTAGONAL_BIPYRAMID", "D16": "J17_GYROELONGATED_SQUARE_BIPYRAMID",
         "D14": "J51_TRIAUGMENTED_TRIANGULAR_PRISM", "D12": "J84_SNUB_DISPHENOID"}
SOLIDS = {}
for k, v in reg.items():
    if k in ("D4", "D8", "D20"): continue
    nm = alias.get(k, k); SOLIDS[int(nm.split("_")[0][1:])] = (nm, np.array(v["vertices"], float))

def hull_faces(P):
    h = ConvexHull(P); g = {}
    for s, e in zip(h.simplices, h.equations):
        g.setdefault(tuple(np.round(e, 5)), set()).update(int(i) for i in s)
    out = []
    for idx in g.values():
        idx = sorted(idx); cf = P[idx].mean(0)
        nf = np.cross(P[idx[1]] - P[idx[0]], P[idx[2]] - P[idx[0]]); nf /= np.linalg.norm(nf)
        u = P[idx[0]] - cf; u /= np.linalg.norm(u); w = np.cross(nf, u)
        out.append([i for _, i in sorted(zip([np.arctan2((P[i]-cf) @ w, (P[i]-cf) @ u) for i in idx], idx))])
    return out

def residual_and_jacobian(x, n, edges, faces):
    V = [[x[3*i+t] for t in range(3)] for i in range(n)]
    r = []; J = []
    def lenrow(a, b, target):
        d = [V[a][t]-V[b][t] for t in range(3)]
        r.append(sum(q*q for q in d) - target)
        row = {}
        for t in range(3): row[3*a+t] = 2*d[t]; row[3*b+t] = -2*d[t]
        J.append(row)
    for a, b in edges: lenrow(a, b, 1)
    for f in faces:
        k = len(f)
        if k == 3: continue
        diag2 = (2*mp.cos(mp.pi/k))**2               # short diagonal of the regular k-gon, edge 1
        for i in range(k): lenrow(f[i], f[(i+2) % k], diag2)
        p0 = V[f[0]]
        for q in range(3, k):
            u = [V[f[1]][t]-p0[t] for t in range(3)]; v = [V[f[2]][t]-p0[t] for t in range(3)]; w = [V[f[q]][t]-p0[t] for t in range(3)]
            r.append(u[0]*(v[1]*w[2]-v[2]*w[1]) - u[1]*(v[0]*w[2]-v[2]*w[0]) + u[2]*(v[0]*w[1]-v[1]*w[0]))
            cu = [v[1]*w[2]-v[2]*w[1], v[2]*w[0]-v[0]*w[2], v[0]*w[1]-v[1]*w[0]]
            cv = [w[1]*u[2]-w[2]*u[1], w[2]*u[0]-w[0]*u[2], w[0]*u[1]-w[1]*u[0]]
            cw = [u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]]
            row = {}
            for t in range(3):
                for idx, c in ((f[1], cu[t]), (f[2], cv[t]), (f[q], cw[t]), (f[0], -(cu[t]+cv[t]+cw[t]))):
                    row[3*idx+t] = row.get(3*idx+t, 0) + c
            J.append(row)
    return r, J

def polish(P0, faces, dps, iters=40):
    mp.mp.dps = dps + 20
    edges = sorted({tuple(sorted((f[i], f[(i+1) % len(f)]))) for f in faces for i in range(len(f))})
    n = len(P0)
    x = [c if isinstance(c, mp.mpf) else mp.mpf(float(c)) for c in np.asarray(P0, dtype=object).flatten()]
    mu = mp.mpf(10)**(-(dps//3))
    nr = None
    for it in range(iters):
        r, J = residual_and_jacobian(x, n, edges, faces)
        nr = max(abs(q) for q in r)
        if nr < mp.mpf(10)**(-dps): break
        m = 3*n
        A = mp.zeros(m, m); g = mp.zeros(m, 1)
        for row, ri in zip(J, r):
            items = list(row.items())
            for i, ci in items:
                g[i] += ci*ri
                for j, cj in items: A[i, j] += ci*cj
        for i in range(m): A[i, i] += mu
        dx = mp.lu_solve(A, g)                       # Levenberg-Marquardt step (tiny damping fixes the rigid motions)
        x = [x[i] - dx[i] for i in range(m)]
    V = [[x[3*i+t] for t in range(3)] for i in range(n)]
    c = [sum(V[i][t] for i in range(n))/n for t in range(3)]
    return [[V[i][t]-c[t] for t in range(3)] for i in range(n)], edges, nr

if __name__ == "__main__":
    dps = int(sys.argv[1]); outf = sys.argv[2]; js = [int(a) for a in sys.argv[3:]] or sorted(SOLIDS)
    try: out = json.load(open(outf))
    except Exception: out = {}
    bad = []
    for i, j in enumerate(js):
        if out.get(str(j), {}).get("converged"): continue
        nm, P = SOLIDS[j]; P = P - P.mean(0)
        d = np.sqrt(((P[:, None]-P[None])**2).sum(-1)); P = P/d[d > 1e-9].min()
        faces = hull_faces(P)
        V, edges, nr = polish(P, faces, 30)
        V, edges, nr = polish(V, faces, dps)
        ok = nr < mp.mpf(10)**(-dps)
        if not ok: bad.append(j)
        out[str(j)] = {"name": nm, "faces": faces, "edges": edges, "dps": dps, "residual": mp.nstr(nr, 5), "converged": bool(ok),
                       "V": [[mp.nstr(a, dps + 10) for a in w] for w in V]}
        json.dump(out, open(outf, "w"))
        print(f"PROGRESS {(i+1)/len(js):.3f} J{j} {nm} V={len(P)} residual {mp.nstr(nr, 3)}", flush=True)
    print("not converged:", bad)
    print("STEP polished" if not bad else "STEP NOT converged", len(js))
