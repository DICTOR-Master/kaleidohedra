"""The Dehn table (DICTO decision 1a, 21 Dec 2026): exact Dehn invariants of the catalogued pieces in one basis
(T = arccos 1/3, A = arccos 1/sqrt5, B = the Dehn Canon's beta), the controls, and the repeating units of #47 and
#106 with and without their bridge pieces.  Usage: python dehn_table.py  (writes ../results/)."""
import json, os, sys, itertools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dehn_engine import *

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, '..', 'results')
log = open(os.path.join(RES, 'dehn-table.log'), 'w')


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    log.write(s + '\n'); log.flush()


h = sp.Rational(1, 2)
z = sp.Integer(0)
# ---------------------------------------------------------------- solids (edge 1 unless stated)
TET = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
TET = scale(TET, 1 / (2 * s2))
OCT = scale([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], 1 / s2)
CUBE = scale(list(itertools.product([1, -1], repeat=3)), h)
DOD = cyc_signs((phi / 2, phi / 2, phi / 2))[:8] + cyc_signs((z, h, phi ** 2 / 2))
ICO = cyc_signs((z, h, phi / 2))
CO = scale(cyc_signs((z, 1, 1)), 1 / s2)            # cuboctahedron, edge 1
RD = scale([(1, 1, 1), (1, 1, -1), (1, -1, 1), (1, -1, -1), (-1, 1, 1), (-1, 1, -1), (-1, -1, 1), (-1, -1, -1),
            (2, 0, 0), (-2, 0, 0), (0, 2, 0), (0, -2, 0), (0, 0, 2), (0, 0, -2)], h)

PIECES = {}   # name -> (Poly, description)


def add(name, verts, desc):
    PIECES[name] = (Poly(name, verts), desc)


add('T', TET, 'regular tetrahedron, edge 1')
add('O', OCT, 'regular octahedron, edge 1')
add('C', CUBE, 'cube, edge 1')
add('D', DOD, 'regular dodecahedron, edge 1')
add('I', ICO, 'regular icosahedron, edge 1')
add('CO', CO, 'cuboctahedron, edge 1')
add('RD', RD, 'rhombic dodecahedron (cube of edge 1 + 6 pyramids)')
# face pyramids (#44): a face joined to the centre, parent edge 1
def facepyr(V, face_pred):
    return [(z, z, z)] + [v for v in V if face_pred(v)]
add('pyr-T', facepyr(TET, lambda v: float(v[0] + v[1] + v[2]) < -0.1 or False) if False else
    [(z, z, z)] + [v for v in TET if v != TET[0]], 'face pyramid of the tetrahedron (= Q of #47), edge 1')
add('pyr-O', [(z, z, z)] + [v for v in OCT if all(float(x) >= 0 for x in v)], 'face pyramid of the octahedron, edge 1')
add('pyr-C', [(z, z, z)] + [v for v in CUBE if v[2] > 0], 'face pyramid of the cube, edge 1')
_nD = (z, phi, 1)  # a face normal of DOD
_mx = max(float(sum(a * b for a, b in zip(_nD, v))) for v in DOD)
add('pyr-D', [(z, z, z)] + [v for v in DOD if abs(float(sum(a * b for a, b in zip(_nD, v))) - _mx) < 1e-9],
    'face pyramid of the dodecahedron, edge 1')
_nI = (1, 1, 1)
_mx = max(float(sum(a * b for a, b in zip(_nI, v))) for v in ICO)
add('pyr-I', [(z, z, z)] + [v for v in ICO if abs(float(sum(a * b for a, b in zip(_nI, v))) - _mx) < 1e-9],
    'face pyramid of the icosahedron (Cleo-Icos), edge 1')
# #47 kit
ROOF = [(phi / 2, phi / 2, phi / 2), (phi / 2, -phi / 2, phi / 2), (-phi / 2, phi / 2, phi / 2),
        (-phi / 2, -phi / 2, phi / 2), (z, h, phi ** 2 / 2), (z, -h, phi ** 2 / 2)]
