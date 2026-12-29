"""Cap-height family of the double bee-cell (29 Dec 2026). Purpose: decide, exactly, whether Goldberg's double bee-cell 12-VI
(trapezo-rhombic dodecahedron, our member = the Voronoi cell of ideal hcp, Part IV P4Bee) fills space for other cap heights, and
whether the Part VI pieces 10-XV, 10-XVI, 10-XVII (halves of 12-VI) and 10-XII, 10-XIV (halves of 12-VI-0) persist.
Parameter c = cap height : long lateral edge (apex above the tops of the long lateral edges, over the long lateral edge); both are
parallel to the axis, so c is a parallel-projection (affine) invariant. Ours: c = 1/4.
Construction: Part IV coordinates (axis (1,1,1), s = x + y + z), the hcp point set of P4Bee (lattice (1,-1,0), (0,1,-1),
(4/3,4/3,4/3) and its translate by t = (1/3,1/3,4/3)), under the metric G_mu = I + mu J (J = all-ones): this is hcp stretched along
its axis by k = sqrt(1 + 3 mu). Claim (proved by hand in the README, checked here at every listed c): the Voronoi cell of 0 under
G_mu is the intersection of its 12 neighbour half-spaces, a double bee-cell with c = 1 / (4 (1 + 3 mu)); (12)0-68 for 0 < c < 1/2,
the reduced cell 66-92 (= 12-VI-0) at c = 1/2; for c > 1/2 the directly-above neighbour cuts a new face. A Voronoi cell of a
point set whose isometry group is transitive fills space, so every member fills space (and every affine image of it).
Then: halves by every plane through a 2-fold axis (all critical planes, through each corner, and one plane between each two),
and by the horizontal and vertical mirrors, at each c; the types found, and the corners the planes of 10-XV / 10-XVII pass through.
Exact (Fractions). Run on the compute host: cd ~/scratch/dsweep/studies/2026-12-23-goldberg-part6-decahedra/scripts &&
python3 (geometry env) <atlas>/scripts/capfam_theory.py [c ...]. With Claude (Anthropic)."""
import sys, os, itertools, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "2026-12-23-goldberg-part6-decahedra", "scripts"))
from fractions import Fraction as Fr
from collections import Counter, defaultdict
from exact_cuts import dot, cr, sub, polytope, faces, signature, volume, piece

def G(mu): return [[Fr(int(i == j)) + mu for j in range(3)] for i in range(3)]
def gv(Gm, q): return tuple(sum(Gm[i][j] * q[j] for j in range(3)) for i in range(3))
L1, L2, L3 = (Fr(1), Fr(-1), Fr(0)), (Fr(0), Fr(1), Fr(-1)), (Fr(4, 3),) * 3
T = (Fr(1, 3), Fr(1, 3), Fr(4, 3))
def hcp(R=3):
    out = []
    for a, b, k in itertools.product(range(-R, R + 1), repeat=3):
        p = tuple(a * L1[i] + b * L2[i] + k * L3[i] for i in range(3))
        out += [p, tuple(p[i] + T[i] for i in range(3))]
    return [q for q in set(out) if any(q)]
NB = [q for q in hcp(1) if sum(x * x for x in q) == 2]          # the 12 neighbours of P4Bee (|q|^2 = 2 in the ideal frame)
assert len(NB) == 12
def cell(c):
    mu = (1 / (4 * Fr(c)) - 1) / 3; Gm = G(mu)
    H = [(gv(Gm, q), dot(q, gv(Gm, q)) / 2) for q in NB]
    V, F = piece(H); return V, F, H, Gm
def s(p): return sum(p)
def cap_ratio(V):
    """c read off the corners: apex height above the long-edge tops, over the long-edge length (s units; both along the axis)"""
    hs = sorted({s(v) for v in V}, reverse=True)
    apex = hs[0]; tops = hs[1:]
    # long edges: corners whose s value occurs also as -s at the same footprint point (vertical edge); long top = largest such
    foot = defaultdict(list)
    for v in V: foot[tuple(v[i] - s(v) / 3 for i in range(3))].append(s(v))
    foot = {k: z for k, z in foot.items() if any(k)}          # leave out the axis (the two apexes)
    lat = sorted([max(z) - min(z) for z in foot.values() if len(z) == 2])
    longtop = max(max(z) for z in foot.values() if len(z) == 2 and max(z) - min(z) == lat[-1])
    return (apex - longtop) / lat[-1], lat

def redundant(c, V, Gm):
    """every hcp point within the box: its bisector half-space contains every corner (so it cuts no face)"""
    for q in hcp(3):
        if q in NB: continue
        b = dot(q, gv(Gm, q)) / 2; n = gv(Gm, q)
        if any(dot(n, v) > b for v in V): return False, q
    return True, None

