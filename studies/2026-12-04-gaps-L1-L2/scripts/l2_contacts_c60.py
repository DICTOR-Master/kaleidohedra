# Lead L2 (study 2026-12-04-crosscheck-week): #95 puts the 90 corners of the cut OG at the 90 bond centres (edge midpoints) of the
# regular truncated icosahedron, C60. #126 Theorem 8: the 60 heptahedra of the dodecahedron body (skin 0) meet in 90 whole
# pentagons, one per bond of C60. Do the 90 contact pentagons sit at C60's bond centres, exactly, up to similarity (common centre,
# the icosahedral axes in common)? With Claude (Anthropic).
# Exact in Q(sqrt5). Frame: the standard icosahedron (0, +-1, +-phi) and cyclic; C60 = its regular truncation (corners
# (2u+v)/3), bond centres = midpoints of its 90 edges. The dodecahedron = the 20 face centroids of the same icosahedron (so the
# two share centre and axes, and C60's pentagons sit over the dodecahedron's face centres, as the skin-0 network requires).
# #126's build (Theorem 7): centre O = 0, tetrahedra (O, Fc, Va, Vb) for each face (centre Fc) and edge VaVb; steps a_i = (2/3)X_i;
# the body piece is {sum s_i a_i : 0 <= s_i <= 1, s_1+s_2+s_3 <= 3/2}. Its face on the wall s_k = 0 is the pentagon with
# (s_i, s_j) corners (0,0), (1,0), (1,1/2), (1/2,1), (0,1); the neighbouring cone shares the wall and the two outer corners, so the
# same pentagon (checked exactly below). Contact point = the pentagon's area centroid (computed in (s_i, s_j), where the map is
# affine, so centroids are kept); the corner average is tested too. Both lie on the line s_i = s_j, so their RAY is the ray of
# X_i + X_j whichever centre is taken; the ray test is therefore independent of the choice of centre.
# Controls: positive (i) #95's claim made exact: the cut OG's 90 corners (OG minus its 12 apexes) are exactly C60's 90 bond
# centres up to one scale, in the frame found by a coordinate permutation; (ii) the 30 across-edge contacts lie on the 30
# hexagon-hexagon bond rays (twofold axes). Negative: one cut-OG corner moved by 1/1000 along a coordinate fails the test.
import itertools, json, os
from collections import Counter
from common import HERE, Q5, Fr, PHI, dot, sub, cross, norm2, is_zero, same_ray, og, hull_faces, icosahedron

def say(*a): print(*a, flush=True)
ok = True; out = {'lead': 'L2'}
add = lambda *vs: tuple(sum((v[k] for v in vs), Q5(0)) for k in range(3))
mul = lambda c, v: tuple(c * x for x in v)
R = lambda q: repr(q)

# --- C60 (regular truncated icosahedron) and its bond centres ---
V, E, F = icosahedron()
TI = list({tuple((2 * V[i][k] + V[j][k]) / 3 for k in range(3)) for a, b in E for i, j in ((a, b), (b, a))})
bonds = [(i, j) for i, j in itertools.combinations(range(60), 2) if norm2(sub(TI[i], TI[j])) == Q5(Fr(4, 9))]
assert len(TI) == 60 and len(bonds) == 90
M = [mul(Q5(Fr(1, 2)), add(TI[i], TI[j])) for i, j in bonds]
# bond kind: hexagon-hexagon (both ends' parent vertices differ ... ) = the 30 on twofold axes: midpoint of the corners on edge u-v
cen = set(); Mkind = []
for (i, j), m in zip(bonds, M):
    on_axis = sum(x == Q5(0) for x in m) == 2 or any(same_ray(m, add(V[a], V[b])) for a, b in E)
    Mkind.append('hex-hex' if on_axis else 'pent-hex')
say('C60 bond centres:', len(M), dict(Counter(Mkind)), 'squared radii', sorted({R(norm2(m)) for m in M}))
rM = {R(norm2(m)) for m in M}; ok &= len(rM) == 1 and Counter(Mkind) == Counter({'pent-hex': 60, 'hex-hex': 30})