CUBEPHI = scale(CUBE, phi)
add('roof', ROOF, "Euclid's roof of the dodecahedron of edge 1 (on the cube of edge phi)")
add('cube-phi', CUBEPHI, 'cube of edge phi')
add('Y', CUBEPHI + ROOF[4:], 'Y = cube of edge phi + one roof (convex; computed directly)')
add('P', [v for v in OCT if float(v[2]) >= 0], 'P = half octahedron, edge 1')
L = phi ** 2 / s2
add('O-L', scale(OCT, L), 'octahedron of edge L = phi^2/sqrt2 (#47 icosahedron slab; #106 sphere-unit octahedron)')
add('pyr-RD', [v for v in CUBEPHI if v[2] > 0] + [(z, z, phi)], 'square pyramid of the RD cell (base cube face, edge phi, height phi/2)')
add('ct-phi', [(z, z, z), (phi, z, z), (z, phi, z), (z, z, phi)], 'corner tetrahedron, legs phi (#106 skin of T)')
add('ct-phi/2', [(z, z, z), (phi / 2, z, z), (z, phi / 2, z), (z, z, phi / 2)], 'corner tetrahedron, legs phi/2 (#106 skins of O, CO)')
add('T-sk', scale(TET, phi * s2), 'tetrahedron of edge phi*sqrt2 (#106, inside its skin)')
add('O-sk', scale(OCT, phi / s2), 'octahedron of edge phi/sqrt2 (#106, inside its skin)')
add('CO-sk', scale(CO, phi / s2), 'cuboctahedron of edge phi/sqrt2 (#106, inside its skin)')
# Karma (#22): I of edge 1/phi, pentagonal pyramids, AXE, CLEO (dodecahedron of edge 1)
IK = cyc_signs((z, h, 1 / (2 * phi)))
add('I-K', IK, 'Karma icosahedron, edge 1/phi')
dverts = DOD
def near(v, pts, k):
    return sorted(pts, key=lambda w: float(sum((a - b) ** 2 for a, b in zip(v, w))))[:k]
# CLEO: apex the dodecahedron corner (phi/2)(1,1,1), base the nearest Karma icosahedron face
apex = (phi / 2, phi / 2, phi / 2)
add('CLEO', [apex] + near(apex, IK, 3), 'CLEO (#22, Karma scale): icosahedron face + dodecahedron corner')
# pentagonal pyramid: base the dodecahedron face with normal n, apex the Karma vertex on n
kv = max(IK, key=lambda v: float(sum(a * b for a, b in zip(_nD, v))))
_mx = max(float(sum(a * b for a, b in zip(_nD, v))) for v in DOD)
dface = [v for v in DOD if abs(float(sum(a * b for a, b in zip(_nD, v))) - _mx) < 1e-9]
add('pent-pyr', dface + [kv], 'pentagonal pyramid of the Karma shell: dodecahedron face + icosahedron corner')
# AXE: a dodecahedron edge of that face and the icosahedron edge joining the apexes of its two faces
d1, d2 = dface[0], min(dface[1:], key=lambda w: float(sum((a - b) ** 2 for a, b in zip(dface[0], w))))
fac2 = [v for v in IK if v != kv]
kv2 = max(fac2, key=lambda v: float(sum(a * b for a, b in zip([(d1[i] + d2[i]) for i in range(3)], v))))
add('AXE', [d1, d2, kv, kv2], 'AXE (#22, Karma scale): a dodecahedron edge + the icosahedron edge across it')
# library pieces (exact corners from the generated Lean files)
LIBDESC = {'ant': 'Antonius (#44), library frame', 'og': 'OG, library frame', 'cog': 'cut OG, library frame',
           'hc': 'half Admiral Cap, library frame (icosahedron of edge 4)', 'to': 'truncated octahedron, library frame',
           'tt': 'truncated tetrahedron, library frame', 'ti': 'truncated icosahedron, library frame',
           'td': 'truncated dodecahedron, library frame', 'tid': 'truncated icosidodecahedron, library frame',
           'id': 'icosidodecahedron, library frame', 'tco': 'truncated cuboctahedron, library frame',
           'j63': 'J63 (tridiminished icosahedron), library frame'}
LIB = json.load(open(os.path.join(RES, 'lib_corners.json')))
for x, desc in LIBDESC.items():
    d = sp.sqrt(LIB[x]['d'])
    V = [tuple(sp.Integer(a) + sp.Integer(b) * d for a, b in p) for p in LIB[x]['P']]
    add('lib-' + x, V, desc)

