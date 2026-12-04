"""Which of paper #62's deltahedra are Vacuus-Solids or Vacuus-Polares?  (DICTO, 4 Dec 2026: "could the deltahedra in 62 be vacuus?")

Definitions (DICTO's, paper #123 "Building Out the Centre of the Vacuus", Section 3 and Section 7):
  Vacuus-Solid (P, t): P with centre O; for every face f (outward unit normal n_f, distance d_f) the core corner
  c_f = lambda * n_f / d_f; sink into each face the pyramid with that face as base and c_f as tip; t = lambda / min_f d_f^2.
  The member is P less the pits; every pit wall is the triangle (edge of f, c_f).
  Vacuus-Polaris (P, t): the polar reciprocal of Vacuus-Solid (P, t) in the unit sphere about O: one corner for each
  distinct wall plane, its pole; law (#123 Sec. 7): its corners lie on the edge lines of P*, pushed out.

Test for a solid D (vertices V, triangles F), all exact:
  VS1  every vertex of D is a corner of the hull P or strictly inside P;
  VS2  number of inside vertices = number of faces of P (one tip per face);
  VS3  parity: a hull corner v of D has degree 2 * deg_P(v) (its P-edges plus one wall edge per face at v);
  VS4  every face h of P is replaced by exactly the triangles (edge of h, T_h) for one inside vertex T_h, and these are all of F;
  VS5  every T_h lies on the axis of h through O (T_h - O parallel to the normal of h);
  VS6  lambda_h = |T_h - O| * d_h is the same for all h;  then t = lambda / min d_h^2.
  O = centroid of the hull corners (the symmetry centre for every solid here); separately, whether the axis lines are
  concurrent at all (any centre).
Polaris test for D: the polar of D about O has as corners the poles of D's distinct face planes; if D is a Vacuus-Polaris,
that polar is a Vacuus-Solid, so VS1 and VS2 must hold for the poles; and (law) every corner of D lies on the line of an edge
of the kernel K = polar of hull(poles), outside that edge.

Exact arithmetic: Q(sqrt5) (class Q5 of study 2026-10-27-4d-shadows, scripts/q5.py) for every solid built here; the
Slice-48 form of #62 is not in Q(sqrt5) (solved numerically to 120 digits): its 85-digit coordinates are read as exact
rationals and every sign is decided exactly on them, with the smallest deciding quantity printed as the margin.
Floats (scipy ConvexHull) only propose hull faces; each is verified exactly.
"""
import itertools
import json
import os
import sys
from collections import Counter
from fractions import Fraction as Fr

import numpy as np
from scipy.spatial import ConvexHull

HERE = os.path.dirname(os.path.abspath(__file__))
SHADOWS = os.path.join(HERE, "..", "..", "2026-10-27-4d-shadows")
sys.path.insert(0, os.path.join(SHADOWS, "scripts"))
from q5 import Q5  # noqa: E402

import sympy as sp  # noqa: E402

PHI = Q5(Fr(1, 2), Fr(1, 2))
OUT = {}
MARGIN = [None]
ZEROS = [0.0]
EPS = Fr(1, 10**40)


def sgn(x):
    if isinstance(x, Q5):
        return x.sign()
    # Slice-48 only: rational coordinates given to about 60 digits; a quantity below 1e-40 in size is read as zero
    # (the largest such is recorded in ZEROS), every other sign is exact on the rationals (smallest recorded in MARGIN)
    x = Fr(x)
    a = abs(x)
    if a < EPS:
        ZEROS[0] = max(ZEROS[0], float(a))
        return 0
    MARGIN[0] = float(a) if MARGIN[0] is None else min(MARGIN[0], float(a))
    return (x > 0) - (x < 0)


def iszero(x):
    return sgn(x) == 0


def add(u, v): return [a + b for a, b in zip(u, v)]
def sub(u, v): return [a - b for a, b in zip(u, v)]
def scal(k, u): return [k * a for a in u]
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
def vzero(u): return all(iszero(a) for a in u)
def veq(u, v): return vzero(sub(u, v))
def fl(u): return [float(a) for a in u]


