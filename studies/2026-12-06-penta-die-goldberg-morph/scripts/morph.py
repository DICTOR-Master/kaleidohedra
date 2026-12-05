#!/usr/bin/env python3
"""The morph GP(1,2) <- Penta-die -> GP(2,1) (6 Dec 2026). With Claude (Anthropic).

Method (support numbers, planar faces by construction). Every polyhedron of the path is the intersection of 72 half-spaces
n.x <= h: the 12 pentagon normals (five-fold axes) at depth h5 and the I-orbit of u(theta, eps) (common.py) at depth h6.
The Penta-die is (theta_die, 0, 1, 1.001814023056679); at eps = 0 the 60 normals lie on mirrors and the solid has Ih.
Moving the normal off its mirror (eps != 0) keeps I and opens each degree-4 corner along one diagonal or the other.
End point t = 1: the canonical GP(2,1) (all 210 edges tangent to the unit sphere; by symmetry the tangency points have
centroid 0), solved for its four parameters (theta, eps, h5, h6) from the four I-orbits of edges, refined with mpmath to
40 digits. Path: the four parameters linear in t from the die (t = 0) to the canonical GP(2,1) (t = 1); for t < 0 the
mirror image: (theta, -eps, h5, h6)(|t|), which is exactly the reflection in the mirror of the arc D-I of the solid at |t|.
Checks at t = k/200, k = -200..200 (double precision): every one of the 140 corners (three planes) clears every other plane
by a positive margin, and the corners close up into the GP(2,1) (t > 0) or GP(1,2) (t < 0) map of combinatorics.json; at
t = 0 the Penta-die. The polyhedra are convex with planar faces by construction (intersections of half-spaces).
Outputs: data/canonical_gp21.json, data/morph_samples.json (21 samples t = -1, -0.9, ..., 1 and the parameter formulas,
for an app slider), data/morph_check.json (margins and new-edge length along the path).
"""
import sys, json, numpy as np, mpmath as mp
from scipy.optimize import fsolve
sys.path.insert(0, 'scripts')
from common import *

ok = True
def check(cond, msg):
    global ok
    ok &= bool(cond); print(('  ok   ' if cond else '  FAIL ') + msg)

# ---- the die and its two splits, rebuilt as in combinatorics.py (face triples per corner)
def corners_at(theta, eps, h5, h6, tol=1e-9):
    from scipy.spatial import HalfspaceIntersection
    N = normals(theta, eps); H = np.r_[h5 * np.ones(12), h6 * np.ones(60)]
    hs = HalfspaceIntersection(np.hstack([N, -H[:, None]]), np.zeros(3)); V = []
    for p in hs.intersections:
        if not any(np.linalg.norm(p - q) < 1e-9 for q in V): V.append(p)
    V = np.array(V); gap = H[None, :] - V @ N.T
    return V, [frozenset(np.where(np.abs(g) < tol)[0].tolist()) for g in gap]
Vd, Td = corners_at(THETA_DIE, 0, 1, DEP)
assert len(Vd) == 110 and sum(len(t) == 4 for t in Td) == 30
def gp_triples(sign):
    """the corner triples of the solid with eps = sign * 0.004 (die depths): which diagonal opens"""
    V, T = corners_at(THETA_DIE, sign * 0.004, 1, DEP)
    assert len(V) == 140 and all(len(t) == 3 for t in T)
    return sorted(map(tuple, map(sorted, T)))
comb = json.load(open('data/combinatorics.json'))
def triples_of_split(sp):
    out = [tuple(sorted(t)) for t in Td if len(t) == 3]
    for t in Td:
        if len(t) == 4:
            v = [k for k, s in enumerate(Td) if s == t][0]; gain = frozenset(sp['gaining_pair'][str(v)])
            for o in t - gain: out.append(tuple(sorted(gain | {o})))
    return sorted(out)
# corner ids in combinatorics.json follow the same HalfspaceIntersection order; check by the degree-4 corners' faces
for c in comb['degree4_corners']:
    assert sorted(Td[c['corner']]) == c['faces']