# ---------------------------------------------------------------- table
TAB = {}
say('# Dehn invariants: D(P) = L_T (x) T + L_A (x) A + L_B (x) B  (T = arccos 1/3, A = arccos 1/sqrt5, B = canon beta)')
for name, (P, desc) in PIECES.items():
    d, kinds = P.dehn()
    TAB[name] = d
    bad = [k for k in kinds if k[3] != 'certified']
    say(f'{name:10s} V={len(P.V):3d} E={len(P.edges):3d} | ' + ', '.join(f'L_{n} = {sp.sstr(v)}' for n, v in d.items() if not is_zero(v))
        + ('  (zero)' if dvec_is_zero(d) else '') + (f'  !! {len(bad)} edge kinds not certified/new' if bad else '') + f'   [{desc}]')
say('angles outside span{pi,T,A,B} (numerical, added to the basis):', NEWLOG if NEWLOG else 'none')

# ---------------------------------------------------------------- composite pieces (additivity: P u Q, disjoint interiors)
def comb(*t):
    return dvec_add(*[(k, TAB[n] if isinstance(n, str) else n) for k, n in t])
TAB['X'] = comb((1, 'cube-phi'), (-1, 'roof'))            # cube minus one roof
TAB['S'] = comb((1, 'cube-phi'), (-6, 'roof'))            # Dogstar
TAB['XR'] = comb((1, 'cube-phi'), (-1, 'pyr-RD'))
TAB['A'] = comb((2, 'lib-hc'))                            # Admiral Cap at library scale (I of edge 4)
TAB['A47'] = {n: simp(v / 4) for n, v in TAB['A'].items()}  # at #47 scale (I of edge 1)
TAB['Q'] = TAB['pyr-T']
TAB['Qp'] = {n: simp(v * L) for n, v in TAB['pyr-T'].items()}
TAB['cap'] = comb((sp.Rational(1, 8), 'D'), (-sp.Rational(1, 8), 'O-L'))   # #106 cap (8 congruent)
TAB['octant'] = comb((-1, 'ct-phi/2'))                    # cube of edge phi/2 minus its corner tetrahedron
TAB['RDcell'] = comb((1, 'cube-phi'), (6, 'pyr-RD'))
for k in ['X', 'S', 'XR', 'A47', 'Qp', 'cap', 'octant']:
    say(f'{k:10s} (composite) | ' + ', '.join(f'L_{n} = {sp.sstr(v)}' for n, v in TAB[k].items() if not is_zero(v)))

# ---------------------------------------------------------------- controls
CTRL = []
def control(label, d, want_zero=True):
    ok = dvec_is_zero(d) == want_zero
    CTRL.append((label, ok))
    say(('PASS ' if ok else 'FAIL ') + label)