def qstr(x):
    if isinstance(x, Q5):
        return str(sp.nsimplify(sp.Rational(x.a.numerator, x.a.denominator)
                                + sp.Rational(x.b.numerator, x.b.denominator) * sp.sqrt(5)))
    return str(float(x))


def q5sqrt(x):
    """exact square root of a Q5 number that is a square in Q(sqrt5); verified."""
    e = sp.sqrtdenest(sp.sqrt(sp.Rational(x.a.numerator, x.a.denominator)
                              + sp.Rational(x.b.numerator, x.b.denominator) * sp.sqrt(5)))
    e = sp.expand(e)
    b = e.coeff(sp.sqrt(5))
    a = sp.expand(e - b * sp.sqrt(5))
    r = Q5(Fr(int(sp.fraction(a)[0]), int(sp.fraction(a)[1])), Fr(int(sp.fraction(b)[0]), int(sp.fraction(b)[1])))
    assert r * r == x and r.sign() > 0, "not a square in Q(sqrt5)"
    return r


# ------------------------------------------------------------------------------------------- exact convex hull
def hull2d(pts2):
    import functools

    def cmp(i, j):
        for k in (0, 1):
            s = sgn(pts2[i][k] - pts2[j][k])
            if s:
                return s
        return 0

    def orient(o, a, b):
        return sgn((a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]))
    idx = sorted(range(len(pts2)), key=functools.cmp_to_key(cmp))
    lower, upper = [], []
    for i in idx:
        while len(lower) >= 2 and orient(pts2[lower[-2]], pts2[lower[-1]], pts2[i]) <= 0:
            lower.pop()
        lower.append(i)
    for i in reversed(idx):
        while len(upper) >= 2 and orient(pts2[upper[-2]], pts2[upper[-1]], pts2[i]) <= 0:
            upper.pop()
        upper.append(i)
    return lower[:-1] + upper[:-1]


def hull(V):
    """exact hull: faces as dicts {N, k (N.x <= k inside), on (indices on the plane), poly (corners, ccw from outside)}."""
    H = ConvexHull(np.array([fl(p) for p in V]))
    faces, seen = [], set()
    for simp in H.simplices:
        i, j, k = [int(t) for t in simp]
        N = cross(sub(V[j], V[i]), sub(V[k], V[i]))
        if not isinstance(N[0], Q5):
            # rational (Slice-48) case: scale the normal to largest component 1, so that the side tests measure distances;
            # Qhull may triangulate a many-cornered face with a sliver of three almost collinear corners: skip those
            m = max(abs(c) for c in N)
            if m < Fr(1, 10**6):
                continue
            N = [c / m for c in N]
        off = dot(N, V[i])
        sides = [sgn(dot(N, p) - off) for p in V]
        if any(s > 0 for s in sides) and any(s < 0 for s in sides):
            vals = sorted(float(dot(N, p) - off) for p in V)
            raise RuntimeError(f"proposed hull face is not a supporting plane: {(i, j, k)} side values {vals[:3]} ... {vals[-3:]}")
        if any(s > 0 for s in sides):
            N, off, sides = scal(-1, N), -off, [-s for s in sides]
        on = frozenset(t for t in range(len(V)) if sides[t] == 0)
        if on in seen:
            continue
        seen.add(on)
        ax = int(np.argmax([abs(float(c)) for c in N]))
        keep = [a for a in range(3) if a != ax]
        onl = sorted(on)
        h = hull2d([(V[t][keep[0]], V[t][keep[1]]) for t in onl])
        poly = [onl[t] for t in h]
        a0, a1, a2 = V[poly[0]], V[poly[1]], V[poly[2]]
        if sgn(dot(cross(sub(a1, a0), sub(a2, a0)), N)) < 0:
            poly = poly[::-1]
        faces.append({"N": N, "k": off, "on": on, "poly": poly})
    corners = sorted({v for f in faces for v in f["poly"]})
    on_any = set().union(*[f["on"] for f in faces])
    E = Counter()
    for f in faces:
        p = f["poly"]
        for a, b in zip(p, p[1:] + p[:1]):
            E[frozenset((a, b))] += 1
    assert all(c == 2 for c in E.values()), "hull edge not in two faces"
    assert len(corners) - len(E) + len(faces) == 2, "hull Euler characteristic"
    inside = [v for v in range(len(V)) if v not in on_any]
    boundary_not_corner = sorted(on_any - set(corners))
    return {"faces": faces, "corners": corners, "edges": list(E), "inside": inside,
            "boundary_not_corner": boundary_not_corner}


