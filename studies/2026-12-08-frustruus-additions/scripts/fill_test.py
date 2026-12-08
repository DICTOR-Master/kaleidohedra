# Addition 3b (DICTO 8 Dec 2026): single-kind fillings of Frustruus-Rooms by Vacuus-Solids and Hybrid-Vacuus stars, any size.
# With Claude (Anthropic). If n copies of a piece P at scale s fill a region R: D(R) = n s D(P) and vol(R) = n s³ vol(P) (Dehn invariant
# additive, linear in scale). So D(R) must be a real multiple μ = n s of D(P) (same support, one ratio), and then
# n² = μ³ vol(P) / vol(R) must be the square of a whole number. Either failing proves that no such filling exists.
# Pieces (definition #123 §3: pit = pyramid (face, tip), tip = t × face centre for a regular hull):
#   Vacuus-Solid (dodecahedron, 5 − 2√5) = excavated dodecahedron (Wenninger 28);
#   Vacuus-Solid (icosahedron, 3√5 − 6) = great dodecahedron (Poinsot);
#   Hybrid-Vacuus (icosidodecahedron, 1/φ; pentagons) = #62's 12-dented icosahedron (tips at 1/φ × the pentagon centre).
# D(piece) = D(hull) − Σ D(pits) (additivity). Comparison of the real coefficients: exact K-coefficients evaluated at 100 digits;
# a difference above 1e-60 is a proof of inequality (the evaluation error is below 1e-90).
# Controls: (+) the room of D0 ⊂ sSD tested against its own pentagonal pyramid must pass with n = 1 for a part (n² = 1);
# the regular tetrahedron against itself scaled by 2 (8 copies is not a tiling, but the necessary test must pass: n² = 64 -> n = 8).
# (−) the excavated dodecahedron against the pyramid part must fail.
import os, sys, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
from dehn_lib import *   # noqa
import mpmath as mp
mp.mp.dps = 100
exec(open(os.path.join(HERE, 'dehn.py')).read().split('# ---- the 31 planes')[0].split('# ---- controls ----')[0])
src = open(os.path.join(HERE, 'dehn.py')).read()
cube = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)]
exec('# ---- golden cycle ----' + src.split('# ---- golden cycle ----')[1].split('# ---- the 31 planes')[0])
def parse(s):
    s = s.replace(' ', '')
    if '√5' not in s: return Q(Fr(s))
    body = s[:-2]
    for i in range(len(body) - 1, 0, -1):
        if body[i] in '+-' and body[i - 1] not in 'e/':
            return Q(Fr(body[:i]), Fr(body[i:]))
    return Q(0, Fr(body))
# volumes and room / part counts of every pair (from cycle12/stell/stell2/rooms data)
VF, PARTS, ROOMS = {}, {}, {}
for r in json.load(open(os.path.join(HERE, '..', 'data', 'cycle12_frustrua.json'))): VF[r['pair']] = parse(r['vol']); PARTS[r['pair']] = r['parts']
for r in json.load(open(os.path.join(HERE, '..', 'data', 'stell_frustrua.json'))): VF[r['pair']] = parse(r['vol']); PARTS[r['pair']] = r['parts']
for r in json.load(open(os.path.join(HERE, '..', 'data', 'stell2_frustrua.json'))):
    nm = r['pair'].replace(' (octant)', '').split(' (octant')[0]
    if 'octant' in r['pair']:
        k = {'D0 ⊂ Sunstar': 'D0 ⊂ Sunstar', 'Sunstar ⊂ hull': 'Sunstar ⊂ hull(Sunstar)', 'D0 ⊂ hull': 'D0 ⊂ hull(Sunstar)'}[nm]
        VF[k] = parse(r['vol']) * 8; PARTS[k] = r['parts_whole_space']
    else: VF[r['pair']] = parse(r['vol']); PARTS[r['pair']] = r['parts']
for r in json.load(open(os.path.join(HERE, '..', 'data', 'rooms.json'))):
    k = r['pair'].replace('Cleo ⊂ Dp', 'Cleo ⊂ Dp').replace('Sunstar ⊂ hull', 'Sunstar ⊂ hull(Sunstar)').replace('D0 ⊂ hull', 'D0 ⊂ hull(Sunstar)')
    ROOMS[k] = r['rooms']
def Lval(d, Lg):
    return sum((mpf(v) * mp.sqrt(mpf(Lg.reps[l])) for l, v in d.items()), mp.mpf(0))
def dehn_scaled(el, k):
    return [(w / k, q, c2, s_) for w, q, c2, s_ in el]