def match_up_to_scale(P, Q):
    """P, Q exact point sets: is there lambda > 0 with P = lambda Q? (same ray pairing + one common squared ratio)."""
    pairs = []
    for p in P:
        qs = [q for q in Q if same_ray(p, q)]
        if len(qs) != 1: return False, None
        pairs.append((p, qs[0]))
    ratios = {R(norm2(p) / norm2(q)) for p, q in pairs}
    return (len({tuple(map(R, q)) for _, q in pairs}) == len(Q) and len(ratios) == 1), (ratios.pop() if len(ratios) == 1 else sorted(ratios))

# --- positive control (i): #95, exact ---
ID, X, apex = og(); cutOG = ID + X
Fc = hull_faces(cutOG)
say('cut OG (OG minus its 12 apexes): corners', len(cutOG), 'faces', len(Fc), dict(Counter(len(f) for f in Fc)),
    'squared radii', sorted({R(norm2(p)) for p in cutOG}))
best = None
for perm in itertools.permutations(range(3)):
    Q = [tuple(m[perm[k]] for k in range(3)) for m in M]
    good, lam2 = match_up_to_scale(cutOG, Q)
    if good: best = (perm, lam2); break
say('POSITIVE (i) #95 exact: cut-OG corners = lambda x C60 bond centres:', best is not None,
    f'(coordinate permutation {best[0]}, lambda^2 = {best[1]})' if best else '')
ok &= best is not None
out['control_95'] = {'holds': best is not None, 'permutation': list(best[0]) if best else None, 'lambda_squared': best[1] if best else None}

# --- negative control: one corner moved ---
bad = list(cutOG); bad[0] = (bad[0][0] + Q5(Fr(1, 1000)), bad[0][1], bad[0][2])
neg = any(match_up_to_scale(bad, [tuple(m[best[0][k]] for k in range(3)) for m in M])[0] for _ in [0]) if best else True
say('NEGATIVE (must be False) moved corner still matches:', neg); ok &= not neg

# --- #126 dodecahedron body: 60 cones, 90 contact pentagons ---
D = list({mul(Q5(Fr(1, 3)), add(*[V[t] for t in f])) for f in F})           # dodecahedron = icosahedron face centroids
FD = hull_faces(D); assert len(D) == 20 and len(FD) == 12 and all(len(f) == 5 for f in FD)
eD = min((norm2(sub(D[i], D[j])) for i, j in itertools.combinations(range(20), 2)), key=lambda q: q.f())
cones = []
for f in FD:
    fc = mul(Q5(Fr(1, 5)), add(*[D[t] for t in f]))
    for a, b in itertools.combinations(sorted(f), 2):
        if norm2(sub(D[a], D[b])) == eD: cones.append((fc, D[a], D[b]))
assert len(cones) == 60
PENT = [(Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(1), Fr(1, 2)), (Fr(1, 2), Fr(1)), (Fr(0), Fr(1))]
def area_centroid(P):
    A = Fr(0); cx = Fr(0); cy = Fr(0)
    for (x0, y0), (x1, y1) in zip(P, P[1:] + P[:1]):
        c = x0 * y1 - x1 * y0; A += c; cx += (x0 + x1) * c; cy += (y0 + y1) * c
    A /= 2; return (cx / (6 * A), cy / (6 * A)), A
(gx, gy), area = area_centroid(PENT); avg = (sum(p[0] for p in PENT) / 5, sum(p[1] for p in PENT) / 5)
say('pentagon in (s_i, s_j): area', area, 'of the unit square; area centroid', (gx, gy), '; corner average', avg)
contacts = {}
for t, (X1, X2, X3) in enumerate(cones):
    Xs = (X1, X2, X3)
    for k in range(3):
        i, j = [q for q in range(3) if q != k]
        corners = frozenset(tuple(map(R, add(mul(Q5(Fr(2, 3)) * Q5(si), Xs[i]), mul(Q5(Fr(2, 3)) * Q5(sj), Xs[j])))) for si, sj in PENT)
        kind = 'in-face (wall O, Fc, V)' if k != 0 else 'across edge (wall O, Va, Vb)'
        cg = add(mul(Q5(Fr(2, 3)) * Q5(gx), Xs[i]), mul(Q5(Fr(2, 3)) * Q5(gy), Xs[j]))
        ca = add(mul(Q5(Fr(2, 3)) * Q5(avg[0]), Xs[i]), mul(Q5(Fr(2, 3)) * Q5(avg[1]), Xs[j]))
        contacts.setdefault(corners, {'kind': kind, 'cones': [], 'centroid': cg, 'average': ca})['cones'].append(t)