control('cube: D = 0', TAB['C'])
control('rhombic dodecahedron: D = 0', TAB['RD'])
control('truncated octahedron: D = 0', TAB['lib-to'])
control('octet: 2 D(T) + D(O) = 0 (same edge)', comb((2, 'T'), (1, 'O')))
control('tetrahedron edge 1: D = 6 (x) T', comb((1, 'T'), (-1, {'T': sp.Integer(6)})))
control('octahedron edge 1: D = -12 (x) T', comb((1, 'O'), (1, {'T': sp.Integer(12)})))
control('dodecahedron edge 1: D = -30 (x) A  (theta_D = pi - A)', comb((1, 'D'), (1, {'A': sp.Integer(30)})))
control('Dehn Canon icosahedron: D(I, edge 1) = -30 (x) A - 60 (x) B  (canon: -120 A - 240 B at edge 4)', comb((1, 'I'), (1, {'A': sp.Integer(30), 'B': sp.Integer(60)})))
control('tetrahedron = 4 face pyramids', comb((1, 'T'), (-4, 'pyr-T')))
control('octahedron = 8 face pyramids', comb((1, 'O'), (-8, 'pyr-O')))
control('dodecahedron = 12 face pyramids', comb((1, 'D'), (-12, 'pyr-D')))
control('icosahedron = 20 face pyramids (Cleo-Icos)', comb((1, 'I'), (-20, 'pyr-I')))
control('octahedron = 2 P', comb((1, 'O'), (-2, 'P')))
control('Euclid: dodecahedron = cube(phi) + 6 roofs', comb((1, 'D'), (-1, 'cube-phi'), (-6, 'roof')))
control('Y computed directly = cube(phi) + roof', comb((1, 'Y'), (-1, 'cube-phi'), (-1, 'roof')))
control('Admiral Caps: 6 A (two half caps each, library) = O_L - I at #47 scale', comb((6, TAB['A47']), (-1, 'O-L'), (1, 'I')))
control('#106 skin of T: D = T(phi sqrt2) + 4 corner tetrahedra (phi) + 6 roofs', comb((1, 'D'), (-1, 'T-sk'), (-4, 'ct-phi'), (-6, 'roof')))
control('#106 skin of O: D = O(phi/sqrt2) + 8 octant pieces + 6 roofs', comb((1, 'D'), (-1, 'O-sk'), (-8, 'octant'), (-6, 'roof')))
control('#106 skin of CO: D = CO(phi/sqrt2) + 8 corner tetrahedra (phi/2) + 6 roofs', comb((1, 'D'), (-1, 'CO-sk'), (-8, 'ct-phi/2'), (-6, 'roof')))
control('#106 Karma skin: D = I(1/phi) + 12 pentagonal pyramids + 30 AXE + 20 CLEO', comb((1, 'D'), (-1, 'I-K'), (-12, 'pent-pyr'), (-30, 'AXE'), (-20, 'CLEO')))
control('#106 sphere-unit I: D = I(1) + 6 Admiral Caps + 8 caps', comb((1, 'D'), (-1, 'I'), (-6, TAB['A47']), (-8, 'cap')))
control('RD cell = cube(phi) + 6 pyramids has D = 0 (RD of edge phi*sqrt3/2)', TAB['RDcell'])
control('negative control: the dodecahedron alone is not zero', TAB['D'], want_zero=False)
control('negative control: the icosahedron alone is not zero', TAB['I'], want_zero=False)
# exact volume check of the Karma shell (guards the coordinates of CLEO, AXE, pentagonal pyramid)
def vol(V):
    hl = ConvexHull(np.array([[float(x) for x in v] for v in V]))
    return hl.volume
vk = vol(IK) + 12 * vol(PIECES['pent-pyr'][0].V) + 30 * vol(PIECES['AXE'][0].V) + 20 * vol(PIECES['CLEO'][0].V)
say(f'Karma shell volume check (float guard): {vk:.12f} vs dodecahedron {vol(DOD):.12f}')
CTRL.append(('Karma volume guard', abs(vk - vol(DOD)) < 1e-10))

# ---------------------------------------------------------------- repeating units
U = []
def unit(label, terms, bridges):
    full = comb(*terms)
    plat = comb(*[t for t in terms if isinstance(t[1], str) and t[1] not in bridges])
    zf = dvec_is_zero(full)
    say(f'UNIT {label}: with bridges sum = {"0" if zf else full};  Platonic solids alone: ' +
        ', '.join(f'L_{n} = {sp.sstr(v)}' for n, v in plat.items() if not is_zero(v)) or '0')
    U.append((label, zf, {n: str(v) for n, v in plat.items() if not is_zero(v)}))
    return zf
# #47 slabs (per period of the slab's own 2D lattice)
unit('#47 dodecahedron slab (2x2 cubes of edge phi x 3 layers): D + S + 2X + 2Y',
     [(1, 'D'), (1, 'S'), (2, 'X'), (2, 'Y')], {'S', 'X', 'Y'})
unit('#47 octet slab, one layer (2s x 2s x s): 4 T + 4 P', [(4, 'T'), (4, 'P')], {'P'})
unit('#47 octet slab without O: same with every O cut into 2 P', [(4, 'T'), (4, 'P')], {'P'})
unit('#47 octet slab without T: 16 Q + 4 P (each T cut into 4 Q)', [(16, 'Q'), (4, 'P')], {'P', 'Q'})
unit('#47 icosahedron slab (one (111) layer of the octet of edge L): I + 6 A + 8 Q\'', [(1, 'I'), (6, TAB['A47']), (8, 'Qp')], {'Qp'})
# (A47 and Qp passed as dicts are bridges; mark by identity)
U[-1] = U[-1]
plat_I = comb((1, 'I'))
say('   icosahedron slab without its bridges A, Q\': ' + ', '.join(f'L_{n} = {sp.sstr(v)}' for n, v in plat_I.items()))