def centroid(pts):
    n = len(pts)
    s = [sum((p[i] for p in pts), start=pts[0][i] * 0) for i in range(3)]
    return [c / n if isinstance(c, Q5) else Fr(c) / n for c in s]


# ------------------------------------------------------------------------------------------- the Vacuus-Solid test
def vs_test(name, V, F, verbose=True):
    F = [tuple(f) for f in F]
    Fset = {frozenset(f) for f in F}
    H = hull(V)
    deg = Counter()
    for f in F:
        for a, b in itertools.combinations(f, 2):
            pass
    Ed = set()
    for f in F:
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            Ed.add(frozenset((a, b)))
    for e in Ed:
        for v in e:
            deg[v] += 1
    degP = Counter()
    for e in H["edges"]:
        for v in e:
            degP[v] += 1
    r = {"vertices": len(V), "triangles": len(F), "hull_corners": len(H["corners"]),
         "hull_faces": len(H["faces"]), "hull_face_sizes": dict(Counter(len(f["poly"]) for f in H["faces"])),
         "inside_vertices": len(H["inside"]), "on_hull_not_corner": len(H["boundary_not_corner"])}
    r["VS1_every_vertex_hull_corner_or_inside"] = not H["boundary_not_corner"]
    r["VS2_one_inside_vertex_per_hull_face"] = len(H["inside"]) == len(H["faces"])
    bad_par = [v for v in H["corners"] if deg[v] != 2 * degP[v]]
    r["VS3_parity_hull_corner_degree_twice_hull_degree"] = not bad_par
    r["VS3_detail"] = {"hull corner degrees in D": dict(Counter(deg[v] for v in H["corners"])),
                       "failing corners": len(bad_par)}
    # VS4: pits
    tips, ok4, used = [], True, set()
    for h in H["faces"]:
        p = h["poly"]
        edges = list(zip(p, p[1:] + p[:1]))
        cand = [T for T in H["inside"] if all(frozenset((a, b, T)) in Fset for a, b in edges)]
        if len(cand) != 1:
            ok4 = False
            tips.append(None)
            continue
        tips.append(cand[0])
        for a, b in edges:
            used.add(frozenset((a, b, cand[0])))
    ok4 = ok4 and used == Fset and len(set(tips)) == len(tips)
    r["VS4_each_hull_face_fully_pitted_and_nothing_else"] = ok4
    r["VS4_detail"] = {"hull faces with exactly one pit tip": sum(t is not None for t in tips),
                       "triangles of D that are pit walls": len(used & Fset), "triangles of D": len(Fset)}
    if ok4:
        O = centroid([V[c] for c in H["corners"]])
        r["centre_O"] = [qstr(c) for c in O]
        ok5, lams, d2s = True, [], []
        for h, T in zip(H["faces"], tips):
            N, k = h["N"], h["k"]
            w = sub(V[T], O)
            if not vzero(cross(w, N)):
                ok5 = False
            NN = dot(N, N)
            dO = k - dot(N, O)                      # = d_h * |N|
            lams.append(dot(w, N) * dO / NN)        # = |T-O| d_h with sign (positive if T on the face side)
            d2s.append(dO * dO / NN)                # = d_h^2
        r["VS5_every_tip_on_its_face_axis"] = ok5
        ok6 = all(iszero(l - lams[0]) for l in lams)
        r["VS6_one_lambda_for_all_faces"] = ok6
        r["lambda_values_distinct"] = sorted({qstr(l) for l in lams})
        if ok5 and ok6:
            dmin = d2s[0]
            for d in d2s:
                if sgn(d - dmin) < 0:
                    dmin = d
            t = lams[0] / dmin
            r["t"] = qstr(t)
            r["t_float"] = float(t)
            r["t_in_(0,1)"] = sgn(t) > 0 and sgn(t - 1) < 0
        # any centre: are the axis lines concurrent?
        r["axis_lines_concurrent_anywhere"] = axes_concurrent(V, H, tips)
    # wall planes (distinct)
    r["VERDICT_Vacuus_Solid"] = bool(r["VS1_every_vertex_hull_corner_or_inside"] and r["VS2_one_inside_vertex_per_hull_face"]
                                     and r["VS3_parity_hull_corner_degree_twice_hull_degree"] and ok4
                                     and r.get("VS5_every_tip_on_its_face_axis") and r.get("VS6_one_lambda_for_all_faces")
                                     and r.get("t_in_(0,1)"))
    if verbose:
        print(name, "VS", json.dumps(r), flush=True)
    return r, H


