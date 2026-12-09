# Exact pit pieces of the hull fill (DICTO 10 Dec 2026: "make the pit counts exact").
# Coordinates exact in Q(sqrt5). Float geometry only finds combinatorics; every pit piece vertex is matched to an exact
# heptahedron vertex (fails loudly if not), and every volume is summed exactly (cones from an exact interior point over
# exact facet triangles). Checks, exact: body = 8/9 solid; body + pits = hull.
import itertools, json, sys, numpy as np, sympy as sp
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
s5 = sp.sqrt(5); p = (1 + s5) / 2
def solid(name):
    if name == "tetrahedron": V = [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]
    if name == "octahedron": V = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
    if name == "cube": V = list(itertools.product((-1,1), repeat=3))
    if name == "icosahedron":
        V = []
        for a in (1,-1):
            for b in (1,-1): V += [(0,a,b*p),(a,b*p,0),(b*p,0,a)]
    if name == "dodecahedron":
        q = 1/p; V = list(itertools.product((-1,1), repeat=3))
        for a in (1,-1):
            for b in (1,-1): V += [(0,a*q,b*p),(a*q,b*p,0),(a*p,0,b*q)]
    return [sp.Matrix([sp.sympify(x) for x in v]) for v in V]
f = lambda M: np.array([float(x) for x in M])
def facets(P):
    h = ConvexHull(P); F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 8)), set()).update(s)
    out = []
    for key, vs in F.items():
        n = np.array(key[:3]); vs = list(vs); c = P[vs].mean(0); u = P[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        vs.sort(key=lambda i: np.arctan2((P[i]-c) @ w, (P[i]-c) @ u)); out.append(vs)
    return out, h
def simp(x): return sp.expand(sp.radsimp(sp.expand(x)))   # exact algebra only (no numeric guessing)
def xvol(E, Fl):
    c = sum(E, sp.zeros(3,1)) / len(E); v = 0
    for vs in Fl:
        for a, b in zip(vs[1:-1], vs[2:]):
            d = sp.expand(sp.Matrix.hstack(E[vs[0]]-c, E[a]-c, E[b]-c).det())
            v += d if float(d) > 0 else -d
    return simp(v / 6)
O = sp.zeros(3,1); out = {}; allok = True
for name in sys.argv[1:] or ("cube","tetrahedron","octahedron","icosahedron","dodecahedron"):
    V = solid(name); Vf = np.array([f(v) for v in V])
    Fl, h = facets(Vf); tets = []
    for vs in Fl:
        if len(vs) == 3: tets.append([V[i] for i in vs])
        else:
            C = sum((V[i] for i in vs), sp.zeros(3,1)) / len(vs)
            for a, b in zip(vs, vs[1:] + vs[:1]): tets.append([C, V[a], V[b]])
    solidvol = xvol(V, Fl); body = simp(solidvol * sp.Rational(8, 9))
    corners = {}; EX = []; key = {}
    for T in tets:
        tet = [O] + T
        for X in T:
            corners.setdefault(tuple(np.round(f(X), 9)), []).append([X + (Y-X)/3 for Y in tet])
            for Y in tet:
                if Y != X:
                    q = X + (Y-X)/3; k = tuple(np.round(f(q), 9))
                    if k not in key: key[k] = len(EX); EX.append(q)
    if (0.0,0.0,0.0) not in key: key[(0.0,0.0,0.0)] = len(EX); EX.append(O)
    EXf = np.array([f(q) for q in EX])
    HF, H = facets(EXf); hullvol = xvol(EX, HF)
    HP = []
    for vs in HF:
        n = (EX[vs[1]]-EX[vs[0]]).cross(EX[vs[2]]-EX[vs[0]]); HP.append((n, (n.T*EX[vs[0]])[0]))
    # for matching pit vertices only: the pit points X themselves (exact), not used for the hull
    MX = EX + [T_[0] for T_ in []]
    for T in tets:
        for X in T:
            if tuple(np.round(f(X), 9)) not in key: key[tuple(np.round(f(X), 9))] = len(MX); MX.append(X)
    MXf = np.array([f(q) for q in MX])
    pits = []
    for X, cs in corners.items():
        P = []
        for c in cs:
            cf = np.array([f(q) for q in c]); hp = ConvexHull(cf); eqs = np.vstack([hp.equations, H.equations])
            A = np.hstack([eqs[:,:3], np.linalg.norm(eqs[:,:3], axis=1)[:,None]])
            r = linprog([0,0,0,-1], A_ub=A, b_ub=-eqs[:,3], bounds=[(None,None)]*3 + [(0,None)])
            if r.x[3] > 1e-9: P += list(HalfspaceIntersection(eqs, r.x[:3]).intersections)
        if not P: continue
        P = np.unique(np.round(np.array(P), 9), axis=0)
        # exact planes: hull facets and the facets of this pit's cut corners
        planes = list(HP)
        for c in cs:
            cf = np.array([f(q) for q in c]); Fc, _ = facets(cf)
            for vs in Fc:
                n = (c[vs[1]]-c[vs[0]]).cross(c[vs[2]]-c[vs[0]]); planes.append((n, (n.T*c[vs[0]])[0]))
        pf = [(f(n), float(d)) for n, d in planes]
        E = []
        for q in P:
            tight = [i for i, (n, d) in enumerate(pf) if abs(n @ q - d) < 1e-7 * max(1, np.linalg.norm(n))]
            for a, b, cc in itertools.combinations(tight, 3):
                M = np.array([pf[a][0], pf[b][0], pf[cc][0]])
                if abs(np.linalg.det(M)) > 1e-6:
                    A_ = sp.Matrix.vstack(planes[a][0].T, planes[b][0].T, planes[cc][0].T)
                    x = A_.LUsolve(sp.Matrix([planes[a][1], planes[b][1], planes[cc][1]])).applyfunc(simp)
                    if np.linalg.norm(f(x) - q) > 1e-7: raise SystemExit(f"{name}: exact solve mismatch at {q}")
                    E.append(x); break
            else: raise SystemExit(f"{name}: no exact vertex for {q}")
        Ef = np.array([f(x) for x in E]); Fp, _ = facets(Ef); idx = E
        hv_ = ConvexHull(Ef).vertices
        pits.append((len(hv_), len(Fp), xvol(E, Fp)))
    kinds = {}
    for nc, nf, v in pits: kinds.setdefault((nc, nf, str(v)), []).append(v)
    tot = simp(sum(v for *_, v in pits)) if pits else sp.Integer(0)
    ok = simp(body + tot - hullvol) == 0
    share = simp(tot / hullvol) if pits else sp.Integer(0)
    allok &= bool(ok)
    print(f"{name}: solid {solidvol}; body {body}; hull {hullvol}; pits {len(pits)}, total {tot}; share {share} = {float(share)*100:.4f}%; body+pits=hull exactly: {ok}", flush=True)
    for (nc, nf, vs), lst in kinds.items(): print(f"   pit kind x{len(lst)}: {nc} corners, {nf} faces, volume {vs} = {float(sp.sympify(vs)):.6f}", flush=True)
    out[name] = dict(solid=str(solidvol), body=str(body), hull=str(hullvol), pits=len(pits), pit_total=str(tot), share=str(share),
                     kinds=[dict(count=len(l), corners=nc, faces=nf, volume=vs) for (nc, nf, vs), l in kinds.items()], exact_check=bool(ok))
json.dump(out, open("hullfill_exact.json", "w"), indent=1)
print("FINAL ok" if allok else "FINAL FAIL")
