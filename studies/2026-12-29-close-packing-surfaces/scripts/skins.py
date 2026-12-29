"""Close packing of equal spheres on the surfaces of polyhedra: the skins of the heptahedra builds (29 Dec 2026).
DICTO's loose ends (9 Nov 2026: 'close packing on the surfaces of polyhedra, any shape or shapes: corners decide') tied with the
crystal-parallels finding of 29 Dec (skin n of the icosahedron build stands on Mackay shell n + 1).  With Claude (Anthropic).
PURPOSE: decide exactly, for the five Platonic builds of #126 and the eight convex deltahedra, whether the cut corners of skin n
(n = k - 1) are the centres of a close packing of equal spheres on that skin; count them; test the corner rule; controls.
Exact arithmetic: every solid in its own number field (field.py, solids.py of studies/2026-12-29-deltahedra-heptahedra).
Floats are used only (a) to sort pairs of points before the exact test: a pair is tested exactly when its float squared distance
is below 1.2 d^2, the rest are further than d by a margin of 20 per cent against a rounding error below 1e-9; (b) for the
distance between disjoint faces, which only decides up to which k the direct test is needed (margin stated in the log).
Scale: the points of 'frequency k' are a A + b B + c C (a + b + c = k) over the cone faces (A, B, C); skin n = k - 1 of the build
is this set times 2/3 (about the centre), so all statements carry over with the spacing 2/3 of the one printed.
Run on the compute host:  python3 skins.py   (single core, about a minute; writes ../results/skins.json)."""
import itertools, json, math, os, sys, time
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-29-deltahedra-heptahedra', 'scripts'))
import numpy as np
import mpmath as mp
from field import sub, add, dot, cross, smul
import solids as S
from geometry import hull

T0 = time.time()
RES = []
OUT = {}
def check(name, cond, info=''):
    RES.append(bool(cond))
    print(('ok    ' if cond else 'FAIL  ') + name + ((' : ' + str(info)) if info != '' else ''), flush=True)
def head(t): print('\n=== ' + t + ' ===', flush=True)
def n2(v): return dot(v, v)
def fl(P): return [float(x.num()) for x in P]

# ------------------------------------------------------------------ solids
def dodecahedron():
    F = S.F_5(); c = F.const
    ph = (F.gen(0) + 1) * Fr(1, 2); ip = ph - 1; z = c(0)
    V = [(c(x), c(y), c(zz)) for x in (1, -1) for y in (1, -1) for zz in (1, -1)]
    for s1 in (1, -1):
        for s2 in (1, -1):
            V += [(z, ip * s1, ph * s2), (ip * s1, ph * s2, z), (ph * s2, z, ip * s1)]
    return dict(name='dodecahedron', F=F, V=V, elen=ip * 2)
def cube():
    d = S.cube(); d['name'] = 'cube'; return d
def tname(d, nm): d['name'] = nm; return d

def cones_of(sol, H):
    """Cone faces of the build of #126: the face itself if it is a triangle; else (face centre, two ends of an edge)."""
    V = sol['V']; F = sol['F']; e2 = sol['elen'] * sol['elen']
    out = []
    for f in H['faces']:
        f = sorted(f)
        if len(f) == 3:
            out.append(tuple(V[i] for i in f))
        else:
            C = tuple(sum((V[i][a] for i in f), F.const(0)) / len(f) for a in range(3))
            for i, j in itertools.combinations(f, 2):
                if n2(sub(V[i], V[j])) == e2:
                    out.append((C, V[i], V[j]))
    return out

def comps(k): return [(a, b, k - a - b) for a in range(k + 1) for b in range(k + 1 - a)]
def lin(cone, s): return tuple(cone[0][a] * s[0] + cone[1][a] * s[1] + cone[2][a] * s[2] for a in range(3))