def axes_concurrent(V, H, tips):
    """lines T_h + s N_h: is there one point on all of them? (exact; solve with the first two non-parallel lines)."""
    L = [(V[T], h["N"]) for h, T in zip(H["faces"], tips)]
    (p1, n1) = L[0]
    for (p2, n2) in L[1:]:
        c = cross(n1, n2)
        if vzero(c):
            continue
        # closest points; for intersecting lines they coincide
        w = sub(p1, p2)
        a, b, cc, d, e = dot(n1, n1), dot(n1, n2), dot(n2, n2), dot(n1, w), dot(n2, w)
        den = a * cc - b * b
        s = (b * e - cc * d) / den
        X = add(p1, scal(s, n1))
        break
    else:
        return None
    return all(vzero(cross(sub(X, p), n)) for p, n in L)


# ------------------------------------------------------------------------------------------- the Vacuus-Polaris test
def plane_pole(pts, O):
    a, b, c = [sub(p, O) for p in pts]
    N = cross(sub(b, a), sub(c, a))
    k = dot(N, a)
    if iszero(k):
        return None
    return [x / k for x in N]


def polaris_test(name, V, planes_pts, O=None, verbose=True):
    """planes_pts: for each face of D three of its corners (exact). O: centre (default centroid of hull corners of D)."""
    if O is None:
        H = hull(V)
        O = centroid([V[c] for c in H["corners"]])
    poles = []
    for pts in planes_pts:
        a = plane_pole(pts, O)
        if a is None:
            return {"error": "a face plane passes through the centre"}
        if not any(veq(a, b) for b in poles):
            poles.append(a)
    HP = hull(poles)
    r = {"distinct_face_planes_of_D": len(poles), "poles_hull_corners": len(HP["corners"]),
         "poles_hull_faces": len(HP["faces"]), "poles_inside": len(HP["inside"]),
         "poles_on_hull_not_corner": len(HP["boundary_not_corner"])}
    r["P1_polar_every_vertex_hull_corner_or_inside"] = not HP["boundary_not_corner"]
    r["P2_polar_one_inside_vertex_per_hull_face"] = len(HP["inside"]) == len(HP["faces"])
    # kernel K: corners = poles of the hull faces of the pole set, edges = pairs of adjacent hull faces
    Kc = []
    for h in HP["faces"]:
        Kc.append([x / h["k"] for x in h["N"]])
    adj = []
    for i, j in itertools.combinations(range(len(HP["faces"])), 2):
        if len(HP["faces"][i]["on"] & HP["faces"][j]["on"]) >= 2:
            # adjacent iff they share an edge of the pole hull
            pi, pj = HP["faces"][i]["poly"], HP["faces"][j]["poly"]
            ei = {frozenset(e) for e in zip(pi, pi[1:] + pi[:1])}
            ej = {frozenset(e) for e in zip(pj, pj[1:] + pj[:1])}
            if ei & ej:
                adj.append((i, j))
    on_line_out, on_line_any = 0, 0
    for p in V:
        c = sub(p, O)
        hit_out = hit_any = False
        for i, j in adj:
            a, b = Kc[i], Kc[j]
            u = sub(b, a)
            if vzero(cross(u, sub(c, a))):
                hit_any = True
                s = dot(sub(c, a), u) / dot(u, u)
                if sgn(s) < 0 or sgn(s - 1) > 0:
                    hit_out = True
        on_line_any += hit_any
        on_line_out += hit_out
    r["kernel_K_corners"] = len(Kc)
    r["kernel_K_edges"] = len(adj)
    r["corners_of_D"] = len(V)
    r["LAW_corners_on_an_edge_line_of_K"] = on_line_any
    r["LAW_corners_on_an_edge_line_of_K_outside_the_edge"] = on_line_out
    r["VERDICT_Vacuus_Polaris_possible"] = bool(r["P1_polar_every_vertex_hull_corner_or_inside"]
                                                and r["P2_polar_one_inside_vertex_per_hull_face"]
                                                and on_line_out == len(V))
    if verbose:
        print(name, "POLARIS", json.dumps(r), flush=True)
    return r


