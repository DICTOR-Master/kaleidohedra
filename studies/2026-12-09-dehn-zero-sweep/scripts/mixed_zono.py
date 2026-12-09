# DICTO · dictospheres.com — zonohedra on the five-fold axes of the icosahedron TOGETHER WITH a three-fold or two-fold axis (the open case of
# the paper "Which Golden Zonohedra Fill Space", draft of 9 Dec 2026; DICTO 9 Dec: "zonohedra too short"). With Claude (Anthropic).
# Exact in Q(sqrt5) (q5.py) for every incidence, parallelism, coplanarity and cos^2; angle VALUES as certified balls (python-flint arb,
# 160 bits) only where sums of angles are compared. Runs on the compute host.
#
# The 31 symmetry axes of the icosahedron: 6 five-fold, 10 three-fold, 15 two-fold (built as orbits of (0,1,phi), (1,1,1), (1,0,0)).
# A zonotope Z = sum of segments l_g [-v_g/2, v_g/2] (g in S, any l_g > 0). For each generator g, its belt (zone) projects along g onto the
# zonogon of the other generators; with m_g distinct projected lines, the belt has 2 m_g faces and the dihedral angles at the 2 m_g edges
# parallel to g are 180 - (gap between consecutive projected lines), each gap twice (Lemma 1 of the paper, for any axes).
# Tests, in order, for each member (all independent of the lengths):
#  T  translations: every belt has 4 or 6 faces (m_g <= 3)  <=>  Z tiles by translates (Venkov 1954, McMullen 1980; Shephard 1974);
#  L  local test (Lemma 2; Sommerville 1922, Chentouf-Sun Section 2): for some angle a, 360 - a is no sum of angles of Z and 180s;
#     certified: every candidate sum is an arb ball; a sum is excluded only if its ball misses the target (near-misses are KEPT, so the
#     list of configurations is a SUPERSET of the true one, which only weakens the next test);
#  B  edge balance, certificate form (Lemma 5 of the draft; Chentouf-Sun Lemma 2.12, Corollary 2.13, stated there for tetrahedra): the
#     configurations c (multisets of angles round a generic edge point, the 180s carrying no edge) give count vectors n_c over the angle
#     classes; the zone g of Z gives z_g (number of its edges at each angle). A rational u with u.n_c <= 0 for all c, u.z_g >= 0 for all g
#     and u.z_g > 0 for some g proves: no tiling, for ALL positive lengths (u.t = sum l_g u.z_g > 0 >= u.(any point of the cone)).
#     u found by an LP (scipy), then rationalised and verified in exact integer/rational arithmetic.
# The family closed here (Theorem 3 of the new draft): S = j five-fold axes (j >= 2) plus ONE three-fold or two-fold axis, not flat.
# Also: the census of ALL mixed sets of 5 axes (at least one five-fold, at least one other), with the number left open.
# Dehn invariant: per zone, the belt angles are the angles of a convex 2m-gon, sum (2m - 2) x 180 (checked, arb), so D = 0 for every
# zonotope (classical); angles that are NOT rational multiples of pi are certified exactly (2 cos 2theta in Q(sqrt5) not an algebraic
# integer).
# Controls (must hold): (i) the golden family through the same code: 3 and 4 axes T; 5 axes B (u found), 6 axes L; (ii) cube (3 two-fold),
# RD (4 three-fold), hexagonal prism, Bilinski's dodecahedron, golden rhombohedra, truncated octahedron: T, and when the L and B tests are
# run on them anyway, L passes and B finds NO certificate (negative control: the tests never reject a tiler); (iii) the 60 rotations
# permute the 31 lines; orbit sizes 6, 10, 15.
import itertools, json, os, pickle, sys, time, collections
from fractions import Fraction as Fr
import numpy as np
from scipy.optimize import linprog
from flint import arb, ctx
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI, dot, cross, det3, vsub, vmul, vadd, matmul, matvec, vkey

ctx.prec = 160
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..')
ok = True
def check(c, m):
    global ok
    print(('  ok   ' if c else '  FAIL ') + m, flush=True); ok &= bool(c)

