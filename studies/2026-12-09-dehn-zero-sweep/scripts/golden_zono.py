# DICTO · dictospheres.com — complete classification of the golden zonohedra (DICTO 9 Dec 2026: "so classify the golden zonohedra
# completely"). With Claude (Anthropic). Exact in Q(sqrt5) (q5.py); runs on the compute host.
#
# FAMILY. Z(S, l) = the zonotope sum_{i in S} [-l_i v_i / 2, l_i v_i / 2], S a subset of the six five-fold axes of the icosahedron
# v = (0, 1, ±phi), (1, ±phi, 0), (±phi, 0, 1) (cyclic), l_i > 0. Solids need |S| >= 3. Two generators on one axis add up, so this is every
# zonotope whose generators lie on five-fold axes. Up to rotation/reflection (the icosahedral group acts on the six lines as PSL(2,5),
# central inversion trivially) and scaling, we LIST the members with l_i in {1, phi} (equal lengths: l = 1); every statement below about
# Dehn invariant and tiling is PROVED for ALL positive lengths (the dihedral angles depend only on the lines, the proofs never use lengths).
#
# What is checked here, exactly:
#  (0) the 60 rotations of I permute the six lines; no three axes coplanar; orbits of (S, labels) under I.
#  (1) every face, edge and dihedral angle; each dihedral is identified exactly (cos^2 in Q(sqrt5) and the sign) as a multiple of 36 deg;
#      zone sums. Dehn: every edge angle is a rational multiple of pi, so D = sum l (x) theta = 0 (exact, any lengths).
#  (2) translation tiling (Venkov-McMullen for zonotopes: a zonotope tiles by translates iff every belt has 4 or 6 faces): belts have
#      2(|S| - 1) faces, so iff |S| <= 4.
#  (3) any isometries: the local edge-angle test (Chentouf-Sun Prop. 2.3; census_lib.local_edge_test) and, when no 180 enters any
#      solution, the EDGE BALANCE: every generic edge point is surrounded by one of the configurations C (multisets of angles summing to
#      360, each piece with an edge on the line); integrating over a large ball, the edge lengths per angle of the pieces, T_a, must be a
#      non-negative combination sum_c w_c n_c(a) (boundary terms are O(R^2) against R^3). |S| = 6: the local test fails at 144.
#      |S| = 5: angles 108, 144; the only configuration is {108, 108, 144}; per piece T_108 : T_144 = 1 : 3 (each zone: 2 edges at 108,
#      6 at 144, all of the zone's length), against 2 : 1 required: no tiling.
#  (4) heptahedral rescue of every non-tiler: cone from the centre, each face split at its centre, each cone cut as in #126; kinds by the
#      exact Gram matrix up to order (mirror images together); achiral iff a transposition keeps it; hands by the sign of the determinant.
# Controls (must hold): cube (3 coordinate axes) and RD (4 cube diagonals) through the same code: 6/24/1 and 12/48/1 pieces/kinds, local
# test passes; the RT (|S| = 6, equal lengths) reproduces 120 pieces of 1 chiral kind (60 + 60) of study 2026-12-08-rt-pyramid and fails
# the local test; the oblate and prolate golden rhombohedra are the two orbits of three axes.
import itertools, json, os, pickle, sys
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI, q, vadd, vsub, vmul, dot, cross, det3, matmul, matvec, vkey

HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..')
ok = True
def check(cond, msg):
    global ok
    print(('  ok   ' if cond else '  FAIL ') + msg, flush=True); ok &= bool(cond)

Z0, ONE = Q5(0), Q5(1)
AX = []
for cyc in range(3):
    for s in (1, -1):
        w = [Z0, ONE, s * PHI]; AX.append(tuple(w[-cyc:] + w[:-cyc]) if cyc else tuple(w))
NAMES = ['a', 'b', 'c', 'd', 'e', 'f']

