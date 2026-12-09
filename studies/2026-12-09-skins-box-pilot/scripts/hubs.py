# DICTO · dictospheres.com — do the bottle ends fit at every node kind? (DICTO 9 Dec 2026: double-ended bottle unit 26 cm; node centre
# to node centre 31 cm, so each hub reaches 2.5 cm from the node centre along each strut; caps "about 2cm plus": 22 mm and 25 mm
# checked, 30 mm and the 65 mm body as references.) Exact geometry (sympy). With Claude (Anthropic).
#
# Model: each strut end is a solid round cylinder of diameter D on the strut axis, starting at distance d from the node centre and
# running outward. LEMMA (by hand, checked below): two such cylinders on axes at angle theta (0 < theta < 180 deg) have disjoint
# interiors iff d >= (D/2) cot(theta/2), i.e. D <= 2 d tan(theta/2).
#  If: for a point x = s u1 + w (s >= d, w perpendicular to u1, |w| <= D/2), x.(u1 - u2) = s(1 - cos theta) - w.u2 >= d(1 - cos theta)
#      - (D/2) sin theta >= 0, so cylinder 1 lies on its own side of the bisector plane, and cylinder 2 by symmetry on the other.
#  Only if: if d < (D/2) cot(theta/2), the point x0 = d u1 + (D/2) e (e the unit vector in the plane of the axes, perpendicular to u1,
#      towards u2) is a boundary point of cylinder 1 strictly on the far side of the bisector; cylinder 1 is connected and also has
#      points on its own side, so it meets the bisector plane in an interior point y; the reflection in the bisector fixes y and swaps
#      the cylinders, so y is interior to both.
# The vertex stars (strut directions at each node kind of every vessel) come from logs/vessels.json (vessels.py, FINAL ok).
import json, os
import sympy as sp
HERE = os.path.dirname(os.path.abspath(__file__)); LOG = os.path.join(HERE, '..', 'logs')
V = json.load(open(os.path.join(LOG, 'vessels.json')))
th = sp.symbols('theta')
need_D = lambda d, theta: 2 * d * sp.tan(theta / 2)               # largest end diameter that clears at hub reach d
need_d = lambda D, theta: D / 2 / sp.tan(theta / 2)                 # least hub reach for end diameter D
ANG = {sp.Rational(1, 2): sp.pi / 3, sp.Integer(0): sp.pi / 2, sp.Rational(-1, 2): 2 * sp.pi / 3, sp.Integer(-1): sp.pi}
d = sp.Rational(25)                                                  # mm, hub reach along each strut (DICTO's numbers)
rows = {}
for cos, a in ANG.items():
    rows[str(sp.deg(a))] = {'max end diameter at d = 25 mm (mm)': str(sp.nsimplify(need_D(d, a))) if a != sp.pi else 'any',
                            'approx': float(need_D(d, a)) if a != sp.pi else None,
                            'least reach for D = 65 mm body (mm)': str(sp.simplify(need_d(65, a))), 'approx65': float(need_d(65, a)),
                            'least reach for D = 30 mm cap (mm)': str(sp.simplify(need_d(30, a))), 'approx30': float(need_d(30, a))}
# minimum clearing angle for the 65 mm body at d = 25 mm and for a 30 mm cap at d = 25 mm: theta = 2 atan(D / 2d)
tmin65 = 2 * sp.atan(sp.Rational(65, 50)); tmin30 = 2 * sp.atan(sp.Rational(30, 50))
print('angle table (exact):'); [print(' ', k, v) for k, v in rows.items()]
print('least clearing angle, 65 mm at 25 mm: 2 atan(13/10) =', float(sp.deg(tmin65)), 'deg; 30 mm cap at 25 mm: 2 atan(3/5) =', float(sp.deg(tmin30)), 'deg')
# every node kind: least angle between its struts (exact cos from the star) and whether it clears
stars = {}
for name, r in V['results'].items():
    if name.startswith('NEG') or 'star_info' not in r: continue
    for kid, inf in r['star_info'].items():
        stars.setdefault(int(kid), inf)
kinds = []
for kid, inf in sorted(stars.items()):
    c = sp.Rational(inf['max_cos']) if inf['max_cos'] else None
    a = ANG[c] if c is not None else None
    kinds.append({'star_kind': kid, 'valence': inf['valence'], 'least_angle_deg': (int(sp.deg(a)) if a is not None else None),
                  'axis_separation_at_25mm (2 d sin(theta/2), mm)': (str(sp.nsimplify(2 * d * sp.sin(a / 2))) if a is not None else None),
                  **{f'end{D}_at_25mm_clears': (bool(sp.simplify(need_D(d, a) - D) >= 0) if a is not None else True) for D in (22, 25, 30, 65)},
                  **{f'end{D}_least_reach_mm': (str(sp.nsimplify(need_d(sp.Integer(D), a))) if a is not None else '0') for D in (22, 25, 30)}})
for k in kinds: print(k)
# controls: positive — 180 deg (opposite struts) clears any diameter; 120 deg clears 65 mm at 25 mm (86.6 >= 65)
# negative — 60 deg with 65 mm at 25 mm must clash: exhibit an exact common interior point (the lemma's construction, checked directly)
u1 = sp.Matrix([1, 0, 0]); u2 = sp.Matrix([sp.Rational(1, 2), sp.sqrt(3) / 2, 0]); e = sp.Matrix([0, 1, 0]); R = sp.Rational(65, 2)
def inside(x, u, s0=25, r=R):
    s = (x.T * u)[0]; w = x - s * u; return s > s0 and (w.T * w)[0] < r ** 2