TRIP = {sp['hand']: triples_of_split(sp) for sp in comb['splits']}
plus, minus = gp_triples(+1), gp_triples(-1)
SIGN21 = +1 if plus == TRIP['GP(2,1)'] else -1
check({tuple(plus), tuple(minus)} == {tuple(TRIP['GP(2,1)']), tuple(TRIP['GP(1,2)'])},
      f'moving the 60 normals off their mirrors opens the corners into GP(2,1) for eps of sign {SIGN21:+d} and GP(1,2) for the other sign')
T21 = TRIP['GP(2,1)']; T12 = TRIP['GP(1,2)']

def faces_from_triples(trip, N):
    """oriented face lists (counter-clockwise from outside) from corner triples; corners indexed as in trip"""
    F = []
    for i in range(72):
        on = [k for k, t in enumerate(trip) if i in t]; F.append(on)
    return F
def order_faces(F, V, N):
    out = []
    for i, on in enumerate(F):
        c = V[on].mean(0); e1 = un(V[on[0]] - c); e2 = np.cross(N[i], e1)
        out.append([on[j] for j in np.argsort([np.arctan2((V[v] - c) @ e2, (V[v] - c) @ e1) for v in on])])
    return out

def solid(theta, eps, h5, h6, trip):
    N = normals(theta, eps); H = np.r_[h5 * np.ones(12), h6 * np.ones(60)]
    V = np.array([vertex(N, H, t) for t in trip])
    gap = H[None, :] - V @ N.T
    for k, t in enumerate(trip): gap[k, list(t)] = np.inf
    return N, H, V, gap.min()

# ---- canonical GP(2,1): the four I-orbits of edges (edges = pairs of adjacent faces)
Ftr = faces_from_triples(T21, None)
edges = sorted({tuple(sorted(set(T21[a]) & set(T21[b]))) for a in range(140) for b in range(a + 1, 140) if len(set(T21[a]) & set(T21[b])) == 2})
check(len(edges) == 210, '210 edges (pairs of faces sharing two corners)')
N0 = normals(THETA_DIE, 0)
def perm_of(g, NN):
    return [int(np.where(np.abs(NN - g @ n).max(1) < 1e-9)[0][0]) for n in NN]
NP = normals(THETA_DIE, SIGN21 * 0.1)                     # a generic I-orbit, to get the rotation action on face labels
PIr = [perm_of(g, NP) for g in ROT]
orbits = []; seen = set()
for e in edges:
    if e in seen: continue
    orb = {tuple(sorted((p[e[0]], p[e[1]]))) for p in PIr}; seen |= orb; orbits.append(sorted(orb))
print('  edge orbits under I:', [len(o) for o in orbits])
check(sorted(len(o) for o in orbits) == [30, 60, 60, 60], 'four I-orbits of edges: 60 + 60 + 60 + 30')
reps = [o[0] for o in orbits]
def edge_dist(N, H, i, j):
    A = np.array([[N[i] @ N[i], N[i] @ N[j]], [N[i] @ N[j], N[j] @ N[j]]]); ab = np.linalg.solve(A, [H[i], H[j]])
    return np.linalg.norm(ab[0] * N[i] + ab[1] * N[j])
def resid(p):
    th, ep, h5, h6 = p; N = normals(th, ep); H = np.r_[h5 * np.ones(12), h6 * np.ones(60)]
    return [edge_dist(N, H, i, j) - 1 for i, j in reps]
_, _, Vd0, _ = solid(THETA_DIE, 0, 1, DEP, T21)
sc = np.mean([edge_dist(N0, np.r_[np.ones(12), DEP * np.ones(60)], i, j) for i, j in reps])
best = None
for ep0 in (0.02, 0.05, 0.1, 0.15, 0.2):
    for th0 in (THETA_DIE - 0.05, THETA_DIE, THETA_DIE + 0.05):
        p, info, ier, msg = fsolve(resid, [th0, SIGN21 * ep0, 1 / sc, DEP / sc], full_output=True)
        if ier == 1 and np.abs(resid(p)).max() < 1e-12:
            try:
                _, _, V, mg = solid(*p, T21)
            except np.linalg.LinAlgError: continue
            if mg > 1e-6 and (best is None or abs(p[1]) < abs(best[1]) - 1e-9 or abs(p[0] - THETA_DIE) < abs(best[0] - THETA_DIE) - 1e-9):
                if best is None or np.abs(np.array(p) - best).max() > 1e-8: print('  canonical candidate', p, 'margin', mg)
                best = np.array(p)