# ---------- (0) the rotation group on the lines
h = Fr(1, 2); iphi = PHI - 1
P = ((Z0, Z0, ONE), (ONE, Z0, Z0), (Z0, ONE, Z0))
D = ((ONE, Z0, Z0), (Z0, -ONE, Z0), (Z0, Z0, -ONE))
M = ((Q5(h), -PHI * h, iphi * h), (PHI * h, iphi * h, Q5(-h)), (iphi * h, Q5(h), PHI * h))
I3 = ((ONE, Z0, Z0), (Z0, ONE, Z0), (Z0, Z0, ONE))
QS = ((ONE, Z0, Z0), (Z0, Z0, ONE), (Z0, ONE, Z0))   # y <-> z: M is written for the other orientation of the icosahedron
M = matmul(QS, matmul(M, QS))
def mkey(A): return tuple(vkey(r) for r in A)
check(matmul(M, tuple(zip(*M))) == I3 and det3(*M) == ONE, 'the 5-fold generator is a rotation')
G = {mkey(I3): I3}; fr = [I3]
while fr:
    nf = []
    for A in fr:
        for B in (P, D, M):
            C = matmul(A, B)
            if mkey(C) not in G: G[mkey(C)] = C; nf.append(C)
    fr = nf
G = list(G.values()); check(len(G) == 60, f'rotation group of the icosahedron: {len(G)} elements')
def line_of(v):
    for j, u in enumerate(AX):
        c = cross(u, v)
        if all(x == Z0 for x in c): return j
    return None
PERMS = []
for A in G:
    p = tuple(line_of(matvec(A, v)) for v in AX); assert None not in p; PERMS.append(p)
check(len(set(PERMS)) == 60, 'the 60 rotations act faithfully on the six lines (PSL(2,5))')
check(all(det3(AX[i], AX[j], AX[k]) != Z0 for i, j, k in itertools.combinations(range(6), 3)), 'no three five-fold axes coplanar')

def canon(S, lab):
    """S tuple of axis indices, lab dict axis -> 'a' (1) or 'b' (phi); canonical form up to rotation and (constant labels) scaling"""
    labs = set(lab[i] for i in S)
    if len(labs) == 1: lab = {i: 'a' for i in S}
    return min(tuple(sorted((p[i], lab[i]) for i in S)) for p in PERMS)

MEMBERS = {}
for k in range(3, 7):
    for S in itertools.combinations(range(6), k):
        for L in itertools.product('ab', repeat=k):
            c = canon(S, dict(zip(S, L)))
            MEMBERS.setdefault(c, (S, dict(zip(S, L))))
print('members (subset of the six axes, lengths in {1, phi}) up to symmetry and scale:', len(MEMBERS))

# ---------- (1) geometry of one zonotope
COS2 = [(Q5(Fr(3, 8), Fr(1, 8)), 36, 144), (Q5(Fr(3, 8), Fr(-1, 8)), 72, 108), (Q5(0), 90, 90), (Q5(Fr(1, 4)), 60, 120),
        (Q5(Fr(1, 2)), 45, 135), (Q5(Fr(3, 4)), 30, 150)]
def dihedral(n1, n2):
    d = dot(n1, n2); c2 = d * d / (dot(n1, n1) * dot(n2, n2))
    for c, small, large in COS2:
        if c2 == c: return large if d.sign() > 0 else small   # interior angle > 90 iff outward normals make an acute angle
    return None