Z0, ONE = Q5(0), Q5(1); h = Fr(1, 2); iphi = PHI - 1
Pm = ((Z0, Z0, ONE), (ONE, Z0, Z0), (Z0, ONE, Z0)); Dm = ((ONE, Z0, Z0), (Z0, -ONE, Z0), (Z0, Z0, -ONE))
Mm = ((Q5(h), -PHI * h, iphi * h), (PHI * h, iphi * h, Q5(-h)), (iphi * h, Q5(h), PHI * h))
I3 = ((ONE, Z0, Z0), (Z0, ONE, Z0), (Z0, Z0, ONE)); QS = ((ONE, Z0, Z0), (Z0, Z0, ONE), (Z0, ONE, Z0)); Mm = matmul(QS, matmul(Mm, QS))
mk = lambda A: tuple(vkey(r) for r in A)
G = {mk(I3): I3}; fr = [I3]
while fr:
    nf = []
    for A in fr:
        for B in (Pm, Dm, Mm):
            C = matmul(A, B)
            if mk(C) not in G: G[mk(C)] = C; nf.append(C)
    fr = nf
G = list(G.values())
def par(u, v): return all(x == Z0 for x in cross(u, v))
LINES, TYPE = [], []
for t, rep in ((5, (Z0, ONE, PHI)), (3, (ONE, ONE, ONE)), (2, (ONE, Z0, Z0))):
    for A in G:
        v = matvec(A, rep)
        if not any(par(v, u) for u in LINES): LINES.append(v); TYPE.append(t)
check(len(G) == 60 and collections.Counter(TYPE) == {5: 6, 3: 10, 2: 15}, f'60 rotations; lines: {dict(collections.Counter(TYPE))} (five-, three-, two-fold)')
check(all(LINES[i] == v for i, v in enumerate([(Z0, ONE, PHI)])), 'line 0 is (0, 1, phi), the first five-fold axis of the paper')
def line_of(v): return next(j for j, u in enumerate(LINES) if par(u, v))
PERMS = [tuple(line_of(matvec(A, v)) for v in LINES) for A in G]
check(len(set(PERMS)) == 60, 'the rotations act faithfully on the 31 lines')

S5 = arb(5).sqrt(); PI = arb.pi()
def A_(x): return arb(x.a.numerator) / x.a.denominator + arb(x.b.numerator) / x.b.denominator * S5

def belts(vs):
    """vs: exact generator vectors. Returns [(m_g, [(angle ball, exact key)] per gap)] or None if flat."""
    if all(det3(a, b, c) == Z0 for a, b, c in itertools.combinations(vs, 3)): return None
    out = []
    for gi, g in enumerate(vs):
        pr = [vsub(u, vmul(dot(u, g) / dot(g, g), g)) for j, u in enumerate(vs) if j != gi]
        reps = []
        for p in pr:
            if not any(par(p, r) for r in reps): reps.append(p)
        gn = [A_(x) for x in g]; ng = sum(x * x for x in gn).sqrt(); e1 = [A_(x) for x in reps[0]]
        e2 = [(gn[1] * e1[2] - gn[2] * e1[1]) / ng, (gn[2] * e1[0] - gn[0] * e1[2]) / ng, (gn[0] * e1[1] - gn[1] * e1[0]) / ng]
        th = []
        for r in reps:
            ra = [A_(x) for x in r]; t = arb.atan2(sum(a * b for a, b in zip(ra, e2)), sum(a * b for a, b in zip(ra, e1)))
            if t < 0: t = t + PI
            if t >= PI: t = t - PI
            th.append((t, r))
        th.sort(key=lambda z: float(z[0].mid()))
        mids = [float(t.mid()) for t, _ in th]; assert all(b - a > 1e-12 for a, b in zip(mids, mids[1:]))
        gaps = []
        for i in range(len(th)):
            gap = th[(i + 1) % len(th)][0] - th[i][0] + (PI if i == len(th) - 1 else 0)
            p1, p2 = th[i][1], th[(i + 1) % len(th)][1]
            c2 = dot(p1, p2) * dot(p1, p2) / (dot(p1, p1) * dot(p2, p2))
            ang = PI - gap; f = float(ang.mid())
            key = (c2.key(), 0 if c2 == Z0 else (1 if f > 1.5708 else -1)); assert c2 == Z0 or abs(f - 1.5707963) > 1e-6
            gaps.append((ang, key))
        out.append((len(reps), gaps))
    return out