check(best is not None, 'canonical GP(2,1) found with GP(2,1) corners (all 140 corners clear every other plane)')
# mpmath refinement
mp.mp.dps = 40
PHm = (1 + mp.sqrt(5)) / 2
snapvals = [mp.mpf(0), mp.mpf(1), mp.mpf(1) / 2, PHm / 2, (PHm - 1) / 2]
def snap(x):
    for s in snapvals:
        for sg in (1, -1):
            if abs(float(sg * s) - x) < 1e-12: return sg * s
    raise ValueError(x)
ROTm = [mp.matrix([[snap(g[r, c]) for c in range(3)] for r in range(3)]) for g in ROT]
Dm = mp.matrix([0, PHm, 1]) / mp.sqrt(PHm ** 2 + 1); Im = mp.matrix([1, PHm ** 2, 0]); Im = Im / mp.norm(Im)
Dpm = Im - (Im.T * Dm)[0] * Dm; Dpm = Dpm / mp.norm(Dpm)
cr = lambda a, b: mp.matrix([a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]])
MIRm = cr(Dm, Im); MIRm = MIRm / mp.norm(MIRm)
assert max(abs(float(MIRm[k]) - MIR[k]) for k in range(3)) < 1e-14
PENTm = []
for g in ROTm:
    w = g * Dm
    if not any(max(abs(float(w[k] - x[k])) for k in range(3)) < 1e-9 for x in PENTm): PENTm.append(w)
assert len(PENTm) == 12 and all(max(abs(float(PENTm[a][k]) - PENT[a][k]) for k in range(3)) < 1e-14 for a in range(12))
def normal_m(i, th, ep):
    if i < 12: return PENTm[i]
    u = mp.cos(ep) * (mp.cos(th) * Dm + mp.sin(th) * Dpm) + mp.sin(ep) * MIRm
    return ROTm[i - 12] * u
def resid_m(th, ep, h5, h6):
    out = []
    for i, j in reps:
        a, b = normal_m(i, th, ep), normal_m(j, th, ep); hi = h5 if i < 12 else h6; hj = h5 if j < 12 else h6
        aa, bb, ab = (a.T * a)[0], (b.T * b)[0], (a.T * b)[0]
        det = aa * bb - ab ** 2; x = (hi * bb - hj * ab) / det; y = (hj * aa - hi * ab) / det
        out.append(mp.norm(x * a + y * b) - 1)
    return out
sol = mp.findroot(resid_m, [mp.mpf(float(x)) for x in best])
res_m = max(abs(r) for r in resid_m(*sol))
check(res_m < mp.mpf(10) ** -35, f'mpmath (40 digits): residual of the four tangency equations {mp.nstr(res_m, 3)}')
CAN = [float(x) for x in sol]
print('  canonical GP(2,1): theta =', mp.nstr(sol[0], 30), ' eps =', mp.nstr(sol[1], 30), ' h5 =', mp.nstr(sol[2], 30), ' h6 =', mp.nstr(sol[3], 30))
N1, H1, V1, mg1 = solid(*CAN, T21)
F21 = order_faces(faces_from_triples(T21, None), V1, N1)
# tangency points inside their edges; centroid
tp = []; inside = True
for (i, j) in edges:
    A = np.array([[N1[i] @ N1[i], N1[i] @ N1[j]], [N1[i] @ N1[j], N1[j] @ N1[j]]]); ab = np.linalg.solve(A, [H1[i], H1[j]]); x = ab[0] * N1[i] + ab[1] * N1[j]
    ends = [k for k, t in enumerate(T21) if i in t and j in t]; a, b = V1[ends[0]], V1[ends[1]]
    lam = (x - a) @ (b - a) / ((b - a) @ (b - a)); inside &= 1e-6 < lam < 1 - 1e-6 and np.linalg.norm(a + lam * (b - a) - x) < 1e-12
    tp.append(x)