y = (u1 + u2) / 2; y = y / sp.sqrt((y.T * y)[0]) * 30                # on the bisector, 30 mm out
neg = inside(y, u1) and inside(y, u2)
pos = (need_D(d, sp.pi * sp.Rational(2, 3)) - 65) > 0 and all(r['end65_at_25mm_clears'] is False and r['end22_at_25mm_clears'] and r['end25_at_25mm_clears'] and not r['end30_at_25mm_clears'] for r in kinds if r['least_angle_deg'] == 60)
json.dump({'angles': rows, 'least_angle_65_deg': float(sp.deg(tmin65)), 'least_angle_30_deg': float(sp.deg(tmin30)), 'kinds': kinds},
          open(os.path.join(LOG, 'hubs.json'), 'w'), indent=1)
print('negative control (60 deg, 65 mm at 25 mm share an interior point):', neg)
print('FINAL ok' if pos and neg else 'FINAL FAIL')

# ---- the node as a rhombic dodecahedron (DICTO 9 Dec 2026: "the nodes are RDs, bottles connect at faces"; RD = the Voronoi cell of
# the fcc lattice, Kepler 1611). RD with inradius r (centre to face): rhomb diagonals 2 sqrt2 r / sqrt... computed from the standard RD
# with vertices (+-1,+-1,+-1), (+-2,0,0) and permutations, whose faces lie on x + y = 2 etc. (inradius sqrt2).
r = sp.symbols('r', positive=True)
std_in = sp.sqrt(2); k = r / std_in                                   # scale factor
v4, v3 = 2 * k, sp.sqrt(3) * k                                        # centre to 4-fold and 3-fold vertices
edge = sp.sqrt(3) * k
p_long, q_short = 2 * sp.sqrt(2) * k, 2 * k                           # rhomb diagonals (between 4-fold, between 3-fold vertices)
inc = sp.simplify(p_long * q_short / (2 * sp.sqrt(p_long ** 2 + q_short ** 2)))   # inscribed circle radius of the rhomb
# DICTO's measurements: hub 8-9 cm across; built (111) course 0.33 m = a sqrt(2/3) + 2 h with h = 4 cm beyond the node centres. Along a
# (111) direction the RD reaches its 3-fold vertex, so h = v3 gives the inradius:
r_h = sp.solve(sp.Eq(v3, 4), r)[0]                                    # cm
RD = {'inradius r from h = 4 cm (cm)': str(sp.nsimplify(r_h)), 'r approx': float(r_h),
      'across faces 2r (cm)': float(2 * r_h), 'across 3-fold vertices (cm)': float(2 * v3.subs(r, r_h)),
      'across 4-fold vertices (cm)': float(2 * v4.subs(r, r_h)), 'edge (cm)': float(edge.subs(r, r_h)),
      'rhomb incircle diameter (cm), exact': str(sp.nsimplify(2 * inc.subs(r, r_h))), 'incircle diameter approx': float(2 * inc.subs(r, r_h)),
      'cap 22 mm fits on a face': bool(2 * inc.subs(r, r_h) >= sp.Rational(22, 10)), 'cap 25 mm fits': bool(2 * inc.subs(r, r_h) >= sp.Rational(25, 10)),
      'incircle diameter = 60 deg clearance limit 2 r tan 30 (identity)': bool(sp.simplify(2 * inc - 2 * r * sp.tan(sp.pi / 6)) == 0)}
# the other readings of "8-9 cm across": between faces, or between 4-fold vertices
for lab, eq in (('faces 8 cm', sp.Eq(2 * r, 8)), ('faces 9 cm', sp.Eq(2 * r, 9)), ('4-fold vertices 8 cm', sp.Eq(2 * v4, 8)), ('4-fold vertices 9 cm', sp.Eq(2 * v4, 9))):
    rr = sp.solve(eq, r)[0]; RD[f'reading {lab}: r, h(111), incircle diameter (cm)'] = [float(rr), float(v3.subs(r, rr)), float(2 * inc.subs(r, rr))]
# 65 mm bodies at 60 deg from one node: disjoint exactly when both bodies start at least 32.5 cot 30 = 32.5 sqrt3 mm from the centre
body = {'least body start from node centre (mm), exact': str(sp.nsimplify(need_d(sp.Rational(65), sp.pi / 3))), 'approx': float(need_d(65, sp.pi / 3)),
        'from the unit end (unit ends 25 mm from the centre) (mm)': float(need_d(65, sp.pi / 3) - 25)}
print('RD node:', RD); print('65 mm bodies at 60 deg:', body)
J = json.load(open(os.path.join(LOG, 'hubs.json'))); J['RD node'] = RD; J['bodies'] = body
json.dump(J, open(os.path.join(LOG, 'hubs.json'), 'w'), indent=1, default=str)
print('FINAL ok (RD)' if RD['cap 22 mm fits on a face'] and RD['incircle diameter = 60 deg clearance limit 2 r tan 30 (identity)'] and not (2 * inc.subs(r, 1) >= 22 / 10) else 'FINAL FAIL (RD)')