def local_test(bz):
    vals = {}
    for m, gaps in bz:
        for a, k in gaps: vals.setdefault(k, a)
    keys = sorted(vals, key=lambda k: float(vals[k].mid())); A = [vals[k] for k in keys] + [PI]
    res = {}
    for k in keys:
        tgt = 2 * PI - vals[k]; sols = []
        def rec(i, s, cnt):
            if i == len(A):
                if (s - tgt).contains(0): sols.append(tuple(cnt))
                return
            n = 0
            while float((s + n * A[i]).mid()) <= float(tgt.mid()) + 1e-6:
                rec(i + 1, s + n * A[i], cnt + [n]); n += 1
        rec(0, arb(0), []); res[k] = sols
    return keys, vals, res

def cone_test(bz, keys, res):
    r = len(keys); C = set()
    for i, kk in enumerate(keys):
        for s in res[kk]:
            n = list(s[:-1]); n[i] += 1; C.add(tuple(n))
    C = sorted(C); Z = []
    for m, gaps in bz:
        z = [0] * r
        for a, k in gaps: z[keys.index(k)] += 2
        Z.append(z)
    A = [list(n) for n in C] + [[-x for x in z] for z in Z]
    rr = linprog([-sum(z[i] for z in Z) for i in range(r)], A_ub=A, b_ub=[0] * len(A), bounds=[(-1, 1)] * r, method='highs')
    if rr.status != 0 or -rr.fun < 1e-9: return None, C, Z
    for den in (1, 2, 3, 4, 5, 6, 8, 10, 12, 20, 30, 60, 100, 1000, 10000):
        u = [Fr(x).limit_denominator(den) for x in rr.x]
        if (all(sum(a * b for a, b in zip(n, u)) <= 0 for n in C) and all(sum(a * b for a, b in zip(z, u)) >= 0 for z in Z)
                and any(sum(a * b for a, b in zip(z, u)) > 0 for z in Z)):
            return u, C, Z
    return 'unverified', C, Z

# Exact form of the angles (referee, draft 5): every dihedral angle met here is p + s*beta, tan beta = 1/phi, s in -2..2, p a multiple of
# 18 or 30 deg; identified EXACTLY by cos^2 in Q(sqrt5) and the half (acute/obtuse) of (0, 180). Then a sum of angles and 180s equals 360
# iff the s-parts cancel and the p-parts match (beta/pi irrational), so every kept configuration can be checked to be an exact identity.
PH = PHI; C2B = PH * PH / (PH + 2); S2B = Q5(1) / (PH + 2); C2B2 = (PH / (PH + 2)) * (PH / (PH + 2)); S2B2 = (2 * PH / (PH + 2)) * (2 * PH / (PH + 2))
BETA = 31.717474411461005   # degrees, atan(1/phi); used only to pick the half
RAT = {0: Q5(1), 18: Q5(Fr(5, 8), Fr(1, 8)), 30: Q5(Fr(3, 4)), 36: Q5(Fr(3, 8), Fr(1, 8)), 45: Q5(Fr(1, 2)), 54: Q5(Fr(5, 8), Fr(-1, 8)),
       60: Q5(Fr(1, 4)), 72: Q5(Fr(3, 8), Fr(-1, 8)), 90: Q5(0)}
CANDS = []
for p0, c in RAT.items():
    for p in {p0, 180 - p0}: CANDS.append((p, 0, c))
for p in (0, 90, 180):
    for sg in (-2, -1, 1, 2):
        cs = {1: C2B, 2: C2B2}[abs(sg)]; sn = {1: S2B, 2: S2B2}[abs(sg)]
        CANDS.append((p, sg, sn if p == 90 else cs))
def decompose(key):
    """(p, s) with angle = p + s*beta exactly, from the exact key (cos^2, half); None if no such form"""
    c2 = Q5(*key[0]); half = key[1]
    hits = []
    for p, sg, c in CANDS:
        v = p + sg * BETA
        if not (0 < v < 180) or c != c2: continue
        h = 0 if abs(v - 90) < 1e-9 else (1 if v > 90 else -1)
        if h == half: hits.append((p, sg))
    hits = sorted(set(hits), key=lambda t: (abs(t[1]), t))
    return hits[0] if hits else None

