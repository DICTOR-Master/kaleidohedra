"""The Vacuus family and the 120 wedges inside DICTO's Euclid-Kepler-Pacioli (EKP) cell (#8).  DICTO, 4 Dec 2026:
"the vacuus in the ekp sounds intriguing".  Exact in Q(sqrt5) (Q5 of study 2026-10-27-4d-shadows); hulls proposed by floats,
every face verified exactly (hull() of study 2026-12-04-deltahedra-vacuus, reused with its tests vs_test and polaris_test).

EKP cell (#8, units cube edge 2): cube corners (+-1, +-1, +-1); Euclid's roof vertices = cyclic permutations of (0, +-1/phi, +-phi);
dodecahedron D = cube corners + roof vertices (edge 2/phi); icosahedron I = cyclic permutations of (0, +-1/phi, +-1/phi^2) (edge
2/phi^2, the roof vertices folded back through the cube faces); octahedron on the cube-face centres; stella = the two tetrahedra on
alternate cube corners; great stellated dodecahedron (GSD) = I with a spike on every face, tips at the 20 corners of D.

Definitions (DICTO's, #123 Sec. 3 and Sec. 7, quoted in the README):
  Vacuus-Solid (P, t): core corner c_f = lambda n_f / d_f on each face axis, pit = pyramid (face, c_f), t = lambda / min d_f^2;
  P less the pits.  Vacuus-Polaris: the polar reciprocal of a Vacuus-Solid, one corner for each distinct wall plane (its pole);
  its corners lie on the edge lines of P*; in two members several extended edges meet at single points on the face axes of
  P*, "so the twin is a spiked P*".

Checks A (wedges), B (Vacuus identification), C (the EKP network), controls.  Prints PROGRESS lines; FINAL ok only if every
check and every control holds.  With Claude (Anthropic).
"""
import itertools
import json
import os
import sys
from collections import Counter
from fractions import Fraction as Fr

HERE = os.path.dirname(os.path.abspath(__file__))
STUDY = os.path.join(HERE, "..")
DV = os.path.join(HERE, "..", "..", "2026-12-04-deltahedra-vacuus", "scripts")
sys.path.insert(0, DV)
from deltahedra_vacuus import (Q5, PHI, hull, vs_test, polaris_test, plane_pole, distinct_planes,  # noqa: E402
                               three_points_on_polar_plane, centroid, icosahedron, solid_faces, pitted, qstr,
                               add, sub, scal, dot, cross, vzero, veq, fl, iszero, edge_lengths2)
import sympy as sp  # noqa: E402

IPHI = PHI.inv()
ZERO = Q5(0)
O = [ZERO, ZERO, ZERO]
RES = {}
ALL = []          # (name, bool) of every check that FINAL ok requires


def need(name, ok):
    ok = bool(ok)
    ALL.append((name, ok))
    print(("ok   " if ok else "FAIL ") + name, flush=True)
    return ok


def cyc(v):
    return [v, [v[2], v[0], v[1]], [v[1], v[2], v[0]]]


def det3(a, b, c):
    return dot(a, cross(b, c))


def tetvol(a, b, c, d):
    v = det3(sub(b, a), sub(c, a), sub(d, a)) / 6
    return v if v.sign() >= 0 else -v


def solid_volume(V, faces):
    """volume of a convex solid from its exact hull faces (fan from the origin, which is inside)."""
    s = ZERO
    for f in faces:
        p = f["poly"]
        for k in range(1, len(p) - 1):
            s = s + tetvol(O, V[p[0]], V[p[k]], V[p[k + 1]])
    return s


def parallel_same(u, v):
    return vzero(cross(u, v)) and dot(u, v).sign() > 0


def in_list(p, L):
    return [i for i, q in enumerate(L) if veq(p, q)]


def sym(x):
    return sp.nsimplify(sp.sympify(qstr(x)))


# --------------------------------------------------------------------------------------------- the EKP points (exact)
CUBE = [[Q5(a), Q5(b), Q5(c)] for a in (1, -1) for b in (1, -1) for c in (1, -1)]
ROOF = [p for s1 in (1, -1) for s2 in (1, -1) for p in cyc([ZERO, IPHI * s1, PHI * s2])]
ICO = [p for s1 in (1, -1) for s2 in (1, -1) for p in cyc([ZERO, IPHI * s1, IPHI * IPHI * s2])]
D = CUBE + ROOF
I = ICO