def zonotope(gens):
    """gens: list of (name, vector). Returns faces [(pair, centre, corners, outward normal)], edges {key: (zone, [face idx])}, corners"""
    F = []
    for (i, gi), (j, gj) in itertools.combinations(list(enumerate(gens)), 2):
        n = cross(gi[1], gj[1]); c = (Z0, Z0, Z0)
        for kk, gk in enumerate(gens):
            if kk in (i, j): continue
            s = dot(n, gk[1]).sign(); assert s != 0
            c = vadd(c, vmul(Q5(Fr(s, 2)), gk[1]))
        if dot(n, c).sign() < 0: n = tuple(-x for x in n)
        for sg in (1, -1):
            cc = vmul(Q5(sg), c); nn = vmul(Q5(sg), n); hi = vmul(Q5(h), gi[1]); hj = vmul(Q5(h), gj[1])
            corners = [vadd(vadd(cc, hi), hj), vsub(vadd(cc, hi), hj), vsub(vsub(cc, hi), hj), vadd(vsub(cc, hi), hj)]
            F.append(((i, j), cc, corners, nn))
    E = {}
    for fi, (pr, cc, cs, nn) in enumerate(F):
        for t in range(4):
            a, b = cs[t], cs[(t + 1) % 4]; zone = pr[1] if t % 2 == 0 else pr[0]   # corners 0-1 differ by g_j, 1-2 by g_i
            key = frozenset((vkey(a), vkey(b))); E.setdefault(key, [zone, []])[1].append(fi)
    assert all(len(v[1]) == 2 for v in E.values())
    return F, E

def analyse(gens, name):
    F, E = zonotope(gens); k = len(gens)
    edges = []
    for key, (zone, (f1, f2)) in E.items():
        th = dihedral(F[f1][3], F[f2][3]); edges.append((zone, th))
    out = {'name': name, 'k': k, 'faces': len(F), 'edges': len(edges)}
    out['angles'] = sorted(set(t for _, t in edges)) if None not in [t for _, t in edges] else None
    zones = {}
    for z, t in edges: zones.setdefault(z, []).append(t)
    out['zones'] = {gens[z][0]: sorted(v) for z, v in zones.items()}
    out['belts'] = sorted(set(sum(1 for f in F if z in f[0]) for z in range(k)))
    return F, E, edges, out

def local_test(angles):
    vals = sorted(set(angles)) + [180]; res = {}
    for a in sorted(set(angles)):
        sols = []
        def rec(i, left, cnt):
            if left == 0: sols.append(dict(cnt)); return
            if i == len(vals) or left < 0: return
            v = vals[i]; m = 0
            while m * v <= left:
                c2 = dict(cnt)
                if m: c2[v] = m
                rec(i + 1, left - m * v, c2); m += 1
        rec(0, 360 - a, {}); res[a] = sols
    return res

def balance(edges_len, lt):
    """edges_len: {angle: total length (Q5)} of one piece. Configurations: own angle + a solution, when no solution uses 180.
    Returns (applicable, feasible, configs)."""
    if any(180 in s for v in lt.values() for s in v): return False, None, None
    C = set()
    for a, sols in lt.items():
        for s in sols:
            c = dict(s); c[a] = c.get(a, 0) + 1; C.add(tuple(sorted(c.items())))
    C = sorted(C); A = sorted(edges_len)
    if not C: return False, None, C
    if len(C) == 1:
        n = dict(C[0]); a0 = A[0]
        feas = all(edges_len[a] * n.get(a0, 0) == edges_len[a0] * n.get(a, 0) for a in A) and all(a in n for a in A)
        return True, feas, C
    from scipy.optimize import linprog
    Aeq = [[dict(c).get(a, 0) for c in C] for a in A]; beq = [float(edges_len[a]) for a in A]
    r = linprog([0] * len(C), A_eq=Aeq, b_eq=beq, bounds=[(0, None)] * len(C)); return True, r.status == 0, C

def hepta_cut(F):
    kinds = {}
    for pr, cc, cs, nn in F:
        for t in range(4):
            vs = [cc, cs[t], cs[(t + 1) % 4]]
            Gm = [[dot(vs[p], vs[r]) for r in range(3)] for p in range(3)]
            keys = {o: tuple(Gm[o[p]][o[r]].key() for p in range(3) for r in range(p, 3)) for o in itertools.permutations(range(3))}
            km = min(keys.values()); best = [o for o in keys if keys[o] == km]
            achiral = len(best) > 1
            hand = 0 if achiral else det3(*[vs[i] for i in best[0]]).sign()
            K = kinds.setdefault(km, {'n': 0, 'achiral': achiral, 'hands': [0, 0]})
            K['n'] += 1
            if hand: K['hands'][0 if hand > 0 else 1] += 1
    return kinds