def deg(a): return round(float(a.mid()) * 180 / float(PI.mid()), 4)

def classify(vs, run_all=False):
    bz = belts(vs)
    if bz is None: return {'status': 'flat'}
    out = {'belts': [2 * m for m, _ in bz]}
    trans = max(m for m, _ in bz) <= 3
    # Dehn: per zone the angles sum to (2m - 2) x 180
    out['zone_sums_ok'] = all((sum((a for a, _ in gaps), arb(0)) - (m - 1) * PI).contains(0) for m, gaps in bz)
    if trans and not run_all: out['status'] = 'T'; return out
    keys, vals, res = local_test(bz)
    out['angles'] = [deg(vals[k]) for k in keys]; out['angle_keys'] = [str(k) for k in keys]
    fails = [k for k in keys if not res[k]]
    out['local_fails_at'] = [deg(vals[k]) for k in fails]
    ps = {k: decompose(k) for k in keys}; out['angle_forms'] = [list(ps[k]) if ps[k] else None for k in keys]
    if all(ps.values()):     # every kept configuration (arb could not separate it from 360) is an exact identity
        out['configs_exact'] = all(ps[k][1] + sum(n * ps[kk][1] for n, kk in zip(sol, keys)) == 0
                                   and ps[k][0] + sum(n * ps[kk][0] for n, kk in zip(sol, keys)) + 180 * sol[-1] == 360
                                   for k in keys for sol in res[k])
    else: out['configs_exact'] = None
    u, C, Z = cone_test(bz, keys, res) if not fails else (None, None, None)
    if C is not None:
        out['configs'] = [list(c) for c in C]; out['zone_vectors'] = Z
        out['config_has_180'] = any(s[-1] > 0 for v in res.values() for s in v)
    out['certificate'] = [str(x) for x in u] if isinstance(u, list) else u
    out['status'] = 'T' if trans else ('L' if fails else ('B' if isinstance(u, list) else ('?' if u is None else 'B-unverified')))
    return out

def vecs(S): return [LINES[i] for i in S]
def canon(S): return min(tuple(sorted(p[i] for i in S)) for p in PERMS)

t0 = time.time()
# ---------- controls
gold = {3: (0, 1, 2), 4: (0, 1, 2, 3), 5: (0, 1, 2, 3, 4), 6: (0, 1, 2, 3, 4, 5)}
check(all(TYPE[i] == 5 for i in range(6)), 'lines 0-5 are the six five-fold axes')
gres = {k: classify(vecs(S)) for k, S in gold.items()}
print('  golden family through this code:', {k: (v['status'], v['belts'][:1], v.get('angles'), v.get('certificate')) for k, v in gres.items()})
check([gres[k]['status'] for k in (3, 4, 5, 6)] == ['T', 'T', 'B', 'L'], 'control: golden 3, 4 axes tile by translations; 5 axes edge balance; 6 axes local test (= Theorem 1)')
check(gres[5]['angles'] == [108.0, 144.0] and gres[6]['local_fails_at'] == [144.0], 'control: golden angles 108/144 and 144')
q = lambda *x: tuple(Q5(Fr(a)) for a in x)
cube = [q(1, 0, 0), q(0, 1, 0), q(0, 0, 1)]
rd = [q(1, 1, 1), q(1, -1, -1), q(-1, 1, -1), q(-1, -1, 1)]
hexprism = [q(1, 0, 0), q(Fr(1, 2), 1, 0), q(Fr(-1, 2), 1, 0), q(0, 0, 1)]     # three directions at 60 deg in a lattice plane (affine image)
to = [q(1, 1, 0), q(1, -1, 0), q(1, 0, 1), q(1, 0, -1), q(0, 1, 1), q(0, 1, -1)]
neg = {'cube': cube, 'rhombic dodecahedron': rd, 'hexagonal prism (affine)': hexprism, 'truncated octahedron': to,
       "Bilinski's dodecahedron": vecs(gold[4]), 'prolate golden rhombohedron': vecs((0, 1, 2)), 'oblate golden rhombohedron': vecs((0, 1, 4))}