# #106 one world: the periodic block of one_world.py (every mix), counted exactly
SOL = ['D', 'I', 'C', 'T', 'O', 'RD', 'CO']
SKIN = {'D': [(1, 'D')], 'I': [(1, 'I-K'), (12, 'pent-pyr'), (30, 'AXE'), (20, 'CLEO')],
        'C': [(1, 'cube-phi'), (6, 'roof')], 'T': [(1, 'T-sk'), (4, 'ct-phi'), (6, 'roof')],
        'O': [(1, 'O-sk'), (8, 'octant'), (6, 'roof')], 'CO': [(1, 'CO-sk'), (8, 'ct-phi/2'), (6, 'roof')],
        'RD': [(1, 'cube-phi'), (6, 'pyr-RD')]}
SOLID_PIECE = {'D': 'D', 'I': 'I-K', 'C': 'cube-phi', 'T': 'T-sk', 'O': 'O-sk', 'CO': 'CO-sk', 'RD': 'RDcell'}
allzero, needs = True, True
for r in range(1, 8):
    for mix in itertools.combinations(SOL, r):
        n = len(mix); per = 2 * n; layers = 3
        mid = lambda k: k == 1
        kind = lambda i, j, k: mix[(i + 2 * j) % n] if (mid(k) and (i + j + k) % 2 == 0) else None
        cubes_edge = 'C' in mix
        cnt = {}
        def put(k, name):
            cnt[name] = cnt.get(name, 0) + k
        solids = {}
        for i, j, k in itertools.product(range(per), range(per), range(layers)):
            kd = kind(i, j, k)
            if kd:
                for kk, nm in SKIN[kd]:
                    put(kk, nm)
                solids[kd] = solids.get(kd, 0) + 1
                continue
            if mid(k):
                put(1, 'cube-phi')
                for a, sg in [(0, 1), (0, -1), (1, 1), (1, -1), (2, 1), (2, -1)]:
                    d = [0, 0, 0]; d[a] = sg; nb = ((i + d[0]) % per, (j + d[1]) % per, k + d[2])
                    kn = kind(*nb)
                    if kn:
                        put(-1, 'pyr-RD' if kn == 'RD' else 'roof')
                    elif not mid(nb[2]) and not cubes_edge:
                        put(-1, 'roof')
            else:
                sg = 1 if k == 0 else -1; kn = kind(i, j, k + sg)
                if kn == 'RD': put(1, 'cube-phi'); put(-1, 'pyr-RD')
                elif kn: put(1, 'cube-phi'); put(-1, 'roof')
                elif cubes_edge: put(1, 'cube-phi')
                else: put(1, 'cube-phi'); put(1, 'roof')
        full = comb(*[(v, nm) for nm, v in cnt.items()])
        plat = comb(*[(v, SOLID_PIECE[s]) for s, v in solids.items()])
        zf = dvec_is_zero(full); allzero &= zf
        hasDI = ('D' in mix) or ('I' in mix)
        pz = dvec_is_zero({q: v for q, v in plat.items() if q in ('A', 'B')})
        needs &= (pz != hasDI) or not hasDI
        if r <= 1 or r == 7 or not zf:
            say(f"UNIT #106 one world, mix {'+'.join(mix)}: per block {per}x{per}x3 cells: with bridges "
                f"{'0' if zf else full}; solids alone " + (', '.join(f'L_{q} = {sp.sstr(v)}' for q, v in plat.items() if not is_zero(v)) or '0'))
say(f'#106 one world: all 127 mixes, Dehn sum per block zero with the bridges: {allzero}; '
    f'solids alone have a nonzero A/B part exactly when D or I is in the mix: {needs}')
CTRL.append(('#106 all 127 blocks zero', allzero)); CTRL.append(('#106 solids alone: A/B part nonzero iff D or I', needs))
CTRL += [(u[0], u[1]) for u in U]
json.dump({'table': {k: {n: str(v) for n, v in d.items()} for k, d in TAB.items()},
           'desc': {k: v[1] for k, v in PIECES.items()}, 'new_angles': NEWLOG, 'controls': CTRL, 'units': U},
          open(os.path.join(RES, 'dehn-table.json'), 'w'), indent=1)
say('FINAL ok' if all(c[1] for c in CTRL) else 'FINAL FAIL: ' + str([c[0] for c in CTRL if not c[1]]))