tp = np.array(tp)
check(inside and np.abs(np.linalg.norm(tp, axis=1) - 1).max() < 1e-12 and np.linalg.norm(tp.mean(0)) < 1e-12,
      'canonical: all 210 edges touch the unit sphere at an interior point; tangency points have centroid 0')
hexes = [np.linalg.norm(V1[F21[i][k]] - V1[F21[i][(k + 1) % len(F21[i])]]) for i in range(12, 72) for k in range(6)]
pents = [np.linalg.norm(V1[F21[i][k]] - V1[F21[i][(k + 1) % 5]]) for i in range(12) for k in range(5)]
print(f'  canonical GP(2,1): pentagon edge {pents[0]:.10f}; hexagon edges {min(hexes):.10f} .. {max(hexes):.10f}; corner margin {mg1:.3e}')

# ---- the path
P0 = np.array([THETA_DIE, 0.0, 1.0, DEP]); P1 = np.array(CAN)
def params(t):
    p = P0 + abs(t) * (P1 - P0)
    if t < 0: p[1] = -p[1]
    return p
def new_edges(V, trip):
    """lengths of the 30 new edges: corners that share three faces' worth of the same degree-4 corner"""
    L = []
    for t in Td:
        if len(t) == 4:
            ks = [k for k, s in enumerate(trip) if set(s) <= t]; assert len(ks) == 2; L.append(np.linalg.norm(V[ks[0]] - V[ks[1]]))
    return L
rows = []; F12 = None
for k in range(-200, 201):
    t = k / 200; p = params(t)
    if k == 0:
        N, H, V, mg = solid(*p, [tuple(sorted(s)) for s in Td if len(s) == 3] + [tuple(sorted(s))[:3] for s in Td if len(s) == 4])
        rows.append(dict(t=0.0, margin=None, new_edge_min=0.0, new_edge_max=0.0)); continue
    trip = T21 if t > 0 else T12
    N, H, V, mg = solid(*p, trip)
    L = new_edges(V, trip)
    # cross-check with an independent half-space intersection
    Vh, Th = corners_at(*p)
    same = len(Vh) == 140 and sorted(map(tuple, map(sorted, Th))) == sorted(map(tuple, trip))
    rows.append(dict(t=t, margin=float(mg), new_edge_min=float(min(L)), new_edge_max=float(max(L)), hull_agrees=bool(same)))
mgs = [r['margin'] for r in rows if r['margin'] is not None]
check(min(mgs) > 0 and all(r.get('hull_agrees', True) for r in rows),
      f'all 400 nonzero t: every corner clears every other plane (least margin {min(mgs):.3e}, at |t| = {abs(rows[int(np.argmin([r["margin"] if r["margin"] is not None else 9 for r in rows]))]["t"]):.3f}); '
      'an independent half-space intersection finds the same 140 corners')
ne = [(r['t'], r['new_edge_min']) for r in rows if r['t'] != 0]
check(all(r['new_edge_min'] > 0 and abs(r['new_edge_max'] - r['new_edge_min']) < 1e-12 for r in rows if r['t'] != 0),
      'the 30 new edges are equal (one I-orbit) and positive for every t != 0')
print('  new edge length at t = 0.005, 0.25, 0.5, 1:', [round(r['new_edge_min'], 6) for r in rows if r['t'] in (0.005, 0.25, 0.5, 1.0)])
# mirror: P(-t) = sigma P(t)
sym = True
for t in (0.3, 0.7, 1.0):
    _, _, Vp, _ = solid(*params(t), T21); _, _, Vm, _ = solid(*params(-t), T12)
    sym &= all(np.min(np.linalg.norm(Vm - SIGMA @ v, axis=1)) < 1e-12 for v in Vp)