def skin_from_pieces(cones, k):
    """Cut corners of skin n = k - 1 from the pieces themselves (#126 Theorem 7): moved pieces at cells n1 + n2 + n3 = n (cut
    corners cell + e_i), turned window pieces at m1 + m2 + m3 = n - 1 (cut corners m + (1,1,1) - e_i).  Returned at scale 3/2."""
    n = k - 1; pts = set(); npieces = 0
    E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
    for cone in cones:
        for cell in comps(n):
            npieces += 1
            for e in E3: pts.add(lin(cone, tuple(cell[i] + e[i] for i in range(3))))
        if n >= 1:
            for m in comps(n - 1):
                npieces += 1
                for e in E3: pts.add(lin(cone, tuple(m[i] + 1 - e[i] for i in range(3))))
    return pts, npieces

def lattice_pts(cones, k):
    return {lin(cone, s) for cone in cones for s in comps(k)}

def contacts(pts, d2, F):
    """Exact: (smallest squared distance, list of touching pairs at squared distance d2, number of pairs closer than d2)."""
    P = list(pts); X = np.array([fl(p) for p in P]); d2f = float(d2.num())
    G = X @ X.T; q = np.diag(G); D = q[:, None] + q[None, :] - 2 * G
    iu = np.triu_indices(len(P), 1); dd = D[iu]
    cand = np.nonzero(dd < 1.2 * d2f)[0]
    touch = []; closer = 0; mn = None
    for c in cand:
        i, j = int(iu[0][c]), int(iu[1][c])
        e = n2(sub(P[i], P[j]))
        if e == d2: touch.append((i, j))
        elif (e - d2).sign() < 0: closer += 1
        if mn is None or (e - mn).sign() < 0: mn = e
    return P, mn, touch, closer

def degree_hist(P, touch):
    deg = [0] * len(P)
    for i, j in touch: deg[i] += 1; deg[j] += 1
    h = {}
    for x in deg: h[x] = h.get(x, 0) + 1
    return dict(sorted(h.items())), deg

# float distance between two triangles (only to bound the direct test, see the header)
def seg_seg(p1, q1, p2, q2):
    d1, d2, r = q1 - p1, q2 - p2, p1 - p2
    a, e, f = d1 @ d1, d2 @ d2, d2 @ r
    c = d1 @ r; b = d1 @ d2; den = a * e - b * b
    s = min(max((b * f - c * e) / den, 0), 1) if den > 1e-14 else 0.0
    t = (b * s + f) / e
    if t < 0: t = 0; s = min(max(-c / a, 0), 1)
    elif t > 1: t = 1; s = min(max((b - c) / a, 0), 1)
    return float(np.linalg.norm(p1 + s * d1 - p2 - t * d2))
def pt_tri(p, T):
    a, b, c = T; nrm = np.cross(b - a, c - a); nrm = nrm / np.linalg.norm(nrm)
    h = (p - a) @ nrm; q = p - h * nrm
    inside = all(np.cross(T[(i + 1) % 3] - T[i], q - T[i]) @ nrm >= 0 for i in range(3))
    return abs(h) if inside else float('inf')
def tri_tri(T1, T2):
    m = min(seg_seg(T1[i], T1[(i + 1) % 3], T2[j], T2[(j + 1) % 3]) for i in range(3) for j in range(3))
    return min([m] + [pt_tri(p, T2) for p in T1] + [pt_tri(p, T1) for p in T2])

# ------------------------------------------------------------------ angle sums at the corners (question 3)
def face_angles(sol, H):
    """For every vertex the list of its face angles in degrees (exact: recognised by their cosines 1/2, 0, -1/2, (1 - r5)/4)."""
    V = sol['V']; F = sol['F']; e2 = sol['elen'] * sol['elen']
    known = {60: F.const(Fr(1, 2)), 90: F.const(0), 120: F.const(Fr(-1, 2))}
    if F.names == ['r5']: known[108] = (F.const(1) - F.gen(0)) * Fr(1, 4)
    out = {}
    for v in range(len(V)):
        angs = []
        for f in H['faces']:
            if v not in f: continue
            nb = [u for u in f if u != v and n2(sub(V[u], V[v])) == e2]
            assert len(nb) == 2
            cs = dot(sub(V[nb[0]], V[v]), sub(V[nb[1]], V[v])) / e2
            a = [deg for deg, cv in known.items() if cs == cv]
            assert len(a) == 1, 'unrecognised face angle'
            angs.append(a[0])
        out[v] = sorted(angs)
    return out