def length(lab): return ONE if lab == 'a' else PHI

# ---------- controls through the same code
def ctrl(name, vecs):
    F, E, ed, out = analyse([(f'g{i}', v) for i, v in enumerate(vecs)], name)
    K = hepta_cut(F); lt = local_test([t for _, t in ed])
    return out, K, lt
cube = [tuple(Q5(x) for x in v) for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
rd = [tuple(Q5(x) for x in v) for v in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1))]
o, K, lt = ctrl('cube', cube)
check(o['faces'] == 6 and 4 * o['faces'] == 24 and len(K) == 1 and all(lt.values()) and o['angles'] == [90], f'control cube: {o["faces"]} faces, angles {o["angles"]}, 24 pieces, {len(K)} kind, local test passes')
o, K, lt = ctrl('RD', rd)
check(o['faces'] == 12 and len(K) == 1 and all(lt.values()) and o['angles'] == [120], f'control RD: {o["faces"]} faces, angles {o["angles"]}, 48 pieces, {len(K)} kind, local test passes')

# ---------- the classification
NAME = {3: 'golden rhombohedron', 4: "Bilinski's dodecahedron", 5: 'rhombic icosahedron', 6: 'rhombic triacontahedron (Kepler)'}
rows = []; geo = {}
for c, (S, lab) in sorted(MEMBERS.items(), key=lambda kv: (len(kv[0]), kv[0])):
    gens = [(NAMES[i] + ('' if lab[i] == 'a' else 'φ'), vmul(length(lab[i]), AX[i])) for i in S]
    F, E, ed, out = analyse(gens, '')
    k = len(S)
    # name
    if k == 3:
        # prolate iff the triple product of the three axis vectors, oriented to make acute pairwise angles, ... decided by the rhombus angles
        # of the equal-length member: the three face angles at the corner where all three generators meet with positive sign
        g = [AX[i] for i in S]
        sgn = [dot(g[0], g[1]).sign(), dot(g[0], g[2]).sign(), dot(g[1], g[2]).sign()]
        kind = 'prolate' if sgn[0] * sgn[1] * sgn[2] > 0 else 'oblate'
        base = f'{kind} golden rhombohedron'
    else: base = NAME[k]
    equal = all(lab[i] == 'a' for i in S)
    nm = base if equal else base + ' type, lengths ' + ''.join('1' if lab[i] == 'a' else 'φ' for i in S)
    # (1) angles exact; Dehn
    angs = [t for _, t in ed]; exact = None not in angs
    zone_sums_ok = all(sum(v) == (len(v) - 2) * 180 for v in out['zones'].values())
    dehn0 = exact and all(t % 36 == 0 or t in (90, 120, 60) for t in angs)
    # (2) translations
    trans = max(out['belts']) <= 6
    # (3) isometries
    lt = local_test(angs)
    fails = [a for a, s in lt.items() if not s]
    Tl = {}
    for (zone, th) in ed:
        Tl[th] = Tl.get(th, Q5(0)) + length(lab[S[zone]])
    bal = balance(Tl, lt)
    if trans: verdict, proof = 'tiles (by translations)', f'zonotope, every belt {out["belts"]} faces (Venkov-McMullen)'
    elif fails: verdict, proof = 'does not tile', f'local test fails at {fails} (360 - a not a sum of angles {sorted(set(angs))} and 180s)'
    elif bal[0] and not bal[1]:
        n = dict(bal[2][0]) if len(bal[2]) == 1 else None
        verdict = 'does not tile'
        proof = (f'local test passes but forces every edge point to {bal[2]} (no face contact); edge balance: per piece lengths at '
                 f'{ {a: str(v) for a, v in Tl.items()} } (ratio {sorted(Tl)[0]}:{sorted(Tl)[1]} = 1:3) vs configuration ratio 2:1')
    else: verdict, proof = 'OPEN', 'local test and balance pass'
    K = hepta_cut(F) if not trans else hepta_cut(F)
    kl = sorted([(v['n'], 'achiral' if v['achiral'] else f"chiral {v['hands'][0]}+{v['hands'][1]}") for v in K.values()], reverse=True)
    row = {'member': nm, 'axes': [NAMES[i] for i in S], 'lengths': ['1' if lab[i] == 'a' else 'phi' for i in S], 'k': k,
           'faces': out['faces'], 'edges': out['edges'], 'angles_deg': sorted(set(angs)), 'zones': out['zones'], 'belts': out['belts'],
           'zone_sums_ok': zone_sums_ok, 'dehn_zero_exact': dehn0, 'tiles_by_translations': trans, 'verdict': verdict, 'proof': proof,
           'local_test': {str(a): s for a, s in lt.items()}, 'lengths_per_angle': {str(a): str(v) for a, v in Tl.items()},
           'hepta': {'pieces': 4 * out['faces'], 'kinds': len(K), 'list': kl}}
    rows.append(row)
    geo[nm] = {'F': [[[float(x) for x in p] for p in cs] for _, _, cs, _ in F], 'centres': [[float(x) for x in cc] for _, cc, _, _ in F],
               'k': k, 'equal': equal, 'verdict': verdict}
    print(f"{nm}: axes {row['axes']} lengths {row['lengths']}; {out['faces']} faces, {out['edges']} edges; angles {row['angles_deg']}; "
          f"belts {out['belts']}; Dehn 0 {dehn0}; {verdict}: {proof}; hepta {4 * out['faces']} pieces, {len(K)} kinds {kl}", flush=True)
    ok &= exact and zone_sums_ok and dehn0