for nm, vs in neg.items():
    r = classify(vs, run_all=True)
    check(r['status'] == 'T' and not r['local_fails_at'] and r['certificate'] is None,
          f'negative control {nm}: tiles by translations (belts {sorted(set(r["belts"]))}); local test passes; edge balance finds no certificate')

# ---------- the family: j five-fold axes plus one three-fold or two-fold axis
five = [i for i in range(31) if TYPE[i] == 5]; other = [i for i in range(31) if TYPE[i] != 5]
fam = {}
for j in range(2, 7):
    for F in itertools.combinations(five, j):
        for o in other:
            c = canon(F + (o,))
            if c not in fam: fam[c] = None
fam = sorted(fam, key=lambda c: (sum(TYPE[i] == 5 for i in c), -TYPE[[i for i in c if TYPE[i] != 5][0]], c))
rows = []; geo = []
for c in fam:
    j = sum(TYPE[i] == 5 for i in c); o = [i for i in c if TYPE[i] != 5][0]
    r = classify(vecs(c), run_all=True); r.update({'axes': list(c), 'five_fold': j, 'extra': f'{TYPE[o]}-fold', 'k': len(c)})
    if r['status'] != 'flat':
        # extra-axis position: how many of the five-fold axes are coplanar with it in pairs (planes through the extra axis and 2 five-folds)
        fv = [LINES[i] for i in c if TYPE[i] == 5]
        r['coplanar_pairs_with_extra'] = sum(1 for a, b in itertools.combinations(fv, 2) if det3(a, b, LINES[o]) == Z0)
        r['angle_between_extra_and_fivefold_cos2'] = sorted(set(str(dot(LINES[o], v) * dot(LINES[o], v) / (dot(LINES[o], LINES[o]) * dot(v, v))) for v in fv))
    rows.append(r)
    print(f"  {j} five-fold + {TYPE[o]}-fold {c}: {r['status']} belts {r.get('belts')} angles {r.get('angles')} "
          f"fails {r.get('local_fails_at')} cert {r.get('certificate')} copl {r.get('coplanar_pairs_with_extra')}", flush=True)
st = collections.Counter((r['five_fold'], r['extra'], r['status']) for r in rows)
print('  family counts:', dict(sorted(st.items())))
solid = [r for r in rows if r['status'] != 'flat']
check(all(not r['local_fails_at'] and r['certificate'] is None for r in solid if r['status'] == 'T'),
      'control: on every member that tiles, the local test passes and no certificate u is found')
check(all(r['configs_exact'] is True for r in solid), 'every angle of the 38 solids has the exact form p + s beta; every kept configuration is an exact identity')
check(all(r['status'] in ('T', 'L', 'B') for r in solid), f'every one of the {len(solid)} solids of the family is decided (T, L or B; none open)')
check(all(r['zone_sums_ok'] for r in solid), 'every zone: belt angles sum to (2m - 2) x 180 (so Dehn invariant zero)')
check(all((r['status'] == 'T') == (max(r['belts']) <= 6) for r in solid), 'T exactly when every belt has 4 or 6 faces')
check(all(r['status'] == 'T' for r in solid if r['five_fold'] <= 3), 'j = 2, 3: every member tiles by translations (3 or 4 generators)')
check(all(r['status'] != 'T' for r in solid if r['five_fold'] >= 5), 'j = 5, 6: no member tiles')
nT = sum(r['status'] == 'T' for r in solid); nL = sum(r['status'] == 'L' for r in solid); nB = sum(r['status'] == 'B' for r in solid)
print(f'  family: {len(rows)} orbits, {len(rows) - len(solid)} flat, {len(solid)} solids: {nT} tile by translations, {nL} local test, {nB} edge balance')
def split_meet(r):
    """j = 4: the extra axis lies on the plane of two of the four five-fold axes AND on the plane of the other two"""
    fv = [i for i in r['axes'] if TYPE[i] == 5]; e = LINES[[i for i in r['axes'] if TYPE[i] != 5][0]]
    return any(det3(LINES[a], LINES[b], e) == Z0 and det3(LINES[c_], LINES[d_], e) == Z0
               for a, b, c_, d_ in [(fv[0], fv[1], fv[2], fv[3]), (fv[0], fv[2], fv[1], fv[3]), (fv[0], fv[3], fv[1], fv[2])])