def halves(V0, F0, H0, axis_pts):
    """halves of the cell by every critical plane through the line (centre 0, direction a), and one plane between each two"""
    a = axis_pts; ref = None
    # normals of the planes containing the axis: n = a x v ; parametrise by angle in the plane perpendicular to a (affine is fine:
    # use any basis of the normals perpendicular to a)
    e1 = next(cr(a, w) for w in [(1, 0, 0), (0, 1, 0), (0, 0, 1)] if any(cr(a, w)))
    e2 = cr(a, e1)
    ang = lambda n: math.atan2(float(dot(n, e2)), float(dot(n, e1))) % math.pi
    crit = {}
    for v in V0:
        n = cr(a, v)
        if not any(n): continue
        g = max(abs(x) for x in n); n = tuple(x / g for x in n)
        crit.setdefault(round(ang(n), 12), (n, v))
    keys = sorted(crit)
    out = []
    for i, k in enumerate(keys):
        n, v = crit[k]; out.append(('through', n, v))
        n2 = crit[keys[(i + 1) % len(keys)]][0]
        # a normal strictly between: n + n2 with the sign chosen so that its angle lies between
        for sg in (1, -1):
            m = tuple(n[j] + sg * n2[j] for j in range(3))
            if any(m):
                t = ang(m); k2 = keys[(i + 1) % len(keys)]
                lo, hi = k, (k2 if k2 > k else k2 + math.pi)
                if lo < t < hi or lo < t + math.pi < hi: out.append(('between', m, None)); break
    res = []
    for kind, n, v in out:
        Vh, Fh = piece(H0 + [(n, Fr(0))]); sg = signature(Vh, Fh)
        res.append((kind, n, v, sg, volume(Vh, Fh)))
    return res

AX2 = [(-2, 1, 1), (1, -2, 1), (1, 1, -2)]
WANT = {'20 1072-48': '10-XV', '21 1090-3(10)': '10-XVI', '20 1153-48': '10-XVII', '19 1054-56': '10-XIV', '18 1036-64': '10-XII',
        '20 10144-48': '10-XXIII', '16 1052-28': '8-VIII'}
if __name__ == '__main__':
    cs = [Fr(x) for x in sys.argv[1:]] or [Fr(1, 20), Fr(1, 8), Fr(1, 5), Fr(1, 4), Fr(2, 7), Fr(3, 10), Fr(2, 5), Fr(9, 20), Fr(1, 2), Fr(11, 20)]
    ok = True
    for c in cs:
        V, F, H, Gm = cell(c); sig = signature(V, F); vol = volume(V, F)
        red, q = redundant(c, V, Gm)
        cr_, lat = cap_ratio(V) if c <= Fr(1, 2) else (None, None)
        print(f'== c = {c}: 12-plane cell {len(V)} corners, F{sig[0]} E{sig[1]} {sig[2]}, volume {vol}; other hcp bisectors redundant: {red}'
              f'{"" if red else f" (cut by {q})"}; c read off the corners: {cr_}; lateral edge lengths (s units) {sorted(set(lat or []))}')
        if c > Fr(1, 2):
            print('   (beyond 1/2: expected NOT redundant; the point straight above cuts a face)'); ok &= not red; continue
        ok &= red and cr_ == c and sig == ((12, 24, '(12)0-68') if c < Fr(1, 2) else (12, 21, '66-92'))
        # mirrors: horizontal s = 0 and vertical (normal (1,-1,0))
        for nm, n in (('horizontal mirror', (1, 1, 1)), ('vertical mirror', (1, -1, 0))):
            Vh, Fh = piece(H + [(n, Fr(0))]); sg = signature(Vh, Fh)
            k = f'{sg[1]} {sg[2]}'
            print(f'   {nm}: F{sg[0]} {k} {WANT.get(k, "")} share {volume(Vh, Fh) / vol}')
        cnt = Counter(); hits = defaultdict(list)
        for a in AX2:
            for kind, n, v, sg, vh in halves(V, F, H, a):
                k = f'{sg[1]} {sg[2]}'; cnt[(sg[0], k, kind)] += 1
                ok &= vh * 2 == vol
                if k in WANT: hits[WANT[k]].append((kind, a, tuple(str(x) for x in n), tuple(str(x) for x in v) if v else None))
        print('   planes through a 2-fold axis (3 axes): ' + '; '.join(f'F{f} {k} [{kd}] x{m}' for (f, k, kd), m in sorted(cnt.items())))
        for nm, L in sorted(hits.items()):
            print(f'   {nm}: {len(L)} planes, e.g. {L[0][0]} axis {L[0][1]} normal {L[0][2]} corner {L[0][3]}')
    print('FINAL ok' if ok else 'FINAL FAIL')