# ------------------------------------------------------------------ one solid
def analyse(sol, K, delta=True):
    name = sol['name']; F = sol['F']; V = sol['V']; e2 = sol['elen'] * sol['elen']
    head(name)
    H = hull(F, V)
    cones = cones_of(sol, H); nc = len(cones)
    nV, nE, nF = len(V), len(H['edges']), len(H['faces'])
    check(f'{name}: convex, V - E + F = {nV} - {nE} + {nF} = 2; {nc} cones', H['on_hull'] and nV - nE + nF == 2)
    R = dict(V=nV, E=nE, F=nF, cones=nc)
    # shape of the cone face = the lattice cell of the skin
    side2 = [[n2(sub(c[i], c[j])) for i, j in ((0, 1), (1, 2), (0, 2))] for c in cones]
    equilateral = all(s[0] == s[1] == s[2] for s in side2)
    right_iso = all(s[0] == s[2] and dot(sub(c[1], c[0]), sub(c[2], c[0])).is_zero() for s, c in zip(side2, cones))
    lat = 'triangular (cone faces equilateral)' if equilateral else ('square (cone faces right-angled, two equal sides)' if right_iso else 'neither triangular nor square')
    if not equilateral and not right_iso:
        c = cones[0]; cs = dot(sub(c[1], c[0]), sub(c[2], c[0]))
        rr = n2(sub(c[1], c[0]))
        lat += f': cone face with sides^2 {float(side2[0][0].num()):.6f}, {float(side2[0][1].num()):.6f}, {float(side2[0][2].num()):.6f}, apex angle {math.degrees(math.acos(float((cs / rr).num()))):.4f} deg'
    print('      lattice on each cone face: ' + lat)
    R['lattice'] = lat
    d2 = min((s for ss in side2 for s in ss), key=lambda x: x.num())          # the shortest lattice step
    # corners: angle sums
    FA = face_angles(sol, H)
    types = {}
    for v, a in FA.items(): types[tuple(a)] = types.get(tuple(a), 0) + 1
    R['corner_types'] = []
    for a, cnt in sorted(types.items()):
        dfc = 360 - sum(a)
        R['corner_types'].append(dict(angles=list(a), count=cnt, defect=dfc, tri=dfc % 60 == 0, sq=dfc % 90 == 0))
        print(f'      corners: {cnt} with face angles {a}, sum {sum(a)}, defect {dfc} deg: '
              + ('a multiple of 60' if dfc % 60 == 0 else 'NOT a multiple of 60') + ('; a multiple of 90' if dfc % 90 == 0 else ''))
    check(f'{name}: the defects add to 720 deg (Descartes)', sum(360 - sum(a) for a in FA.values()) == 720)
    all60 = all(x in (60, 120) for a in FA.values() for x in a)
    R['all_face_angles_60_120'] = all60
    # the skins
    R['skins'] = []
    for k in range(1, K + 1):
        pts, npieces = skin_from_pieces(cones, k)
        latp = lattice_pts(cones, k)
        P, mn, touch, closer = contacts(pts, d2, F)
        hist, deg = degree_hist(P, touch)
        vset = {tuple(x * k for x in v) for v in V}
        dv = sorted({deg[i] for i, p in enumerate(P) if p in vset})
        dmin_other = min((deg[i] for i, p in enumerate(P) if p not in vset), default=None)
        ok_count = len(pts) == nc * k * k // 2 + 2
        row = dict(k=k, n=k - 1, pieces=npieces, spheres=len(pts), touching_pairs=len(touch), contact_histogram=hist,
                   contacts_at_corners=dv, least_contacts_elsewhere=dmin_other, overlaps=closer)
        R['skins'].append(row)
        check(f'{name} skin n={k - 1}: {npieces} pieces; cut corners = the lattice points of frequency {k}: {len(pts)} = {nc}*{k}^2/2 + 2; '
              f'smallest distance = the lattice step, no pair closer; touching pairs {len(touch)}; contacts {hist}',
              pts == latp and ok_count and npieces == nc * k * k and mn == d2 and closer == 0)
    R['spheres'] = [r['spheres'] for r in R['skins']]
    R['touching_pairs'] = [r['touching_pairs'] for r in R['skins']]
    close = equilateral and all(r['overlaps'] == 0 and (r['least_contacts_elsewhere'] is None or r['least_contacts_elsewhere'] >= 6) for r in R['skins'])
    R['close_packing_on_every_skin_tested'] = close
    print(f'      VERDICT {name}: ' + ('CLOSE PACKING on every skin tested (triangular lattice on each face, spheres of diameter one lattice step, '
          'none overlapping, every sphere away from the corners touches at least 6)' if close else 'NOT a close packing: ' + lat))
    if delta and equilateral:
        # ingredients of the proof for every k (README, Theorem 2)
        worst = None; eqd = 0
        for (i, j), a, b in H['edges']:
            p = [x for x in H['faces'][a] if x not in (i, j)][0]; q = [x for x in H['faces'][b] if x not in (i, j)][0]
            m = tuple((V[i][t] + V[j][t]) / 2 for t in range(3))
            cs = dot(sub(V[p], m), sub(V[q], m)) / (e2 * Fr(3, 4))
            sg = (cs - Fr(1, 3)).sign()
            if sg == 0: eqd += 1
            if worst is None or (cs - worst).sign() > 0: worst = cs
        check(f'{name}: every dihedral angle has cosine <= 1/3 (angle >= arccos(1/3) = 70.53 deg); equal to 1/3 on {eqd} of {nE} edges; smallest angle {math.degrees(math.acos(float(worst.num()))):.3f} deg',
              (worst - Fr(1, 3)).sign() <= 0)
        R['edges_with_dihedral_arccos_1_3'] = eqd
        okv = True; eqv = 0
        fs = [set(f) for f in H['faces']]
        nbr = {v: set() for v in range(nV)}
        for (i, j), a, b in H['edges']: nbr[i].add(j); nbr[j].add(i)
        for v in range(nV):
            for u, w in itertools.combinations(sorted(nbr[v]), 2):
                cs = dot(sub(V[u], V[v]), sub(V[w], V[v])) / e2
                sg = (cs - Fr(1, 2)).sign()
                if sg > 0: okv = False
                if sg == 0 and {v, u, w} not in fs: eqv += 1
        check(f'{name}: at every corner any two edges make an angle >= 60 deg (cosine <= 1/2); exactly 60 deg for two sides of one face and in {eqv} other cases', okv)
        R['edge_pairs_at_60_not_in_a_face'] = eqv
        VF = np.array([fl(v) for v in V]); ef = math.sqrt(float(e2.num()))
        dj = [tri_tri([VF[i] for i in sorted(fa)], [VF[i] for i in sorted(fb)]) / ef for fa, fb in itertools.combinations(H['faces'], 2) if not (fa & fb)]
        if dj:
            k0 = math.ceil(1 / (min(dj) - 1e-9))
            check(f'{name}: disjoint faces are at least {min(dj):.6f} edges apart, so their points are further than one step for k >= {k0}; the direct test above covers k <= {K}', k0 <= K + 1)
            R['disjoint_face_distance'] = min(dj)
        else:
            check(f'{name}: no two faces are disjoint', True)
    OUT[name] = R
    return R, H, cones