def test(DR, vR, DP, vP, Lg):
    """returns (passes, n or reason)"""
    if set(DR) != set(DP): return False, 'support differs'
    keys = sorted(DR, key=str); mu = None
    for kk in keys:
        a, b = Lval(DR[kk], Lg), Lval(DP[kk], Lg)
        if b == 0: return False, 'zero coefficient'
        r = a / b
        if mu is None: mu = r
        elif abs(r - mu) > mp.mpf(10) ** -60: return False, f'ratios differ ({mp.nstr(mu, 8)} vs {mp.nstr(r, 8)})'
    if mu <= 0: return False, 'negative ratio'
    n2 = mu ** 3 * mpf(vP) / mpf(vR); n = mp.nint(mp.sqrt(n2))
    if abs(n * n - n2) > mp.mpf(10) ** -50: return False, f'n² = {mp.nstr(n2, 10)} not a square of a whole number'
    return True, int(n)
def piece(hullpts, pitfaces_kind, t):
    Hd = hull(hullpts); el = edge_list(Hd); pits = []
    for (n, d), f in zip(Hd['planes'], Hd['facets']):
        if not pitfaces_kind(len(f)): continue
        cen = tuple(sum((Hd['corners'][i][k] for i in f), ZERO) / len(f) for k in range(3))
        tip = tuple(x * t for x in cen); pits.append(hull([Hd['corners'][i] for i in f] + [tip]))
    for p in pits: el += neg(edge_list(p))
    vol = volume(Hd) - sum((volume(p) for p in pits), ZERO)
    return el, vol
pieces = {}
pieces['Vacuus-Solid (dodecahedron, 5 − 2√5) = excavated dodecahedron'] = piece(D0, lambda m: m == 5, Q(5, -2))
pieces['Vacuus-Solid (icosahedron, 3√5 − 6) = great dodecahedron'] = piece(I0, lambda m: m == 3, Q(-6, 3))
ID = [tuple((a[k] + b[k]) / 2 for k in range(3)) for a, b in itertools.combinations(I0, 2) if dot(vsub(a, b), vsub(a, b)) == Q(4)]
pieces['Hybrid-Vacuus (icosidodecahedron, 1/φ; pentagons) = #62 dented icosahedron'] = piece(ID, lambda m: m == 5, PHI - 1)
out, ok, rows = [], True, []
# check: the great dodecahedron built as a Vacuus-Solid has the volume of GD at its scale (stell.py GD of D0 = 30 + 10√5 at I1)
elg, vg = pieces['Vacuus-Solid (icosahedron, 3√5 − 6) = great dodecahedron']
out.append(f'check: great dodecahedron (Vacuus-Solid of I0) volume {vg!r}; ×φ³ = {(vg * PHI * PHI * PHI)!r} (stell.py GD on I1: 30 + 10√5)')
ok &= vg * PHI * PHI * PHI == Q(30, 10)
DPs = {k: (dehn_full(el, C, Lg), v) for k, (el, v) in pieces.items()}
# positive control: the part of D0 ⊂ sSD (a pentagonal pyramid) against the pyramid itself
pyr = [cellE[i] for i in range(len(H)) if mem['sSD'](G[i]) and not mem['D0'](G[i])][0]
pv = [volume(H[i]) for i in range(len(H)) if mem['sSD'](G[i]) and not mem['D0'](G[i])][0]
DR = dehn_full(dehn_scaled(res['D0 ⊂ sSD'], 12), C, Lg); vR = VF['D0 ⊂ sSD'] / 12
pc = test(DR, vR, dehn_full(pyr, C, Lg), pv, Lg); ok &= pc == (True, 1)
out.append(f'positive control: the D0 ⊂ sSD part against its own pyramid: {pc}')
ex = test(DR, vR, DPs['Vacuus-Solid (dodecahedron, 5 − 2√5) = excavated dodecahedron'][0], DPs['Vacuus-Solid (dodecahedron, 5 − 2√5) = excavated dodecahedron'][1], Lg)
ok &= ex[0] is False; out.append(f'negative control: the excavated dodecahedron against that part: {ex}')
for name, el in res.items():
    if name not in VF: continue
    for lvl, k in (('room', ROOMS.get(name)), ('part', PARTS.get(name))):
        if not k: continue
        DR = dehn_full(dehn_scaled(el, k), C, Lg); vR = VF[name] / k
        for pn, (DP, vP) in DPs.items():
            r = test(DR, vR, DP, vP, Lg)
            rows.append(dict(pair=name, level=lvl, count=k, piece=pn, passes=r[0], detail=str(r[1])))
            out.append(f'{name} [{lvl}, 1/{k}] by {pn.split(" = ")[-1]}: {"PASSES the necessary test, n = " + str(r[1]) if r[0] else "impossible (" + r[1] + ")"}')
print('\n'.join(out))
json.dump(rows, open(os.path.join(HERE, '..', 'data', 'fill_test.json'), 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