check(all((r['status'] == 'T') == split_meet(r) for r in solid if r['five_fold'] == 4),
      'j = 4: tiles exactly when the extra axis is the meet of the plane of two of the five-fold axes with the plane of the other two')
check(all(r['status'] == 'flat' for r in rows if r['five_fold'] == 2 and det3(*vecs(r['axes'])) == Z0) and len(rows) - len(solid) == 3,
      'the 3 flat members: two five-fold axes and an extra axis in their plane')

# irrational angles (exact): 2 cos 2theta = 2(2c2 - 1) in Q(sqrt5); a rational multiple of pi needs it to be an algebraic integer of Z[phi]
def alg_int(x): return (2 * x.a).denominator == 1 and (x.a * x.a - 5 * x.b * x.b).denominator == 1
irr = set()
for r in solid:
    for k, a in zip(r.get('angle_keys', []), r.get('angles', [])):
        kk = eval(k, {'Fraction': Fr})[0]; c2 = Q5(kk[0], kk[1]); x = 2 * (2 * c2 - 1)
        if not alg_int(x): irr.add(a)
print('  angles certified NOT rational multiples of pi:', sorted(irr))
forms = {a: f for r in solid for a, f in zip(r['angles'], r['angle_forms'])}
check(sorted(irr) == sorted(a for a, f in forms.items() if f[1] != 0) and len(irr) == 6,
      f'the irrational angles of the 38 solids are exactly those with s != 0: {sorted((a, tuple(forms[a])) for a in irr)}')
check(any(f == [0, 2] for f in forms.values()) and C2B2 == Q5(Fr(1, 5)), '2 beta (= arctan 2) occurs; cos^2(2 beta) = 1/5')
check(any(abs(a - 121.7175) < 1e-3 for a in irr), 'some members have dihedral angles that are not rational multiples of pi (e.g. 121.7175 deg)')
EX = (0, 1, 2, 3, 4, 6)
ex = [r for r in rows if tuple(r['axes']) == canon(EX)][0]
print('  example rhombic icosahedron + one three-fold axis:', ex['status'], ex['angles'], ex['configs'], ex['zone_vectors'], ex['certificate'])
check(ex['status'] == 'B' and ex['angles'] == [108.0, 120.0, 144.0], 'rhombic icosahedron + a three-fold axis: angles 108, 120, 144; edge balance')

# geometry for the figures (unit generator vectors), float
def faces_float(vs):
    V = [np.array([float(x) for x in v]) for v in vs]; V = [v / np.linalg.norm(v) for v in V]
    planes = []
    for i, j in itertools.combinations(range(len(vs)), 2):
        n = cross(vs[i], vs[j])
        if any(par(n, p) for p in planes): continue
        planes.append(n)
    F = []
    for n in planes:
        inpl = [i for i in range(len(vs)) if dot(n, vs[i]) == Z0]; nf = np.array([float(x) for x in n]); nf /= np.linalg.norm(nf)
        for sg in (1, -1):
            cc = sum((0.5 * np.sign(sg * float(dot(n, vs[k]))) * V[k] for k in range(len(vs)) if k not in inpl), np.zeros(3))
            e1 = V[inpl[0]]; e2 = np.cross(sg * nf, e1)
            gs = []
            for i in inpl:
                g = V[i]; a = np.arctan2(g @ e2, g @ e1) % (2 * np.pi)
                gs.append(g if a < np.pi - 1e-9 else -g)
            gs.sort(key=lambda g: np.arctan2(g @ e2, g @ e1) % (2 * np.pi))
            p = cc - sum(gs) / 2; poly = [p]
            for g in gs + [-g for g in gs][:-1]: p = p + g; poly.append(p)
            F.append([q_.tolist() for q_ in poly])
    return F
for r in rows:
    if r['status'] == 'flat': continue
    F = faces_float(vecs(r['axes'])); r['faces'] = len(F); r['face_sizes'] = dict(collections.Counter(len(f) for f in F))
    # Euler check
    P = []
    for f in F:
        for p in f:
            if not any(np.linalg.norm(np.subtract(p, q_)) < 1e-9 for q_ in P): P.append(p)
    E = sum(len(f) for f in F) // 2; r['corners'] = len(P); r['edges'] = E
    ok &= len(P) - E + len(F) == 2
    geo.append({'axes': r['axes'], 'F': F, 'status': r['status'], 'five_fold': r['five_fold'], 'extra': r['extra']})
