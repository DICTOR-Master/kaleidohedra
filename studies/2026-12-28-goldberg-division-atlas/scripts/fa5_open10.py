"""Fable area 5 (29 Dec 2026): the eleven open Part VI symbols against the parents of the Concordance.
(1) Every printed formula of the eleven is looked up in the complete division lists of the truncated octahedron and of 16-I
(Fable area 1: results/division-completeness/dc_list_*.json, all fractions) and in the atlas runs of the other eight parents.
(2) The one hit, 10-VI = 244-56 with 19 edges at 1/6 of 16-I, is rebuilt here from scratch: 16-I cut by the four planes through
the centre and pairs of cube diagonals around a coordinate axis (the cone over a cube face); the six parts are carried onto one
another by symmetries of 16-I; each part is the union of two mirror-image twelfths; formulas by the area-1 engine (dc_lib).
Exact. With Claude (Anthropic)."""
import sys, json, glob, re, itertools
from fractions import Fraction as Fr
from dc_lib import *
OPEN = {'10-I': ('28-161', 16, 'Dirichlet region (Koch 10/8-2)'), '10-III': ('46-72', 17, 'two 7-XIV or 7-XVIII'), '10-IV': ('64-145', 18, 'two opposite-hand 7-XXVII'),
        '10-V': ('64-226', 18, 'two opposite-hand 7-XIV'), '10-VI': ('244-56', 19, 'two opposite-hand 7-XIII'), '10-VII': ('244-137', 19, 'Dirichlet region (Koch 10/11-2)'),
        '10-VIII': ('244-137', 19, 'two opposite-hand 7-XIII'), '10-IX': ('(10)0-48', 20, 'Dirichlet region (Koch 10/12-1)'), '10-X': ('541-3(10)', 21, 'half of 13-I (row impossible; reading 541-2(12), 22 edges)'),
        '10-XXIII': ('10144-48', 20, 'half of the cluster of four 7-XXVII'), '10-XXIV': ('11251-(15)', 23, 'sixth of the 18-faced Loeckenhoff-Hellner filler (row impossible)')}
RES = sys.argv[1] if len(sys.argv) > 1 else '../results'
hits = {k: [] for k in OPEN}
for nm in ('TO', 'P16'):
    L = json.load(open(f'{RES}/division-completeness/dc_list_{nm}.json'))
    txt = json.dumps(L)
    for k, (f, e, _) in OPEN.items():
        for m in re.finditer(re.escape(f), txt): hits[k].append(nm); break
    if nm == 'TO': print('complete list, truncated octahedron: entries', txt.count('"formula"') or len(L))
atl = {}
for fn in sorted(glob.glob(f'{RES}/atlas/*.out')):
    t = open(fn).read(); atl[fn.split('/')[-1][:-4]] = t
    for k, (f, e, _) in OPEN.items():
        if re.search(r'(?<![\d(])' + re.escape(f) + r'(?![\d(])', t): hits[k].append('atlas:' + fn.split('/')[-1][:-4])
alt = '541-2(12)'
for nm in ('TO', 'P16'):
    if alt in json.dumps(json.load(open(f'{RES}/division-completeness/dc_list_{nm}.json'))): hits['10-X'].append(nm + ' (reading 541-2(12))')
print('atlas parents searched:', ', '.join(atl))
for k, (f, e, how) in OPEN.items():
    print(f'  {k:9s} {f:11s} E{e}  Goldberg: {how:62s} -> ' + (', '.join(sorted(set(hits[k]))) if hits[k] else 'in no list'))
# (2) rebuild 1/6 of 16-I
faces, PV, PE = parent('P16'); ok = True
rays = [(-1, -1, -1), (-1, -1, 1), (-1, 1, 1), (-1, 1, -1)]
N, _q = cone_normals(rays); S6 = part(faces, N); sig = signature(S6); v6 = volume6(S6); vP = volume6(faces)
print('1/6 of 16-I, cone over the cube face x = -1:', sig, 'volume share', Fr(v6) / Fr(vP))
ok &= v6 * 6 == vP and '244-56' in str(sig)
# the six images under Td fill 16-I: distinct cones, equal volumes
cones = set()
for g in TD: cones.add(frozenset(act(g, r) for r in rays))
print('images of the cone under the symmetries of 16-I:', len(cones), '(they are the six cube-face cones; 6 x 1/6 = the whole)'); ok &= len(cones) == 6
for name, extra in (('mirror y = z', (0, 1, -1)), ('mirror y = -z', (0, 1, 1))):
    a = part(faces, list(N) + [extra]); b = part(faces, list(N) + [tuple(-x for x in extra)])
    sa, sb_ = signature(a), signature(b); va, vb = volume6(a), volume6(b)
    mir = any(gdet(g) < 0 and all(act(g, r) in rays for r in rays) and act(g, extra) == tuple(-x for x in extra) for g in TD)
    print(f'   halved by the {name}: {sa} and {sb_}; volumes {Fr(va) / Fr(vP)}, {Fr(vb) / Fr(vP)}; the mirror is a symmetry of 16-I: {mir}')
    ok &= va == vb and va * 12 == vP and mir
import pickle; pickle.dump([[tuple(v) for v in f] for f in S6], open('fa5_part6.pkl', 'wb'))
print('FINAL', 'ok' if ok else 'FAIL')