# ------------------------------------------------------------------------------------------- the solids
def icosahedron():
    P = []
    for s1 in (1, -1):
        for s2 in (1, -1):
            for k in range(3):
                v = [Q5(0), Q5(s1), PHI * s2]
                P.append(v[-k:] + v[:-k] if k else v)
    return P


def dodecahedron():
    P = [[Q5(a), Q5(b), Q5(c)] for a in (1, -1) for b in (1, -1) for c in (1, -1)]
    for s1 in (1, -1):
        for s2 in (1, -1):
            for k in range(3):
                v = [Q5(0), PHI.inv() * s1, PHI * s2]
                P.append(v[-k:] + v[:-k] if k else v)
    return P


def icosidodecahedron():
    P = []
    for s in (1, -1):
        for k in range(3):
            v = [Q5(0), Q5(0), PHI * s]
            P.append(v[-k:] + v[:-k] if k else v)
    for a in (1, -1):
        for b in (1, -1):
            for c in (1, -1):
                for k in range(3):
                    v = [Q5(Fr(a, 2)), PHI * Fr(b, 2), PHI * PHI * Fr(c, 2)]
                    P.append(v[-k:] + v[:-k] if k else v)
    return P


def solid_faces(P):
    H = hull(P)
    assert len(H["corners"]) == len(P) and not H["inside"]
    return H["faces"]


def equilateral_ratio(P, f):
    """for face f (regular polygon): h / r, h = height of the equilateral pyramid on f, r = distance of f from O."""
    p = f["poly"]
    c = centroid([P[v] for v in p])
    e2 = dot(sub(P[p[0]], P[p[1]]), sub(P[p[0]], P[p[1]]))
    R2 = dot(sub(P[p[0]], c), sub(P[p[0]], c))
    r2 = dot(c, c)
    assert vzero(cross(c, f["N"])), "face centre not on the face axis"
    return q5sqrt((e2 - R2) / r2), c


def pitted(P, faces, which, ratio_fn, sign=-1):
    """pyramids on the faces in `which` (inward sign -1, outward +1); tip = c (1 + sign * ratio)."""
    V = [list(p) for p in P]
    F = []
    for i, f in enumerate(faces):
        p = f["poly"]
        if i not in which:
            for k in range(1, len(p) - 1):
                F.append((p[0], p[k], p[k + 1]))
            continue
        ratio, c = ratio_fn(i, f)
        V.append(scal(Q5(1) + ratio * sign, c))
        T = len(V) - 1
        for a, b in zip(p, p[1:] + p[:1]):
            F.append((a, b, T))
    return V, F


def edge_lengths2(V, F):
    E = set()
    for f in F:
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            E.add(frozenset((a, b)))
    L = set()
    for e in E:
        a, b = tuple(e)
        d = sub(V[a], V[b])
        L.add(dot(d, d))
    return L, len(E)


def report_edges(name, V, F):
    L, nE = edge_lengths2(V, F)
    rec = {"edges": nE, "distinct_edge_lengths_squared": sorted(qstr(x) for x in L), "equilateral": len(L) == 1}
    print(name, "EDGES", json.dumps(rec), flush=True)
    return rec


def shadow17():
    I = icosahedron()
    faces = solid_faces(I)
    top = 0
    ring = sorted({v for f in faces if top in f["poly"] for v in f["poly"]} - {top})
    keep = [i for i in range(12) if i != top]
    nvec = I[top]                                         # five-fold axis (not unit)
    k0 = dot(I[ring[0]], nvec)
    assert all(dot(I[v], nvec) == k0 for v in ring)
    nn = dot(nvec, nvec)
    V = [I[i] for i in keep]
    idx = {v: j for j, v in enumerate(keep)}
    F = [tuple(idx[a] for a in f["poly"]) for f in faces if top not in f["poly"]]
    mir = {}
    for i in keep:
        if i in ring:
            mir[idx[i]] = idx[i]
        else:
            p = I[i]
            q = sub(p, scal((dot(p, nvec) - k0) * 2 / nn, nvec))
            V.append(q)
            mir[idx[i]] = len(V) - 1
    F2 = [tuple(mir[a] for a in f[::-1]) for f in F]
    return V, F + F2