check(sym, 'P(-t) is the mirror image of P(t) (reflection in the plane of the arc D-I), checked at t = 0.3, 0.7, 1')

# ---- outputs
can_out = dict(note='canonical GP(2,1) (midsphere radius 1) in the dice frame; I-orbit of u(theta, eps) at depth h6, five-fold normals at h5; '
                    'u = cos(eps) (cos(theta) D + sin(theta) Dperp) + sin(eps) m, D = (0, phi, 1)/|.|, Dperp toward (1, phi^2, 0), m = unit normal of the mirror D-I (D x I direction)',
               theta=mp.nstr(sol[0], 35), eps=mp.nstr(sol[1], 35), h5=mp.nstr(sol[2], 35), h6=mp.nstr(sol[3], 35),
               vertices=V1.tolist(), faces=F21, corner_triples=[list(t) for t in T21])
json.dump(can_out, open('data/canonical_gp21.json', 'w'), indent=1)
samples = []
Fd = None
for k in range(-10, 11):
    t = k / 10; p = params(t)
    if k == 0:
        trip = T21; N, H, V, _ = solid(*p, trip)               # GP(2,1) labels; at t = 0 the paired corners coincide (die)
    else:
        trip = T21 if t > 0 else T12; N, H, V, _ = solid(*p, trip)
    F = order_faces(faces_from_triples(trip, None), V, N) if k != 0 else None
    samples.append(dict(t=t, theta=float(p[0]), eps=float(p[1]), h5=float(p[2]), h6=float(p[3]), vertices=np.round(V, 12).tolist(),
                        faces=F, corner_triples=[list(x) for x in trip]))
# t = 0: give the die faces (pentagons) on 110 corners, and the GP(2,1)-labelled 140 corners with zero-length new edges
Vz, Tz = corners_at(THETA_DIE, 0, 1, DEP); Nz = normals(THETA_DIE, 0)
Fz = order_faces([[k for k, s in enumerate(Tz) if i in s] for i in range(72)], Vz, Nz)
samples[10]['faces'] = None
samples[10]['die'] = dict(vertices=np.round(Vz, 12).tolist(), faces=Fz)
# faces with fixed labels for each branch (corner index = position in corner_triples), valid for all t of that branch
F21c = order_faces(faces_from_triples(T21, None), V1, N1)
_, _, Vm1, _ = solid(*params(-1), T12); F12c = order_faces(faces_from_triples(T12, None), Vm1, normals(*params(-1)[:2]))
out = dict(note='Morph GP(1,2) <- Penta-die -> GP(2,1). Polyhedron at t = intersection of n.x <= h over the 12 five-fold normals (depth h5) and '
                'the I-orbit of u(theta, eps) (depth h6); parameters linear in |t| from the Penta-die (t = 0) to the canonical GP(2,1) (t = 1); eps changes '
                'sign for t < 0 (mirror image). For t > 0 use faces_plus with corner_triples_plus, for t < 0 faces_minus with corner_triples_minus; '
                'corner k = the point on the three planes listed in corner_triples[k]. At t = 0 both labellings give the Penta-die '
                '(each new edge has length 0). Vertices rounded to 1e-12. Face 0-11: the twelve pentagons (regular faces of the die); 12-71: the sixty '
                'faces that are irregular pentagons on the die and hexagons for t != 0.',
           params_at=dict(t0=P0.tolist(), t1=P1.tolist(), formula='p(t) = p0 + |t| (p1 - p0), eps sign flipped for t < 0'),
           frame=dict(D=Dax.tolist(), Dperp=Dperp.tolist(), m=MIR.tolist(), pentagon_normals=PENT.tolist(), rotations=[g.tolist() for g in ROT]),
           faces_plus=F21c, corner_triples_plus=[list(x) for x in T21], faces_minus=F12c, corner_triples_minus=[list(x) for x in T12],
           samples=samples)
json.dump(out, open('data/morph_samples.json', 'w'))
json.dump(dict(sign_eps_for_GP21=SIGN21, rows=rows), open('data/morph_check.json', 'w'), indent=0)
print('FINAL ok' if ok else 'FINAL FAIL')