# ================================================================== run
DELTA = [(S.tetrahedron, 8), (S.triangular_bipyramid, 8), (S.octahedron, 8), (S.pentagonal_bipyramid, 8), (S.snub_disphenoid, 8),
         (S.triaugmented_triangular_prism, 8), (S.gyroelongated_square_bipyramid, 8), (S.icosahedron, 8)]
KEEP = {}
for mk, K in DELTA:
    sol = mk(); KEEP[sol['name']] = (sol,) + analyse(sol, K)
solC = cube(); KEEP['cube'] = (solC,) + analyse(solC, 8, delta=False)
solD = dodecahedron(); KEEP['dodecahedron'] = (solD,) + analyse(solD, 6, delta=False)

head('verdicts and controls')
for nm in ['tetrahedron', 'triangular bipyramid (J12)', 'octahedron', 'pentagonal bipyramid (J13)', 'snub disphenoid (J84)',
           'triaugmented triangular prism (J51)', 'gyroelongated square bipyramid (J17)', 'icosahedron']:
    check(f'{nm}: close packing on every skin tested', OUT[nm]['close_packing_on_every_skin_tested'])
check('control (must fail, fails): cube skin is not a close packing (square lattice; every sphere away from the corners and face centres touches 4)',
      not OUT['cube']['close_packing_on_every_skin_tested'] and OUT['cube']['lattice'].startswith('square'))
