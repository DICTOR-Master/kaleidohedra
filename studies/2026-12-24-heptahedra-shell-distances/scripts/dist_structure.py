# Heptahedra whole shells: structure of the distance counts (24 Dec 2026; avenue 2; DICTO proposed exploring every avenue of the
# infinite growth of his heptahedra, #126; with Claude (Anthropic)).
# PURPOSE: check, term by term against ../results/counts.json, the identities proved in results/distances.md:
#  (1) I and T: dist_I(n) = N(n) for every n, and dist_T(n) = N(n) for every EVEN n, where N(n) = number of distinct pairs
#      (p1^2 + p2^2 + p3^2, p1 + p2 + p3) over the corners p (3x lattice coordinates) of whole shell n in ONE cone;
#      for odd n, dist_T(n) < N(n) (collisions between the levels 2n and 2n+4, and 2n+1 and 2n+3, exist only for odd n);
#  (2) C: dist_C(n) = number of distinct s^2 + 2 (p2^2 + p3^2) (s = p1 + p2 + p3, p1 the face-centre coordinate);
#  (3) O: dist_O(n) = number of distinct p1^2 + p2^2 + p3^2;
#  (4) D: dist_D(n) = M(n) - delta(n), M(n) = number of orbits of the cone's corners under the mirror p2 <-> p3 (fixing the
#      face-centre axis), delta(n) = number of extra coincidences; M(n) tested as a quasi-polynomial, delta(n) listed.
# MUST-FAIL control: (1) with the T rule applied to odd n must fail somewhere (it does iff collisions exist).
# Output ../results/dist_structure.json. Exact integers only.
import json, sys
from fractions import Fraction as Fr
sys.argv = ['x']; exec(open('angle_seq_20dec.py').read().split('NMAX = dict(')[0])
R = json.load(open('../results/counts.json')); Sf = solids(); out = {}; ok = True
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def cone_corners(n):
    S = set()
    for a, b, c in comps(n):
        for o in OFFS: S.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
    if n >= 1:
        for a, b, c in comps(n - 1):
            for o in OFFS: S.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
    return S
NMAX = max(len(R[k]['dist']) for k in R)
Ncount, Ccount, Ocount, Morb, cone_pts = [], [], [], [], []
for n in range(NMAX):
    Pc = cone_corners(n); cone_pts.append(len(Pc))
    Ncount.append(len({(x * x + y * y + z * z, x + y + z) for x, y, z in Pc}))
    Ocount.append(len({x * x + y * y + z * z for x, y, z in Pc}))
    Ccount.append(len({(x + y + z) ** 2 + 2 * (y * y + z * z) for x, y, z in Pc}))   # p1 = face-centre coordinate (checked below)
    Morb.append(len({(x, min(y, z), max(y, z)) for x, y, z in Pc}))
    if n % 20 == 0: print('n', n, flush=True)
dI, dC, dT, dO, dD = R['icosahedron']['dist'], R['cube']['dist'], R['tetrahedron']['dist'], R['octahedron']['dist'], R['dodecahedron']['dist']
# face-centre coordinate index: T1 for the cube and the dodecahedron (smallest |T_i|^2), as assumed in Ccount and Morb
fc = {}
for nm in ('cube', 'dodecahedron'):
    body, *_ = exact_body(nm, Sf)
    fc[nm] = all(min(range(3), key=lambda i: qf(vdot(T[i], T[i]))) == 0 for T in body)
r1 = all(dI[n] == Ncount[n] for n in range(len(dI)))
r1T = all(dT[n] == Ncount[n] for n in range(0, len(dT), 2))
ctrl = [n for n in range(1, len(dT), 2) if dT[n] == Ncount[n]]          # must be empty: odd n always has collisions
r2 = fc['cube'] and all(dC[n] == Ccount[n] for n in range(len(dC)))
r3 = all(dO[n] == Ocount[n] for n in range(len(dO)))
delta = [Morb[n] - dD[n] for n in range(len(dD))]
r4 = fc['dodecahedron'] and all(x >= 0 for x in delta)
# M(n) = (9n^2 + 38n + 24 + [n odd]) / 4 and cone corners (9n^2 + 33n + 20) / 2 (proofs in results/distances.md)
r5 = all(4 * Morb[n] == 9 * n * n + 38 * n + 24 + n % 2 for n in range(len(dD))) and all(2 * cone_pts[n] == 9 * n * n + 33 * n + 20 for n in range(NMAX))
r5_ctrl = sum(1 for n in range(len(dD)) if 4 * Morb[n] == 9 * n * n + 38 * n + 24) < len(dD)   # without the odd term: must fail
ok = r1 and r1T and not ctrl and r2 and r3 and r4 and r5 and r5_ctrl
out = dict(N=Ncount[:len(dI)], icosahedron_equals_N_all=r1, tetrahedron_equals_N_even=r1T, tetrahedron_odd_n_equal_to_N=ctrl,
           tetrahedron_deficit_odd=[Ncount[n] - dT[n] for n in range(1, len(dT), 2)][:50],
           cube_identity_all=r2, octahedron_identity_all=r3, face_centre_is_T1=fc,
           dodecahedron_mirror_orbits=Morb[:len(dD)], dodecahedron_delta=delta, dodecahedron_delta_nonneg=r4,
           cone_corners=cone_pts[:len(dD)], mirror_orbit_formula_all=r5, control_no_odd_term_fails=r5_ctrl, ok=ok)
json.dump(out, open('../results/dist_structure.json', 'w'))
print(json.dumps({k: v for k, v in out.items() if not isinstance(v, list) or k in ('dodecahedron_delta', 'tetrahedron_odd_n_equal_to_N')}))
print("FINAL ok" if ok else "FINAL FAIL")