def main():
    print("PROGRESS 0.00 start", flush=True)
    # ---------------------------------------------------------------- 0. #8's own data match the exact points
    data = json.load(open(os.path.join(HERE, "..", "..", "..", "papers", "ekp", "data", "ekp-cell.json")))
    cand = [ZERO, Q5(1), Q5(-1), IPHI, -IPHI, IPHI * IPHI, -(IPHI * IPHI), PHI, -PHI]

    def snap(p):
        out = []
        for x in p:
            m = [c for c in cand if abs(float(c) - x) < 1e-9]
            assert len(m) == 1, (p, x)
            out.append(m[0])
        return out
    nodes = [snap(p) for p in data["nodes"]]
    need("data: #8's 13 nodes = the cube corner (1,1,1) and the 12 icosahedron corners",
         veq(nodes[0], [Q5(1)] * 3) and len(nodes) == 13 and all(len(in_list(p, I)) == 1 for p in nodes[1:])
         and len({tuple(map(lambda q: (q.a, q.b), p)) for p in nodes[1:]}) == 12)
    star = [[snap(p) for p in tri] for tri in data["solids"]["star"]["faces"]]
    ico_data = [[snap(p) for p in tri] for tri in data["solids"]["ico"]["faces"]]
    need("data: #8's star (GSD) has 60 triangles, each two icosahedron corners and one dodecahedron corner",
         len(star) == 60 and all(sum(len(in_list(p, I)) for p in t) == 2 and sum(len(in_list(p, D)) for p in t) == 1 for t in star))
    need("data: #8's icosahedron has 20 faces on the 12 exact corners",
         len(ico_data) == 20 and all(all(len(in_list(p, I)) == 1 for p in t) for t in ico_data))

    Dh = hull(D)
    Ih = hull(I)
    need("D is a dodecahedron (12 pentagons, 20 corners), I an icosahedron (20 triangles, 12 corners)",
         len(Dh["faces"]) == 12 and all(len(f["poly"]) == 5 for f in Dh["faces"]) and len(Dh["corners"]) == 20
         and len(Ih["faces"]) == 20 and all(len(f["poly"]) == 3 for f in Ih["faces"]) and len(Ih["corners"]) == 12)
    eD2 = {dot(sub(D[a], D[b]), sub(D[a], D[b])) for a, b in (tuple(e) for e in Dh["edges"])}
    eI2 = {dot(sub(I[a], I[b]), sub(I[a], I[b])) for a, b in (tuple(e) for e in Ih["edges"])}
    need("edges: D 2/phi, I 2/phi^2 (squares exact)", eD2 == {Q5(4) * IPHI * IPHI} and eI2 == {Q5(4) * IPHI * IPHI * IPHI * IPHI})
    print("PROGRESS 0.10 data and solids", flush=True)

    # ---------------------------------------------------------------- A. dual position and the 120 wedges
    A = {}
    # each I corner on the axis of exactly one D face; each D corner on the axis of exactly one I face; edge midpoints share axes
    a_face = []
    for a in I:
        m = [k for k, f in enumerate(Dh["faces"]) if parallel_same(a, f["N"])]
        a_face.append(m)
    u_face = []
    for u in D:
        m = [k for k, f in enumerate(Ih["faces"]) if parallel_same(u, f["N"])]
        u_face.append(m)
    Dmid = [scal(Q5(Fr(1, 2)), add(D[a], D[b])) for a, b in (tuple(e) for e in Dh["edges"])]
    Imid = [scal(Q5(Fr(1, 2)), add(I[a], I[b])) for a, b in (tuple(e) for e in Ih["edges"])]
    mid_match = [[j for j, q in enumerate(Dmid) if parallel_same(p, q)] for p in Imid]
    A["dual_position"] = (all(len(m) == 1 for m in a_face) and len({m[0] for m in a_face}) == 12
                          and all(len(m) == 1 for m in u_face) and len({m[0] for m in u_face}) == 20
                          and all(len(m) == 1 for m in mid_match) and len({m[0] for m in mid_match}) == 30)
    need("A1 dual position: every I corner on a D face axis, every D corner on an I face axis, edge midpoints on common 2-fold axes",
         A["dual_position"])
    # D edges and I edges cross at right angles (directions perpendicular) along common 2-fold axes
    perp = True
    for ie, j in zip((tuple(e) for e in Ih["edges"]), (m[0] for m in mid_match)):
        de = tuple(Dh["edges"][j])
        if not iszero(dot(sub(I[ie[0]], I[ie[1]]), sub(D[de[0]], D[de[1]]))):
            perp = False
    need("A1b each D edge at right angles to the I edge on its 2-fold axis", perp)

    # the 120 Mobius cones: (I corner a, I face centre c, I edge midpoint m)
    wedges = []
    for fi, f in enumerate(Ih["faces"]):
        p = f["poly"]
        c = centroid([I[v] for v in p])
        for x, y in zip(p, p[1:] + p[:1]):
            m = scal(Q5(Fr(1, 2)), add(I[x], I[y]))
            wedges.append({"a": x, "f": fi, "c": c, "m": m})
            wedges.append({"a": y, "f": fi, "c": c, "m": m})
    need("A2 120 wedges", len(wedges) == 120)
    VD = solid_volume(D, Dh["faces"])
    VI = solid_volume(I, Ih["faces"])
    # D piece over each wedge: (O, D face centre on a's axis, D corner on c's axis, D edge midpoint on m's axis)
    Dpiece, Ipiece = [], []
    for w in wedges:
        F = Dh["faces"][a_face[w["a"]][0]]
        Fc = centroid([D[v] for v in F["poly"]])
        u = [k for k in range(20) if parallel_same(D[k], w["c"])]
        mm = [q for q in Dmid if parallel_same(q, w["m"])]
        assert len(u) == 1 and len(mm) == 1
        assert u[0] in F["poly"]                                   # the D corner belongs to that D face
        Dpiece.append(tetvol(O, Fc, D[u[0]], mm[0]))
        Ipiece.append(tetvol(O, I[w["a"]], w["c"], w["m"]))
    need("A3 the 120 D pieces are equal and fill D; the 120 I pieces are equal and fill I",
         len(set(Dpiece)) == 1 and len(set(Ipiece)) == 1 and sum(Dpiece, ZERO) == VD and sum(Ipiece, ZERO) == VI)
    # D centre tetrahedron = 2 wedges (across the 5-2 mirror), Cleo-Icos = 6 wedges (3 pairs across the 3-2 mirror)
    dtet = VD / 60
    cleo = VI / 20
    need("A4 D centre tetrahedron = 2 wedge pieces, Cleo-Icos = 6 wedge pieces (volumes)",
         dtet == Dpiece[0] * 2 and cleo == Ipiece[0] * 6)
    A["V_dodecahedron"] = qstr(VD)
    A["V_icosahedron"] = qstr(VI)
    A["V_D_tetrahedron"] = qstr(dtet)
    A["V_Cleo_Icos"] = qstr(cleo)
    A["ratio_CleoIcos_over_Dtet"] = qstr(cleo / dtet)
    A["ratio_per_wedge_I_over_D"] = qstr(Ipiece[0] / Dpiece[0])
    A["V_per_wedge_D"] = qstr(Dpiece[0])
    A["V_per_wedge_I"] = qstr(Ipiece[0])
    print("A volumes", json.dumps(A), flush=True)
    print("PROGRESS 0.30 wedges", flush=True)

    # ---- the octahedral wedges (48) and the solids of the cell
    OCT = [[Q5(s) if i == k else ZERO for i in range(3)] for k in range(3) for s in (1, -1)]
    T1 = [p for p in CUBE if (p[0] * p[1] * p[2]).sign() > 0]
    T2 = [p for p in CUBE if (p[0] * p[1] * p[2]).sign() < 0]
    owedges = []
    for k in range(3):
        for s in (1, -1):
            e = [Q5(s) if i == k else ZERO for i in range(3)]
            others = [i for i in range(3) if i != k]
            for s1 in (1, -1):
                for s2 in (1, -1):
                    corner = list(e)
                    corner[others[0]] = Q5(s1)
                    corner[others[1]] = Q5(s2)
                    for j, sj in ((others[0], s1), (others[1], s2)):
                        mid = list(e)
                        mid[j] = Q5(sj)
                        owedges.append({"p": [e, corner, mid]})
    need("A5 48 octahedral wedges (4-fold, 3-fold, 2-fold)", len(owedges) == 48)
    iw = [[I[w["a"]], w["c"], w["m"]] for w in wedges]
    ow = [w["p"] for w in owedges]

    def face_cones(V):
        H = hull(V)
        cones = []
        for f in H["faces"]:
            p = f["poly"]
            ins = []
            cen = centroid([V[v] for v in p])
            for x, y in zip(p, p[1:] + p[:1]):
                n = cross(V[x], V[y])
                if dot(n, cen).sign() < 0:
                    n = scal(Q5(-1), n)
                ins.append(n)
            cones.append(ins)
        return H, cones

    def union_report(V, W):
        H, cones = face_cones(V)
        inside = [[k for k, cn in enumerate(cones) if all(dot(n, q).sign() >= 0 for n in cn for q in w)] for w in W]
        ok = all(len(x) == 1 for x in inside)
        per = Counter(x[0] for x in inside if len(x) == 1)
        cut = sum(1 for x in inside if len(x) == 0)
        return {"faces": len(H["faces"]), "unions": ok, "wedges_per_face": sorted(set(per.values())) if ok else None,
                "wedges_cut_by_face_cones": cut}
    sol = {"dodecahedron": D, "icosahedron": I, "octahedron": OCT, "cube": CUBE, "tetrahedron_1": T1, "tetrahedron_2": T2}
    A["centre_pieces_vs_120"] = {k: union_report(v, iw) for k, v in sol.items()}
    A["centre_pieces_vs_48"] = {k: union_report(v, ow) for k, v in sol.items()}
    print("A unions 120", json.dumps(A["centre_pieces_vs_120"]), flush=True)
    print("A unions 48", json.dumps(A["centre_pieces_vs_48"]), flush=True)
    need("A6 expected: D (10 per face), I (6), octahedron (15) unions of the 120; cube and tetrahedra not",
         A["centre_pieces_vs_120"]["dodecahedron"]["wedges_per_face"] == [10]
         and A["centre_pieces_vs_120"]["icosahedron"]["wedges_per_face"] == [6]
         and A["centre_pieces_vs_120"]["octahedron"]["wedges_per_face"] == [15]
         and not A["centre_pieces_vs_120"]["cube"]["unions"] and not A["centre_pieces_vs_120"]["tetrahedron_1"]["unions"]
         and not A["centre_pieces_vs_120"]["tetrahedron_2"]["unions"])
    need("A7 expected: octahedron (6 per face), cube (8), tetrahedra (12) unions of the 48; D and I not",
         A["centre_pieces_vs_48"]["octahedron"]["wedges_per_face"] == [6]
         and A["centre_pieces_vs_48"]["cube"]["wedges_per_face"] == [8]
         and A["centre_pieces_vs_48"]["tetrahedron_1"]["wedges_per_face"] == [12]
         and A["centre_pieces_vs_48"]["tetrahedron_2"]["wedges_per_face"] == [12]
         and not A["centre_pieces_vs_48"]["dodecahedron"]["unions"] and not A["centre_pieces_vs_48"]["icosahedron"]["unions"])
    # the common symmetry: signed permutation matrices keeping I (and D) -> 24 = m-3
    perms = list(itertools.permutations(range(3)))
    keepI, keepD = [], []
    for pm in perms:
        for sg in itertools.product((1, -1), repeat=3):
            g = lambda v: [v[pm[i]] * sg[i] for i in range(3)]
            if all(in_list(g(p), I) for p in I):
                keepI.append((pm, sg))
            if all(in_list(g(p), D) for p in D):
                keepD.append((pm, sg))
    A["cube_symmetries_keeping_I"] = len(keepI)
    A["cube_symmetries_keeping_D"] = len(keepD)
    need("A8 the cube symmetries keeping I are 24 (m-3, even permutations with all sign changes), the same 24 keep D",
         len(keepI) == 24 and keepI == keepD and all(pm in [(0, 1, 2), (1, 2, 0), (2, 0, 1)] for pm, _ in keepI))
    # mirror planes: icosahedral (normal = 2-fold axis = I edge midpoint), octahedral (normals e_i, e_i +- e_j)
    imir = []
    for q in Imid:
        if not any(vzero(cross(q, r)) for r in imir):
            imir.append(q)
    omir = [[Q5(1), ZERO, ZERO], [ZERO, Q5(1), ZERO], [ZERO, ZERO, Q5(1)]]
    for i, j in itertools.combinations(range(3), 2):
        for s in (1, -1):
            n = [ZERO] * 3
            n[i], n[j] = Q5(1), Q5(s)
            omir.append(n)
    common = [n for n in omir if any(vzero(cross(n, q)) for q in imir)]

    def cut_by(W, mirrors):
        c = 0
        for w in W:
            if any(any(dot(n, q).sign() > 0 for q in w) and any(dot(n, q).sign() < 0 for q in w) for n in mirrors):
                c += 1
        return c
    A["mirrors_icosahedral"] = len(imir)
    A["mirrors_octahedral"] = len(omir)
    A["mirrors_common"] = len(common)
    A["icosahedral_wedges_cut_by_octahedral_mirrors"] = cut_by(iw, omir)
    A["octahedral_wedges_cut_by_icosahedral_mirrors"] = cut_by(ow, imir)
    # per octant: 15 icosahedral wedges, 6 octahedral wedges; the octant is 3 m-3 domains (3-fold axis through its centre)
    need("A9 15 icosahedral mirrors, 9 octahedral, the 3 coordinate planes common", len(imir) == 15 and len(omir) == 9 and len(common) == 3)
    print("A mirrors", A["mirrors_icosahedral"], A["mirrors_octahedral"], A["mirrors_common"],
          "icosahedral wedges cut by octahedral mirrors", A["icosahedral_wedges_cut_by_octahedral_mirrors"],
          "octahedral wedges cut by icosahedral mirrors", A["octahedral_wedges_cut_by_icosahedral_mirrors"], flush=True)
    # Cleo-Oct and Cleo-Icos: 8 I faces in the octahedron's face planes, inside its faces
    Oh_ = hull(OCT)
    VO = solid_volume(OCT, Oh_["faces"])
    shared = 0
    for f in Oh_["faces"]:
        for g in Ih["faces"]:
            if all(iszero(dot(f["N"], I[v]) - f["k"]) for v in g["poly"]):
                # I face inside the octahedron face (closed): all its corners satisfy the octahedron face's edge-cone tests
                shared += 1
    A["I_faces_in_octahedron_face_planes"] = shared
    A["V_octahedron"] = qstr(VO)
    A["V_Cleo_Oct"] = qstr(VO / 8)
    A["V_Cleo_Oct_minus_Cleo_Icos"] = qstr(VO / 8 - VI / 20)
    need("A10 8 I faces lie in the octahedron's 8 face planes (one each): Cleo-Icos inside Cleo-Oct there", shared == 8)
    # tetrahedra / cube volumes for the record
    A["V_cube"] = qstr(solid_volume(CUBE, hull(CUBE)["faces"]))
    A["V_tetrahedron"] = qstr(solid_volume(T1, hull(T1)["faces"]))
    RES["A"] = A
    print("PROGRESS 0.50 A done", flush=True)

    # ---------------------------------------------------------------- B. the Vacuus family in the cell
    B = {}
    # B1 the excavated EKP dodecahedron: D less the 12 pyramids from its faces to the I corners on their axes
    V1 = [list(p) for p in D] + [list(p) for p in I]
    F1 = []
    for k, f in enumerate(Dh["faces"]):
        tip = [j for j in range(12) if a_face[j][0] == k]
        assert len(tip) == 1
        p = f["poly"]
        for x, y in zip(p, p[1:] + p[:1]):
            F1.append((x, y, 20 + tip[0]))
    r1, H1 = vs_test("B1 EKP dodecahedron less pits to the EKP icosahedron corners", V1, F1)
    B["excavated"] = r1
    t1 = r1.get("t")
    need("B1 the EKP dodecahedron with its pits ending at the 12 EKP icosahedron nodes is Vacuus-Solid (dodecahedron, 5 - 2 sqrt5)",
         r1["VERDICT_Vacuus_Solid"] and t1 is not None and sp.simplify(sp.sympify(t1) - (5 - 2 * sp.sqrt(5))) == 0)
    L1, nE1 = edge_lengths2(V1, F1)
    B["excavated_edges"] = {"count": nE1, "lengths_squared": sorted(qstr(x) for x in L1)}
    need("B1b all 90 edges equal (2/phi): the equal-edged member, Wenninger's excavated dodecahedron",
         nE1 == 90 and L1 == {Q5(4) * IPHI * IPHI})
    walls1 = distinct_planes(V1, F1)
    B["excavated_distinct_wall_planes"] = len(walls1)
    wall_in_I_plane = all(any(all(iszero(dot(g["N"], V1[v]) - g["k"]) for v in f) for g in Ih["faces"]) for f in F1)
    need("B1c its 60 walls lie in the 20 face planes of the EKP icosahedron (its own core)", len(walls1) == 20 and wall_in_I_plane)
    # B2 the polarity of the cell: one sphere in which D and I are each other's polars
    f0 = Dh["faces"][a_face[0][0]]
    # pole of {N.x = k} in the sphere rho: rho^2 N / k ; set = I[0]
    comp = next(i for i in range(3) if not iszero(f0["N"][i]))
    rho2 = I[0][comp] * f0["k"] / f0["N"][comp]

    def pole(N, k):
        return scal(rho2 / k, N)
    polD = [pole(f["N"], f["k"]) for f in Dh["faces"]]
    polI = [pole(f["N"], f["k"]) for f in Ih["faces"]]
    ok2 = (sorted(i for p in polD for i in in_list(p, I)) == list(range(12))
           and sorted(i for p in polI for i in in_list(p, D)) == list(range(20)))
    B["rho_squared"] = qstr(rho2)
    need("B2 one sphere (rho^2 = " + qstr(rho2) + ") makes the EKP dodecahedron and icosahedron each other's polars", ok2)
    # B3 the polar twin of B1 in that sphere: poles of the 20 wall planes = the 20 D corners = the GSD tips
    wpoles = []
    for f in walls1:
        a, b, c = [V1[v] for v in f]
        N = cross(sub(b, a), sub(c, a))
        wpoles.append(pole(N, dot(N, a)))
    hit = sorted(i for p in wpoles for i in in_list(p, D))
    need("B3 the poles of the 20 wall planes are exactly the 20 corners of the EKP dodecahedron (the GSD's tips)",
         len(wpoles) == 20 and hit == list(range(20)))
    # law: each pole on edge lines of P* = I, outside the edge; count lines
    Iedges = [tuple(e) for e in Ih["edges"]]
    nlines = []
    for p in wpoles:
        n = 0
        for x, y in Iedges:
            u = sub(I[y], I[x])
            if vzero(cross(u, sub(p, I[x]))):
                s = dot(sub(p, I[x]), u) / dot(u, u)
                if s.sign() < 0 or (s - 1).sign() > 0:
                    n += 1
        nlines.append(n)
    B["twin_corner_on_extended_I_edges"] = sorted(set(nlines))
    need("B3b each twin corner lies on 3 extended edges of the EKP icosahedron (P*), outside the edges", set(nlines) == {3})
    # heights: |pole| / r_I = 3 (#123 Sec. 7)
    g0 = Ih["faces"][0]
    rI2 = g0["k"] * g0["k"] / dot(g0["N"], g0["N"])
    hts = {dot(p, p) / rI2 for p in wpoles}
    B["twin_height_squared_over_I_face_distance_squared"] = sorted(qstr(h) for h in hts)
    need("B3c twin corners at height 3 over the icosahedron's face distance (#123 Sec. 7)", hts == {Q5(9)})
    # B4 the spiked P*: I with the pyramid (face, twin corner on its axis) on every face = #8's GSD, triangle for triangle
    spiked = set()
    for gi, g in enumerate(Ih["faces"]):
        u = [k for k in range(20) if u_face[k][0] == gi]
        assert len(u) == 1
        p = g["poly"]
        for x, y in zip(p, p[1:] + p[:1]):
            spiked.add(frozenset([("I", x), ("D", u[0])]) | frozenset([("I", y)]))
    gsd = set()
    for t in star:
        key = []
        for p in t:
            ii, dd = in_list(p, I), in_list(p, D)
            key.append(("I", ii[0]) if ii else ("D", dd[0]))
        gsd.add(frozenset(key))
    need("B4 the twin as a spiked P* (EKP icosahedron + 20 spikes to the poles) is #8's great stellated dodecahedron, all 60 triangles",
         spiked == gsd and len(gsd) == 60)
    # the polaris test of study deltahedra-vacuus, on the twin (unit sphere; corners = poles of the wall planes,
    # face planes = polar planes of the 32 corners of B1)
    corners_u = [plane_pole([V1[v] for v in f], O) for f in walls1]
    rp = polaris_test("B5 polar twin of B1 (unit sphere)", corners_u, [three_points_on_polar_plane(v) for v in V1], O=O)
    B["polaris_test_on_twin"] = rp
    need("B5 polaris test (deltahedra-vacuus) passes on the twin: 32 poles, 20 on the hull, 12 inside; corners on kernel edge lines",
         rp["VERDICT_Vacuus_Polaris_possible"])
    # volumes
    Vspike = tetvol(D[0], *[I[v] for v in Ih["faces"][u_face[0][0]]["poly"]])
    VG = VI + 20 * Vspike
    pits = ZERO
    for k, f in enumerate(Dh["faces"]):
        tip = I[[j for j in range(12) if a_face[j][0] == k][0]]
        p = f["poly"]
        for j in range(1, len(p) - 1):
            pits = pits + tetvol(tip, D[p[0]], D[p[j]], D[p[j + 1]])
    VX = VD - pits
    B["V_GSD"] = qstr(VG)
    B["V_GSD_float"] = float(VG)
    B["V_excavated"] = qstr(VX)
    B["V_excavated_float"] = float(VX)
    B["V_GSD_per_wedge"] = qstr(VG / 120)
    B["V_excavated_per_wedge"] = qstr(VX / 120)
    need("B6 GSD volume = #8's 2.918 (to 3 decimals)", abs(float(VG) - 2.918) < 0.0006)
    # B7 is the GSD (the solid it bounds) itself a Vacuus-Solid? (#8's triangles; corners 20 hull + 12 inside)
    VG_list = [list(p) for p in D] + [list(p) for p in I]
    FG = []
    for t in gsd:
        FG.append(tuple(sorted((20 + i) if kind == "I" else i for kind, i in t)))
    rg, _ = vs_test("B7 GSD region as a Vacuus-Solid?", VG_list, FG)
    B["GSD_as_Vacuus_Solid"] = {k: v for k, v in rg.items() if k.startswith("VS") or k.startswith("VERDICT")}
    need("B7 the GSD region is not a Vacuus-Solid (its 20 hull corners have 3 edges, not 6; no hull face is pitted)",
         not rg["VERDICT_Vacuus_Solid"] and not rg["VS3_parity_hull_corner_degree_twice_hull_degree"]
         and not rg["VS4_each_hull_face_fully_pitted_and_nothing_else"])
    # B8 reading of the test on the surface planes only: 12 pentagram planes (applies alike to the small stellated dodecahedron)
    rr = polaris_test("B8 GSD region, its own 12 face planes", VG_list, [[VG_list[v] for v in f] for f in FG], O=O)
    B["GSD_region_own_planes_polaris"] = {k: rr[k] for k in ("distinct_face_planes_of_D", "poles_inside", "VERDICT_Vacuus_Polaris_possible")}
    # B9 the EKP dodecahedron less the icosahedron: I strictly inside D (no I corner on D's surface), so a cavity, not pits
    rD2 = Dh["faces"][0]["k"] * Dh["faces"][0]["k"] / dot(Dh["faces"][0]["N"], Dh["faces"][0]["N"])
    RI2 = dot(I[0], I[0])
    B["I_circumradius_sq"] = qstr(RI2)
    B["D_face_distance_sq"] = qstr(rD2)
    B["RI_over_rD_squared"] = qstr(RI2 / rD2)
    need("B9 R_I = (5 - 2 sqrt5) r_D exactly (the pit depth); I strictly inside D", RI2 / rD2 == Q5(45, -20) and (RI2 - rD2).sign() < 0)
    RES["B"] = B
    print("B", json.dumps({k: v for k, v in B.items() if k not in ("excavated", "polaris_test_on_twin")}), flush=True)
    print("PROGRESS 0.70 B done", flush=True)

    # ---------------------------------------------------------------- C. the EKP network in Vacuus terms
    C = {}
    cells = [(x, y, z) for x in (-1, 0, 1) for y in (-1, 0, 1) for z in (-1, 0, 1)]

    def shift(p, c):
        return [p[i] + 2 * c[i] for i in range(3)]
    even = [c for c in cells if sum(c) % 2 == 0]
    odd = [c for c in cells if sum(c) % 2 != 0]
    # the 12 roof tips of the centre GSD: each an I corner of exactly one odd cell (a face neighbour)
    roof_hits = []
    for r in ROOF:
        hits = [(c, j) for c in odd for j in range(12) if veq(r, shift(I[j], c))]
        roof_hits.append(hits)
    ok_roof = all(len(h) == 1 and sum(abs(x) for x in h[0][0]) == 1 for h in roof_hits)
    C["roof_tips_each_on_one_face_neighbour_icosahedron"] = ok_roof
    need("C1 each of the centre GSD's 12 roof tips is a corner of exactly one icosahedron, in a face-neighbour (odd) cell", ok_roof)
    # the 8 cube-corner tips: shared by 4 even GSDs
    cc = []
    for p in CUBE:
        n = sum(1 for c in even for k in range(20) if veq(p, shift(D[k], c)))
        cc.append(n)
    C["GSDs_at_each_cube_corner"] = sorted(set(cc))
    need("C2 each cube-corner tip is shared by 4 even-cell GSDs (tip to tip)", set(cc) == {4})
    # every corner of an odd icosahedron is a tip of exactly one even GSD (checked for the odd face neighbour (1,0,0))
    c0 = (1, 0, 0)
    even2 = [(x, y, z) for x in range(-2, 3) for y in range(-2, 3) for z in range(-2, 3) if (x + y + z) % 2 == 0]   # all cells round c0
    per = []
    for j in range(12):
        q = shift(I[j], c0)
        per.append(sum(1 for c in even2 for k in range(20) if veq(q, shift(D[k], c))))
    need("C3 every corner of an odd-cell icosahedron is a tip of exactly one even-cell GSD", set(per) == {1})
    C["odd_icosahedron_corner_tip_counts"] = sorted(set(per))
    RES["C"] = C
    print("PROGRESS 0.80 C done", flush=True)

    # ---------------------------------------------------------------- controls
    K = {}
    # + great dodecahedron = Vacuus-Solid (icosahedron, 3 sqrt5 - 6)
    Ic = icosahedron()
    Icf = solid_faces(Ic)
    s_gd = Q5(-6, 3)
    Vg, Fg = pitted(Ic, Icf, set(range(20)), lambda i, f: (Q5(1) - s_gd, centroid([Ic[v] for v in f["poly"]])), -1)
    rgd = vs_test("CONTROL+ great dodecahedron", Vg, Fg)[0]
    need("CONTROL+ great dodecahedron = Vacuus-Solid (icosahedron, 3 sqrt5 - 6), walls in 12 planes",
         rgd["VERDICT_Vacuus_Solid"] and sp.simplify(sp.sympify(rgd["t"]) - (3 * sp.sqrt(5) - 6)) == 0
         and len(distinct_planes(Vg, Fg)) == 12)
    # + its polar twin = the small stellated dodecahedron: poles of the 12 wall planes = the SSD tips, each where the planes of the
    # five neighbours of a kernel face meet (stellation, built independently), on 5 extended kernel edges; spiked kernel = SSD
    pls = distinct_planes(Vg, Fg)
    tw = [plane_pole([Vg[a] for a in f], O) for f in pls]
    rpc = polaris_test("CONTROL+ polar of great dodecahedron", tw, [three_points_on_polar_plane(v) for v in Vg], O=O)
    Hk = hull(Vg)
    kern = [[x / h["k"] for x in h["N"]] for h in Hk["faces"]]                     # kernel dodecahedron corners
    Kh = hull(kern)
    ssd_tips = []
    for fi, f in enumerate(Kh["faces"]):
        nb = [g for gi, g in enumerate(Kh["faces"]) if gi != fi and len(set(f["poly"]) & set(g["poly"])) == 2]
        assert len(nb) == 5
        # solve N.x = k for three neighbours, check the other two
        n1, n2, n3 = [g["N"] for g in nb[:3]]
        dd = det3(n1, n2, n3)
        k1, k2, k3 = [g["k"] for g in nb[:3]]
        # Cramer: x = (k1 (n2 x n3) + k2 (n3 x n1) + k3 (n1 x n2)) / det
        xs = scal(dd.inv(), add(add(scal(k1, cross(n2, n3)), scal(k2, cross(n3, n1))), scal(k3, cross(n1, n2))))
        assert all(iszero(dot(g["N"], xs) - g["k"]) for g in nb)
        ssd_tips.append(xs)
    same = sorted(i for p in tw for i in in_list(p, ssd_tips)) == list(range(12))
    need("CONTROL+ twin of the great dodecahedron: polaris test passes and its 12 corners = the small stellated dodecahedron's tips (stellation)",
         rpc["VERDICT_Vacuus_Polaris_possible"] and same)
    K["ssd_polaris"] = rpc["VERDICT_Vacuus_Polaris_possible"]
    # the same surface-planes reading of B8 on the SSD region (kernel + 12 pentagonal spikes): 12 planes, no pole inside
    VS_ = [list(p) for p in kern] + ssd_tips
    FS_ = []
    for fi, f in enumerate(Kh["faces"]):
        p = f["poly"]
        for x_, y_ in zip(p, p[1:] + p[:1]):
            FS_.append((x_, y_, len(kern) + fi))
    rs = polaris_test("CONTROL reading: SSD region, its own face planes", VS_, [[VS_[v] for v in f] for f in FS_], O=O)
    K["ssd_region_own_planes"] = {k: rs[k] for k in ("distinct_face_planes_of_D", "poles_inside", "VERDICT_Vacuus_Polaris_possible")}
    need("CONTROL reading: the surface-planes reading rejects the SSD region too (12 planes, nothing inside), as it rejects the GSD region (B8)",
         rs["distinct_face_planes_of_D"] == 12 and not rs["VERDICT_Vacuus_Polaris_possible"]
         and RES["B"]["GSD_region_own_planes_polaris"]["distinct_face_planes_of_D"] == 12
         and not RES["B"]["GSD_region_own_planes_polaris"]["VERDICT_Vacuus_Polaris_possible"])
    # - perturbed GSD: all tips 10 % further out, or one tip moved; not the twin of any Vacuus-Solid of the dodecahedron:
    #   a twin corner is the pole of a wall plane, which contains an edge of D, so it lies on the polar line of that edge = an I edge line
    def on_I_edge_lines(P):
        n = 0
        for p in P:
            if any(vzero(cross(sub(I[y], I[x]), sub(p, I[x]))) for x, y in Iedges):
                n += 1
        return n
    pert_all = [scal(Q5(Fr(11, 10)), p) for p in D]
    pert_one = [list(p) for p in D]
    pert_one[0] = add(pert_one[0], [Q5(Fr(1, 20)), ZERO, ZERO])
    K["perturbed_all_tips_on_I_edge_lines"] = on_I_edge_lines(pert_all)
    K["perturbed_one_tip_on_I_edge_lines"] = on_I_edge_lines(pert_one)
    K["true_tips_on_I_edge_lines"] = on_I_edge_lines(D)
    need("CONTROL- GSD with all tips 10% out: no tip on an icosahedron edge line (fails)", K["perturbed_all_tips_on_I_edge_lines"] == 0)
    need("CONTROL- GSD with one tip moved: that tip off every edge line (fails; 19 of 20 stay)", K["perturbed_one_tip_on_I_edge_lines"] == 19
         and K["true_tips_on_I_edge_lines"] == 20)
    # - the excavated EKP dodecahedron with one pit 10 % deeper fails the Vacuus-Solid test
    Vn = [list(p) for p in V1]
    Vn[20] = scal(Q5(Fr(9, 10)), Vn[20])
    need("CONTROL- one EKP pit 10% deeper: not a Vacuus-Solid", not vs_test("CONTROL- deeper pit", Vn, F1, verbose=False)[0]["VERDICT_Vacuus_Solid"])
    # ordinary member: Vacuus-Solid (EKP dodecahedron, 1/2): 60 wall planes, 60 twin corners, each on one I edge line outside the edge
    Vh, Fh = pitted(D, Dh["faces"], set(range(12)), lambda i, f: (Q5(Fr(1, 2)), centroid([D[v] for v in f["poly"]])), -1)
    rh = vs_test("CONTROL t=1/2", Vh, Fh, verbose=False)[0]
    wh = distinct_planes(Vh, Fh)
    ph = []
    for f in wh:
        a, b, c = [Vh[v] for v in f]
        N = cross(sub(b, a), sub(c, a))
        ph.append(pole(N, dot(N, a)))
    nl = []
    for p in ph:
        n = 0
        for x, y in Iedges:
            u = sub(I[y], I[x])
            if vzero(cross(u, sub(p, I[x]))):
                s = dot(sub(p, I[x]), u) / dot(u, u)
                if s.sign() < 0 or (s - 1).sign() > 0:
                    n += 1
        nl.append(n)
    K["t_half_wall_planes"] = len(wh)
    K["t_half_twin_corners_lines"] = sorted(set(nl))
    need("CONTROL ordinary member t = 1/2: 60 wall planes, 60 twin corners, each on exactly one extended I edge (no spikes)",
         rh["VERDICT_Vacuus_Solid"] and len(wh) == 60 and set(nl) == {1})
    RES["controls"] = K
    print("PROGRESS 0.95 controls done", flush=True)

    RES["checks"] = [[n, ok] for n, ok in ALL]
    json.dump(RES, open(os.path.join(STUDY, "data", "results.json"), "w"), indent=1, default=str)
    # exact geometry for the render
    geo = {"D": [fl(p) for p in D], "I": [fl(p) for p in I], "cube": [fl(p) for p in CUBE],
           "D_faces": [f["poly"] for f in Dh["faces"]], "I_faces": [f["poly"] for f in Ih["faces"]],
           "excavated_walls": [list(f) for f in F1], "gsd_triangles": [list(f) for f in FG],
           "tip_of_D_face": [[j for j in range(12) if a_face[j][0] == k][0] for k in range(12)],
           "spike_of_I_face": [[k for k in range(20) if u_face[k][0] == gi][0] for gi in range(20)]}
    json.dump(geo, open(os.path.join(STUDY, "data", "geometry.json"), "w"))
    n_ok = sum(ok for _, ok in ALL)
    print(f"checks {n_ok} of {len(ALL)} hold", flush=True)
    print("FINAL ok" if n_ok == len(ALL) else "FINAL FAIL", flush=True)


if __name__ == "__main__":
    main()