check('control (must fail, fails): dodecahedron skin is not a close packing (cone faces 72-54-54)',
      not OUT['dodecahedron']['close_packing_on_every_skin_tested'] and OUT['dodecahedron']['lattice'].startswith('neither'))
# control: spheres 1 per cent too large on the tetrahedron are caught as overlapping
solT, RT, HT, conesT = KEEP['tetrahedron']
e2T = solT['elen'] * solT['elen']
P, mn, touch, closer = contacts(lattice_pts(conesT, 4), e2T * Fr(10201, 10000), solT['F'])
check('control (must fail, fails): tetrahedron, frequency 4, spheres 1 per cent larger than the step: overlaps are found', closer > 0, f'{closer} overlapping pairs')
# control: a count formula with one corner more is rejected
check('control (must fail, fails): the count F k^2/2 + 3 is rejected', all(r['spheres'] != OUT['icosahedron']['cones'] * r['k'] ** 2 // 2 + 3 for r in OUT['icosahedron']['skins']))

# ------------------------------------------------------------------ known clusters, as point sets
head('the skins as surfaces of known sphere clusters (point sets, exact)')
# octahedron: vertices (+-1, 0, 0): skin k = the whole-number points with |x| + |y| + |z| = k
solO, RO, HO, conesO = KEEP['octahedron']
for k in (1, 2, 3, 4, 5):
    A = {tuple(int(x.rational()) for x in p) for p in lattice_pts(conesO, k)}
    B = {(x, y, z) for x in range(-k, k + 1) for y in range(-k, k + 1) for z in range(-k, k + 1) if abs(x) + abs(y) + abs(z) == k}
    inner = sum(1 for x in range(-k, k + 1) for y in range(-k, k + 1) for z in range(-k, k + 1) if abs(x) + abs(y) + abs(z) < k and (x + y + z - k) % 2 == 0)
    octn = lambda m: m * (2 * m * m + 1) // 3
    check(f'octahedron skin k={k}: the whole-number points with |x|+|y|+|z| = {k} ({len(B)}), all of one parity class: the surface of the face-centred cubic octahedron of {k + 1} spheres per edge '
          f'({octn(k + 1)} spheres = skin + {inner} inside = the octahedron of {max(k - 1, 0)} per edge)', A == B and len(B) + inner == octn(k + 1) and inner == octn(k - 1))
# cube: vertices (+-1, +-1, +-1): skin k = the points of the surface of [-k, k]^3 with x + y + z = k (mod 2)
for k in (1, 2, 3, 4, 5):
    A = {tuple(int(x.rational()) for x in p) for p in lattice_pts(KEEP['cube'][3], k)}
    B = {(x, y, z) for x in range(-k, k + 1) for y in range(-k, k + 1) for z in range(-k, k + 1) if max(abs(x), abs(y), abs(z)) == k and (x + y + z - k) % 2 == 0}
    whole = sum(1 for x in range(-k, k + 1) for y in range(-k, k + 1) for z in range(-k, k + 1) if (x + y + z - k) % 2 == 0)
    check(f'cube skin k={k}: the face-centred cubic points on the surface of the cube of {k} cells per edge ({len(B)} = 12*{k}^2 + 2; the whole cube cluster has {whole} = 4k^3 + 6k^2 + 3k + 1)',
          A == B and len(B) == 12 * k * k + 2 and whole == 4 * k ** 3 + 6 * k * k + 3 * k + 1)
# tetrahedron: the cluster a V1 + b V2 + c V3 + d V4, a + b + c + d = k (face-centred cubic tetrahedron); its surface is the skin
def simplex_pts(Vs, k, pred=lambda s: True):
    out = set()
    for a in range(k + 1):
        for b in range(k + 1 - a):
            for c in range(k + 1 - a - b):
                s = (a, b, c, k - a - b - c)
                if pred(s): out.add(tuple(sum((Vs[i][t] * s[i] for i in range(4)), Vs[0][0] * 0) for t in range(3)))
    return out
tet = lambda m: m * (m + 1) * (m + 2) // 6
for k in (1, 2, 3, 4, 5, 6):
    VT = solT['V']
    whole = simplex_pts(VT, k); surf = simplex_pts(VT, k, lambda s: min(s) == 0)
    check(f'tetrahedron skin k={k}: the surface of the face-centred cubic tetrahedron of {k + 1} spheres per edge ({tet(k + 1)} spheres = skin {len(surf)} + {len(whole) - len(surf)} inside = the tetrahedron of {max(k - 3, 0)} per edge)',
          surf == lattice_pts(conesT, k) and len(whole) == tet(k + 1) and len(whole) - len(surf) == tet(max(k - 3, 0)))
# triangular bipyramid: two such tetrahedra on a common face
solB, RB, HB, conesB = KEEP['triangular bipyramid (J12)']
VB = solB['V']
for k in (1, 2, 3, 4, 5, 6):
    whole = simplex_pts(VB[:4], k) | simplex_pts([VB[1], VB[2], VB[3], VB[4]], k)
    skin = lattice_pts(conesB, k)
    sqp = lambda m: m * (m + 1) * (2 * m + 1) // 6
    check(f'triangular bipyramid skin k={k}: the surface of two face-centred cubic tetrahedra on a common face (a twin): {len(whole)} spheres = P({k + 1}) (square pyramidal number) = skin {len(skin)} + {len(whole) - len(skin)} inside = P({max(k - 2, 0)})',
          skin <= whole and len(whole) == sqp(k + 1) and len(whole) - len(skin) == sqp(max(k - 2, 0)))
# pentagonal bipyramid: five tetrahedra round the axis (the decahedron); they are not regular
solP, RP, HP, conesP = KEEP['pentagonal bipyramid (J13)']
VP = solP['V']; G = VP[:5]; top, bot = VP[5], VP[6]
dec = lambda m: m * (5 * m * m + 1) // 6
ax2 = n2(sub(top, bot)); e2P = solP['elen'] * solP['elen']
print(f'      pentagonal bipyramid: axis / edge = {math.sqrt(float((ax2 / e2P).num())):.6f} (the five tetrahedra round the axis are not regular)')
for k in (1, 2, 3, 4, 5, 6):
    whole = set()
    for i in range(5): whole |= simplex_pts([top, bot, G[i], G[(i + 1) % 5]], k)
    skin = lattice_pts(conesP, k)
    check(f'pentagonal bipyramid skin k={k}: the surface of the decahedron of five tetrahedra round the axis: {len(whole)} = m(5m^2+1)/6 at m = {k + 1}; skin {len(skin)}; inside {len(whole) - len(skin)} = the decahedron of m = {max(k - 1, 0)}',
          skin <= whole and len(whole) == dec(k + 1) and len(whole) - len(skin) == dec(max(k - 1, 0)))
# icosahedron: Mackay icosahedron = centre + shells 1..k (20 tetrahedra centre + face)
solI, RI, HI, conesI = KEEP['icosahedron']
mack = lambda i: (10 * i ** 3 - 15 * i ** 2 + 11 * i - 3) // 3
tot = 1
for k in (1, 2, 3, 4, 5, 6):
    tot += OUT['icosahedron']['spheres'][k - 1]
    check(f'icosahedron skin k={k}: Mackay shell {k}, {OUT["icosahedron"]["spheres"][k - 1]} = 10*{k}^2 + 2; centre + shells 1..{k} = {tot} (Mackay total)', tot == mack(k + 1))
OI = solI['V']; R2 = n2(OI[0]); e2I = solI['elen'] * solI['elen']
check('icosahedron: edge^2 / (centre to corner)^2 = (10 - 2 r5)/5 > 1, so the step along a skin is longer than the step from skin to skin (ratio 1.0515): spheres touching in a skin would overlap the next skin at the corners',
      (e2I / R2) == (solI['F'].const(10) - solI['F'].gen(0) * 2) * Fr(1, 5) and (e2I - R2).sign() > 0, f'{math.sqrt(float((e2I / R2).num())):.6f}')
for nm in ['tetrahedron', 'triangular bipyramid (J12)', 'octahedron', 'pentagonal bipyramid (J13)', 'snub disphenoid (J84)',
           'triaugmented triangular prism (J51)', 'gyroelongated square bipyramid (J17)', 'icosahedron']:
    sol = KEEP[nm][0]; V = sol['V']; F = sol['F']
    O = tuple(sum((v[t] for v in V), F.const(0)) / len(V) for t in range(3))
    e2 = sol['elen'] * sol['elen']
    rmin = min((n2(sub(v, O)) for v in V), key=lambda x: x.num())
    OUT[nm]['edge_over_least_centre_to_corner'] = math.sqrt(float((e2 / rmin).num()))
    check(f'{nm}: edge > least centre-to-corner distance (ratio {OUT[nm]["edge_over_least_centre_to_corner"]:.4f}): consecutive skins, as hard spheres of one size, overlap along that corner ray; each skin is a packing by itself',
          (e2 - rmin).sign() > 0)

# ------------------------------------------------------------------ control for the corner rule: truncated tetrahedron
head('corner rule, control that passes: truncated tetrahedron (faces with angles 60 and 120 only)')
VT = solT['V']; FT = solT['F']
tt_vertices = [tuple(VT[i][t] * 2 + VT[j][t] for t in range(3)) for i in range(4) for j in range(4) if i != j]      # edge 1 step at k = 1
solTT = dict(name='truncated tetrahedron (control)', F=FT, V=tt_vertices, elen=solT['elen'])
HTT = hull(FT, tt_vertices)
FA = face_angles(solTT, HTT)
check('truncated tetrahedron: 12 corners, each with face angles (60, 120, 120): sum 300, defect 60', len(FA) == 12 and all(a == [60, 120, 120] for a in FA.values()))
OUT['truncated tetrahedron (control)'] = dict(spheres=[], touching_pairs=[], skins=[])
for k in (1, 2, 3, 4, 5):
    pts = simplex_pts(VT, 3 * k, lambda s: max(s) <= 2 * k and (min(s) == 0 or max(s) == 2 * k))
    P, mn, touch, closer = contacts(pts, e2T, FT)
    hist, deg = degree_hist(P, touch)
    OUT['truncated tetrahedron (control)']['spheres'].append(len(pts)); OUT['truncated tetrahedron (control)']['touching_pairs'].append(len(touch))
    OUT['truncated tetrahedron (control)']['skins'].append(dict(k=k, spheres=len(pts), contact_histogram=hist))
    check(f'truncated tetrahedron, edge {k} steps: {len(pts)} = 14*{k}^2 + 2 spheres on its surface, triangular lattice on hexagons and triangles, no overlap, least contacts {min(deg)} (the 12 corners: 5), contacts {hist}',
          len(pts) == 14 * k * k + 2 and mn == e2T and closer == 0 and min(deg) == 5 and hist.get(5, 0) == 12)

# ------------------------------------------------------------------ magic numbers
head('counts against the magic numbers of sphere clusters')
def marks(m, n, p):
    """Atoms of the Marks decahedron (m, n, p); p = 1 gives Ino's decahedron, n = p = 1 the pentagonal bipyramid.  Formula recalled
    (it is the one used in the cluster literature, e.g. Cleveland and Landman 1991); NOT re-read here; tested below on known numbers."""
    return (30 * p ** 3 - 135 * p ** 2 + 207 * p - 102) // 6 + (5 * m ** 3 + (30 * p - 45) * m ** 2 + (60 * (p * p - 3 * p) + 136) * m) // 6 \
        + n * (15 * m * m + (60 * p - 75) * m + 3 * (10 * p * p - 30 * p) + 66) // 6 - 1
check('recalled Marks formula reproduces 1, 7, 23, 54 (pentagonal bipyramid), 13, 55, 147 (Ino, m = n) and 75 (Marks (2,2,2))',
      [marks(m, 1, 1) for m in (1, 2, 3, 4)] == [1, 7, 23, 54] and [marks(m, m, 1) for m in (2, 3, 4)] == [13, 55, 147] and marks(2, 2, 2) == 75)
FAM = {
    'Mackay icosahedron / cuboctahedron / Ino decahedron with m = n (1, 13, 55, 147, ...)': [mack(i) for i in range(1, 40)],
    'face-centred cubic octahedron (1, 6, 19, 44, ...)': [m * (2 * m * m + 1) // 3 for m in range(1, 60)],
    'face-centred cubic tetrahedron (1, 4, 10, 20, ...)': [tet(m) for m in range(1, 90)],
    'pentagonal-bipyramid decahedron (1, 7, 23, 54, ...)': [dec(m) for m in range(1, 60)],
    'truncated octahedron clusters (38, 201, 586, ...)': [16 * m ** 3 + 15 * m * m + 6 * m + 1 for m in range(1, 30)],
    'Marks decahedra with p >= 2 (75, 101, 146, 192, ...)': sorted({marks(m, n, p) for m in range(1, 12) for n in range(1, 12) for p in range(2, 7)}),
    'Ino decahedra with n != m, p = 1': sorted({marks(m, n, 1) for m in range(1, 14) for n in range(2, 14) if n != m}),
}
check('truncated octahedron formula reproduces 38, 201, 586 (recalled, the regular truncated octahedron of the face-centred cubic packing; not re-read)',
      FAM['truncated octahedron clusters (38, 201, 586, ...)'][:3] == [38, 201, 586])
MAG = {}
for nm, R in OUT.items():
    if 'cones' not in R: continue
    Fc = R['cones']; shells = [Fc * k * k // 2 + 2 for k in range(1, 41)]
    cum1 = [1 + sum(shells[:j]) for j in range(1, 41)]
    assert shells[:len(R['spheres'])] == R['spheres']
    R['spheres_formula'] = f'{Fc // 2} k^2 + 2'
    R['spheres_40'] = shells; R['centre_plus_skins_1_to_k'] = cum1
    hits = {}
    for fam, vals in FAM.items():
        vs = set(vals)
        hs = [x for x in shells[:30] if x in vs and x > 14]; hc = [x for x in cum1[:30] if x in vs and x > 15]
        if hs or hc: hits[fam] = dict(skin_counts=hs, running_totals=hc)
    MAG[nm] = hits
    print(f'      {nm}: skins {shells[:8]} ({Fc // 2} k^2 + 2); centre + skins {cum1[:8]}')
    for fam, h in hits.items(): print(f'          equal numbers in {fam}: skin counts {h["skin_counts"][:8]}, running totals {h["running_totals"][:8]}')
OUT['_magic'] = MAG
check('icosahedron: centre + skins = the Mackay totals at every k <= 30 (and no other solid of the ten has that)',
      MAG['icosahedron']['Mackay icosahedron / cuboctahedron / Ino decahedron with m = n (1, 13, 55, 147, ...)']['running_totals'] == [mack(i) for i in range(3, 32)]
      and all('Mackay' not in ''.join(k for k, h in MAG[nm].items() if len(h['running_totals']) > 3) for nm in MAG if nm != 'icosahedron'))
check('cube: centre + skins 1..k = (k+1)^4 - k^4 (1, 15, 65, 175: the same numbers as the rhombic dodecahedral numbers)',
      all(OUT['cube']['centre_plus_skins_1_to_k'][k - 1] == (k + 1) ** 4 - k ** 4 for k in range(1, 41)))
check('dodecahedron: centre + skins 1..k = (2k+1)(5k^2+5k+1) (1, 33, 155, 427)', all(OUT['dodecahedron']['centre_plus_skins_1_to_k'][k - 1] == (2 * k + 1) * (5 * k * k + 5 * k + 1) for k in range(1, 41)))

json.dump(OUT, open(os.path.join(HERE, '..', 'results', 'skins.json'), 'w'), indent=1, default=str)
print(f'\n{"FINAL ok" if all(RES) else "FINAL FAIL"} ({sum(RES)} of {len(RES)} checks, {time.time() - T0:.0f} s)')