# ---------- checks on the classification
by = {}
for r in rows: by.setdefault(r['k'], []).append(r)
check(sorted(set(r['member'].split(' type')[0] for r in by[3])) == ['oblate golden rhombohedron', 'prolate golden rhombohedron'],
      'three axes: two line classes, prolate and oblate')
check(len([r for r in by[3] if 'lengths' not in r['member']]) == 2 and len([r for r in by[4] if 'lengths' not in r['member']]) == 1
      and len(by[5]) >= 1 and len(by[6]) >= 1, 'equal lengths: 2 + 1 + 1 + 1 members (rhombohedra, Bilinski, rhombic icosahedron, RT)')
check(all(r['tiles_by_translations'] == (r['k'] <= 4) for r in rows), 'tiles by translations iff 3 or 4 axes (belts 4/6 vs 8/10)')
check(all(r['verdict'] == 'does not tile' for r in rows if r['k'] >= 5), 'every member on 5 or 6 axes: does not tile (proved)')
check(all(r['angles_deg'] == [144] for r in by[6]) and all(r['angles_deg'] == [108, 144] for r in by[5]), 'angles: 6 axes {144}; 5 axes {108, 144}')
check(all(all(sorted(v) == [108, 108, 144, 144, 144, 144, 144, 144] for v in r['zones'].values()) for r in by[5]),
      '5 axes: every zone 2 edges at 108 and 6 at 144')
rt = [r for r in by[6] if 'lengths' not in r['member']][0]
check(rt['hepta']['pieces'] == 120 and rt['hepta']['kinds'] == 1 and rt['hepta']['list'][0][1] == 'chiral 60+60', 'control RT: 120 heptahedra, 1 kind, 60 + 60 (study 2026-12-08)')
check(all(r['dehn_zero_exact'] for r in rows), 'every member: Dehn invariant zero (every dihedral angle a rational multiple of pi)')
json.dump(rows, open(os.path.join(STUDY, 'data', 'golden_zonohedra.json'), 'w'), indent=1, default=str)
pickle.dump(geo, open(os.path.join(STUDY, 'data', 'golden_zonohedra_geo.pkl'), 'wb'))
print('counts by number of axes:', {k: len(v) for k, v in sorted(by.items())})
print('FINAL ok' if ok else 'FINAL FAIL')