def slice48():
    d = json.load(open(os.path.join(SHADOWS, "data", "form_V48_full_36.json")))
    V = [[Fr(x) for x in p] for p in d["coordinates_85_digits"]]
    return V, [tuple(f) for f in d["faces"]]


def main():
    res = {}
    # ---- the excavated and augmented dodecahedron (the 600-cell's slices at the dodecahedron height, equilateral forms)
    D = dodecahedron()
    Df = solid_faces(D)
    rat = lambda i, f: equilateral_ratio(D, f)
    ratio0, _ = equilateral_ratio(D, Df[0])
    print("dodecahedron: equilateral pit depth h/r =", qstr(ratio0), flush=True)
    Vx, Fx = pitted(D, Df, set(range(12)), rat, -1)
    res["excavated_dodecahedron"] = {"edges": report_edges("excavated", Vx, Fx)}
    r, Hx = vs_test("excavated", Vx, Fx)
    res["excavated_dodecahedron"]["vacuus_solid"] = r
    res["excavated_dodecahedron"]["control_t_equals_5-2sqrt5"] = r.get("t") is not None and \
        sp.simplify(sp.sympify(r["t"]) - (5 - 2 * sp.sqrt(5))) == 0
    res["excavated_dodecahedron"]["distinct_wall_planes"] = len(distinct_planes(Vx, Fx))
    res["excavated_dodecahedron"]["polaris"] = polaris_test("excavated", Vx, [[Vx[a] for a in f] for f in Fx])

    Va, Fa = pitted(D, Df, set(range(12)), rat, +1)
    res["augmented_dodecahedron"] = {"edges": report_edges("augmented", Va, Fa)}
    res["augmented_dodecahedron"]["vacuus_solid"] = vs_test("augmented", Va, Fa)[0]
    res["augmented_dodecahedron"]["polaris"] = polaris_test("augmented", Va, [[Va[a] for a in f] for f in Fa])
    # its 60 face planes: one distance from the centre (one orbit)
    O = [Q5(0)] * 3
    dists = {qstr(dot(pl, pl)) for pl in (plane_pole([Va[a] for a in f], O) for f in Fa)}
    res["augmented_dodecahedron"]["face_plane_pole_norms_squared"] = sorted(dists)
    # are its 12 tips on edge lines of the dodecahedron? (P* = dodecahedron reading)
    DE = hull(D)["edges"]
    tips_on = 0
    for T in Va[20:]:
        for e in DE:
            a, b = [D[v] for v in e]
            if vzero(cross(sub(b, a), sub(T, a))):
                tips_on += 1
                break
    res["augmented_dodecahedron"]["tips_on_dodecahedron_edge_lines"] = tips_on
    tipr = dot(Va[20], Va[20]) / dot(centroid([D[v] for v in Df[0]["poly"]]), centroid([D[v] for v in Df[0]["poly"]]))
    res["augmented_dodecahedron"]["tip_height_over_face_distance_squared"] = qstr(tipr)
    print("augmented extra", json.dumps({k: res["augmented_dodecahedron"][k] for k in
                                          ("face_plane_pole_norms_squared", "tips_on_dodecahedron_edge_lines",
                                           "tip_height_over_face_distance_squared")}), flush=True)

    # ---- the 12-dented icosahedron (vertex-first shadow = central slice, 42 vertices, 80 triangles)
    ID = icosidodecahedron()
    IDf = solid_faces(ID)
    pent = {i for i, f in enumerate(IDf) if len(f["poly"]) == 5}
    assert len(pent) == 12 and len(IDf) == 32
    Vd, Fd = pitted(ID, IDf, pent, lambda i, f: equilateral_ratio(ID, f), -1)
    res["12_dented_icosahedron"] = {"edges": report_edges("dented12", Vd, Fd)}
    res["12_dented_icosahedron"]["vacuus_solid"] = vs_test("dented12", Vd, Fd)[0]
    # which lambda would its pits need? pentagon pits: lambda_p; a flat triangle 'pit' (tip in the face) needs lambda = d_tri^2
    fp = IDf[min(pent)]
    ft = IDf[min(set(range(32)) - pent)]
    Tp = Vd[30]
    cp = centroid([ID[v] for v in fp["poly"]])
    lam_p = dot(Tp, cp)                                 # |T| d_p since T parallel to cp and |cp| = d_p
    ct = centroid([ID[v] for v in ft["poly"]])
    res["12_dented_icosahedron"]["lambda_pentagon_pits"] = qstr(lam_p)
    res["12_dented_icosahedron"]["lambda_needed_for_flat_triangles_d_tri^2"] = qstr(dot(ct, ct))
    res["12_dented_icosahedron"]["pentagon_pit_t_relative_to_pentagon"] = qstr(lam_p / dot(cp, cp))
    res["12_dented_icosahedron"]["polaris"] = polaris_test("dented12", Vd, [[Vd[a] for a in f] for f in Fd])
    print("dented12 extra", json.dumps({k: res["12_dented_icosahedron"][k] for k in (
        "lambda_pentagon_pits", "lambda_needed_for_flat_triangles_d_tri^2", "pentagon_pit_t_relative_to_pentagon")}),
        flush=True)

    # ---- Shadow-17 (two J11 glued on their pentagons)
    Vs, Fs = shadow17()
    res["shadow17"] = {"edges": report_edges("shadow17", Vs, Fs)}
    res["shadow17"]["vacuus_solid"] = vs_test("shadow17", Vs, Fs)[0]
    res["shadow17"]["polaris"] = polaris_test("shadow17", Vs, [[Vs[a] for a in f] for f in Fs])

    # ---- Slice-48 (85-digit rational coordinates; signs exact on them)
    V48, F48 = slice48()
    MARGIN[0] = None
    res["slice48"] = {"vacuus_solid": vs_test("slice48", V48, F48)[0]}
    res["slice48"]["smallest_nonzero_sign_quantity_VS"] = MARGIN[0]
    MARGIN[0] = None
    res["slice48"]["polaris"] = polaris_test("slice48", V48, [[V48[a] for a in f] for f in F48])
    res["slice48"]["smallest_nonzero_sign_quantity_polaris"] = MARGIN[0]
    res["slice48"]["largest_quantity_read_as_zero"] = ZEROS[0]
    print("slice48 margins", res["slice48"]["smallest_nonzero_sign_quantity_VS"],
          res["slice48"]["smallest_nonzero_sign_quantity_polaris"], "zeros up to", ZEROS[0], flush=True)

    # ---- controls
    C = {}
    # positive control 2: great dodecahedron = icosahedron with 20 triangular pits at depth 3 sqrt5 - 6 (#123)
    I = icosahedron()
    If = solid_faces(I)
    s_gd = Q5(-6, 3)
    Vg, Fg = pitted(I, If, set(range(20)), lambda i, f: (Q5(1) - s_gd, centroid([I[v] for v in f["poly"]])), -1)
    rg = vs_test("CONTROL+ great_dodecahedron", Vg, Fg)[0]
    C["great_dodecahedron_t"] = rg.get("t")
    C["great_dodecahedron_distinct_wall_planes"] = len(distinct_planes(Vg, Fg))
    C["great_dodecahedron_pass"] = bool(rg["VERDICT_Vacuus_Solid"]) and \
        sp.simplify(sp.sympify(rg["t"]) - (3 * sp.sqrt(5) - 6)) == 0 and C["great_dodecahedron_distinct_wall_planes"] == 12
    # positive Polaris control: the polar of the great dodecahedron member (corners = poles of its 12 wall planes,
    # face planes = polar planes of its 32 vertices) must pass the Polaris test: small stellated dodecahedron corners
    O = [Q5(0)] * 3
    pls = distinct_planes(Vg, Fg)
    corners = [plane_pole([Vg[a] for a in f], O) for f in pls]
    # face planes of the polar = polar planes of the member's vertices v: {x : v.x = 1}; give three points on each
    planes_pts = [three_points_on_polar_plane(v) for v in Vg]
    rp = polaris_test("CONTROL+ polar of great dodecahedron", corners, planes_pts, O=O)
    D_face_dist2 = dot(centroid([D[v] for v in Df[0]["poly"]]), centroid([D[v] for v in Df[0]["poly"]]))
    C["polaris_control_pass"] = rp["VERDICT_Vacuus_Polaris_possible"]
    # height of the 12 corners in units of the face distance of the kernel (a dodecahedron): expect sqrt5 (#123)
    HPk = hull([v for v in Vg])
    kc = [[x / h["k"] for x in h["N"]] for h in HPk["faces"]]        # kernel corners
    Kh = hull(kc)
    kf = Kh["faces"][0]
    kd2 = (kf["k"] * kf["k"]) / dot(kf["N"], kf["N"])
    hts = {qstr(dot(c, c) / kd2) for c in corners}
    C["polaris_control_corner_height_squared_over_kernel_face_distance_squared"] = sorted(hts)
    # negative controls
    Vn, Fn = [list(p) for p in Vx], list(Fx)
    Vn[20] = scal(Q5(Fr(9, 10)), Vn[20])                       # one pit of the excavated dodecahedron 10 % deeper
    C["one_pit_wrong_depth_excavated_fails"] = not vs_test("CONTROL- one pit deeper", Vn, Fn)[0]["VERDICT_Vacuus_Solid"]
    Vn = [list(p) for p in Vx]
    f0 = Df[0]["poly"]
    Vn[20] = add(Vn[20], scal(Q5(Fr(1, 20)), sub(D[f0[0]], D[f0[1]])))   # tip of face 0 moved sideways, depth kept
    C["one_tip_off_axis_fails"] = not vs_test("CONTROL- tip off axis", Vn, Fn)[0]["VERDICT_Vacuus_Solid"]
    Vn = [list(p) for p in Vg]
    Vn[12] = scal(Q5(Fr(4, 5)), Vn[12])                        # dented icosahedron: one pit to a wrong depth
    C["dented_icosahedron_one_pit_wrong_depth_fails"] = not vs_test("CONTROL- dented icosahedron wrong depth",
                                                                    Vn, Fg)[0]["VERDICT_Vacuus_Solid"]
    Vw, Fw = pitted(D, Df, set(range(12)), lambda i, f: (Q5(Fr(1, 2)), centroid([D[v] for v in f["poly"]])), -1)
    rw = vs_test("CONTROL uniform wrong depth (t=1/2)", Vw, Fw)[0]
    ew = report_edges("CONTROL uniform wrong depth", Vw, Fw)
    C["uniform_depth_half_reads_t_half_not_equilateral"] = rw.get("t") == "1/2" and not ew["equilateral"]
    print("CONTROLS", json.dumps(C), flush=True)
    res["controls"] = C
    json.dump(res, open(os.path.join(HERE, "..", "data", "results.json"), "w"), indent=1, default=str)
    ok = (res["excavated_dodecahedron"]["control_t_equals_5-2sqrt5"] and res["excavated_dodecahedron"]["edges"]["equilateral"]
          and res["augmented_dodecahedron"]["edges"]["equilateral"] and res["12_dented_icosahedron"]["edges"]["equilateral"]
          and res["shadow17"]["edges"]["equilateral"] and all(v for k, v in C.items() if isinstance(v, bool)))
    print("FINAL ok" if ok else "FINAL FAIL (a control or construction check failed)", flush=True)


def distinct_planes(V, F):
    O = [V[0][0] * 0] * 3
    out, poles = [], []
    for f in F:
        a = plane_pole([V[x] for x in f], O)
        if not any(veq(a, b) for b in poles):
            poles.append(a)
            out.append(f)
    return out


def three_points_on_polar_plane(v):
    """three affinely independent points x with v.x = 1 (exact)."""
    i = max(range(3), key=lambda k: abs(float(v[k])))
    base = [Q5(0)] * 3
    base[i] = Q5(1) / v[i]
    pts = [base]
    for j in range(3):
        if j == i:
            continue
        p = list(base)
        p[j] = p[j] + 1
        p[i] = p[i] - v[j] / v[i]
        pts.append(p)
    return pts


if __name__ == "__main__":
    main()