shared = Counter(len(c['cones']) for c in contacts.values())
say('contact pentagons:', len(contacts), 'each shared by', dict(shared), 'cones;', dict(Counter(c['kind'] for c in contacts.values())))
ok &= len(contacts) == 90 and shared == Counter({2: 90})

# --- the comparison ---
res = {}
for kind in ('across edge (wall O, Va, Vb)', 'in-face (wall O, Fc, V)'):
    C = [c for c in contacts.values() if c['kind'] == kind]
    on = sum(any(same_ray(c['centroid'], m) for m in M) for c in C)
    r2 = sorted({R(norm2(c['centroid'])) for c in C}); r2a = sorted({R(norm2(c['average'])) for c in C})
    # nearest bond centre by angle: exact cos^2 of the angle to the closest bond-centre ray
    cos2 = set()
    for c in C:
        p = c['centroid']; best_m = max(M, key=lambda m: (dot(p, m).f() / (norm2(p).f() * norm2(m).f()) ** .5))
        cos2.add(R(dot(p, best_m) * dot(p, best_m) / (norm2(p) * norm2(best_m))))
    res[kind] = {'count': len(C), 'on_a_bond_centre_ray': on, 'centroid_squared_radii': r2, 'average_squared_radii': r2a,
                 'cos2_to_nearest_bond_ray': sorted(cos2)}
    say('RESULT', kind, res[kind])
allc = [c['centroid'] for c in contacts.values()]
sim, lam = match_up_to_scale(allc, M)
sim_a, _ = match_up_to_scale([c['average'] for c in contacts.values()], M)
say('MAIN contact area centroids = lambda x C60 bond centres (same centre and axes):', sim, '; corner averages:', sim_a)
# the same for C60 in the other orientation on the same axes (coordinate swap): rules out the other alignment
sim2 = any(match_up_to_scale(allc, [tuple(m[p[k]] for k in range(3)) for m in M])[0] for p in itertools.permutations(range(3)))
say('… in any coordinate permutation of C60:', sim2)
# positive control (ii): the 30 across-edge contacts on the twofold (hex-hex) bond rays
pos2 = res['across edge (wall O, Va, Vb)']['on_a_bond_centre_ray'] == 30
say('POSITIVE (ii) across-edge contacts on the 30 hex-hex bond rays:', pos2); ok &= pos2
# exact squared radius ratio of the two contact kinds (one sphere would need 1)
r_in = norm2(next(c['centroid'] for c in contacts.values() if c['kind'].startswith('in-face')))
r_ac = norm2(next(c['centroid'] for c in contacts.values() if c['kind'].startswith('across')))
say('squared radius ratio in-face / across-edge contacts:', R(r_in / r_ac), '~', round((r_in / r_ac).f(), 6),
    '; C60 bond centres: 1 (one sphere)')
out.update({'contacts': len(contacts), 'by_kind': res, 'similar_to_bond_centres': sim, 'similar_any_permutation': sim2,
            'corner_average_similar': sim_a, 'radius2_ratio_inface_over_across': R(r_in / r_ac),
            'pentagon_area_fraction': str(area), 'pentagon_centroid_st': [str(gx), str(gy)],
            'dodecahedron_edge2': R(eD), 'C60_bond_centre_radius2': sorted(rM)})
json.dump(out, open(os.path.join(HERE, '..', 'data', 'l2_contacts_c60.json'), 'w'), indent=1)
say('VERDICT L2:', 'contacts ARE the bond centres up to similarity' if sim else
    'contacts are NOT the bond centres up to similarity (only the 30 across-edge ones lie on bond rays)' if pos2 else 'see above')
print('FINAL ok' if ok else 'FINAL FAIL')