check(all(r.get('corners', 0) - r.get('edges', 0) + r.get('faces', 0) == 2 for r in solid), 'every solid of the family: V - E + F = 2')
three = [i for i in range(31) if TYPE[i] == 3]; FE = faces_float(vecs(three))
check(len(FE) == 90 and all(len(f) == 4 for f in FE), 'the ten three-fold axes alone: 90 parallelogram faces (the rhombic enneacontahedron), no five-fold generator')

# ---------- census of all mixed sets of 5 axes
cen = {}; cen_open = {}
for S in itertools.combinations(range(31), 5):
    if not any(TYPE[i] == 5 for i in S) or all(TYPE[i] == 5 for i in S): continue
    c = canon(S)
    if c in cen: continue
    cr = classify(vecs(c)); cen[c] = cr['status']
    if cr['status'] == '?': cen_open[c] = cr
cc = collections.Counter(cen.values()); print('  census, mixed sets of 5 axes:', len(cen), 'orbits', dict(cc), f'{time.time() - t0:.0f} s')
openc = [list(c) for c, s in cen.items() if s not in ('T', 'L', 'B', 'flat')]
# exact Farkas duals for the open ones: mu_c >= 0, l_g >= 1 with sum mu_c n_c = sum l_g z_g (so no u can exist, for those lengths)
def dual(cr, equal=False):
    C, Z = cr['configs'], cr['zone_vectors']; r = len(Z[0])
    nv = len(C) + len(Z)
    Aeq = [[C[i][a] for i in range(len(C))] + [-Z[g][a] for g in range(len(Z))] for a in range(r)]
    bounds = [(0, None)] * len(C) + ([(1, 1)] * len(Z) if equal else [(1, None)] * len(Z))
    rr = linprog([0] * len(C) + [1] * len(Z), A_eq=Aeq, b_eq=[0] * r, bounds=bounds, method='highs')
    if rr.status != 0: return None
    for den in (1, 2, 3, 4, 6, 12, 60, 1000, 100000):
        x = [Fr(v).limit_denominator(den) for v in rr.x]; mu, l = x[:len(C)], x[len(C):]
        if all(m >= 0 for m in mu) and all(v >= 1 for v in l) and all(sum(mu[i] * C[i][a] for i in range(len(C))) == sum(l[g] * Z[g][a] for g in range(len(Z))) for a in range(r)):
            return [str(v) for v in l]
    return 'unverified'
nd = ne = nx = 0
for c, cr in cen_open.items():
    cr['dual'] = dual(cr); cr['dual_equal'] = dual(cr, True)
    nd += isinstance(cr['dual'], list) and cr['configs_exact'] is True; ne += isinstance(cr['dual_equal'], list) and cr['configs_exact'] is True
    nx += cr['configs_exact'] is True
print(f'  open 44: configurations exact for {nx}; exact Farkas dual (some lengths) for {nd}; already for equal generator vectors for {ne}')
check(sum(cc.values()) == len(cen) and cc.get('B-unverified', 0) == 0, f'census of 5 axes: {len(openc)} left open (local test passes, edge-balance cone contains the tile)')
json.dump({'lines': {'types': TYPE, 'vectors': [[str(x) for x in v] for v in LINES]}, 'family': rows,
           'census5': {'orbits': len(cen), 'counts': dict(cc), 'open': openc, 'open_detail': {str(list(c)): {k: v for k, v in cr.items() if k in ('angles', 'angle_forms', 'configs_exact', 'dual', 'dual_equal', 'belts')} for c, cr in cen_open.items()}, 'open_exact_configs': nx, 'open_exact_dual': nd, 'open_exact_dual_equal_vectors': ne},
           'controls': {'golden': {k: v['status'] for k, v in gres.items()}}, 'irrational_angles_deg': sorted(irr)},
          open(os.path.join(STUDY, 'data', 'mixed_zonohedra.json'), 'w'), indent=1, default=str)
pickle.dump(geo, open(os.path.join(STUDY, 'data', 'mixed_geo.pkl'), 'wb'))
print('FINAL ok' if ok else 'FINAL FAIL')
