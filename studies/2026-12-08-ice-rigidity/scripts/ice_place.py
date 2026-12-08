# DICTO · dictospheres.com — Gap A (DICTO 8 Dec 2026, "1 and 3 go ahead"): rigidity of the four keyed oxygen cells of #131.
# With Claude (Anthropic). Exact (Fractions; u-coordinates of exact_ice.py, metric G = diag(1, 3, 2/3), real point = S u).
# PLACEMENT: a copy of cell B (any of the four types) put on a face f of cell A (at the origin, any type) so that a face g of B covers
# f exactly, B on the far side: for every pair (f, g) with the same number of corners and every matching of corners (rotations and
# reversals), the unique G-isometry L (proper or improper) with L(g_i) + T = f_pi(i) for all corners, if it exists (as #133 exact_key.py).
# REAL: there is a stacking (layers around A free, A's own type fixed) in which the placed KEYED copy of B is exactly the keyed true cell
# of the atom across f: same corners, same type, same marks on every face (so the cell's axis and bond sides agree, not only its corners).
# GEO: same corner set as that true cell (marks ignored).
# Faces: H = across the vertical bond (horizontal; a nine-gon if the cell's own letter is h, a bare hexagon if c); S = slanted hexagon
# (across a sideways bond); T = triangle (no bond). The published key (#131 §5): S carries bumps (own letter) on the two corners away from
# the vertical bond, sockets (neighbour letter) on the two toward it, two level corners bare; a bump meets a socket of the same letter,
# bare meets bare; the bare horizontal hexagon meets only a bare hexagon (so only another H); nine-gons only nine-gons; T unmarked.
# Key K0 = published key. Extra marks tested (only to close what K0 leaves; reported, not part of #131):
#   HE  horizontal edge mark: on the bare horizontal hexagon (c cells), mark the three edges it shares with slanted hexagons (the other
#       three border triangles); a marked edge meets an unmarked edge (HEs: marked meets marked, the opposite rule, as control).
#   (A corner mark cannot do this job: the cell's three-fold axis and vertical mirrors carry every corner of this hexagon to every
#   other, so any corner rule respecting the cell's symmetry marks all six corners or none; reported below.)
# Outputs: census by face class pair (placements / admitted by K0 / real / admitted but not real), every admitted-not-real placement
# listed by (A type, B type, face class, matching), and the same for K0 + HE.
# Controls (must PASS): every true face contact of A (all windows) is a real placement; K0 admits every real placement (the key never
# rejects a true contact); untilted for every real placement. Controls (must FAIL): shape alone (no key) faithful on bond faces;
# K0 + HEs (marked edge meets marked edge) still realises every real contact; the corner set {corners of the bare hexagon on a
# slanted hexagon} is a proper subset (it is all six).
import itertools, sys, os
from fractions import Fraction as Fr
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../2026-12-07-ice-heptahedra/scripts'))
from exact_ice import exact_cell, hl, POS, A1, A2

Gm = ((Fr(1), 0, 0), (0, Fr(3), 0), (0, 0, Fr(2, 3)))
Gi = ((Fr(1), 0, 0), (0, Fr(1, 3), 0), (0, 0, Fr(3, 2)))
EZ = (Fr(0), Fr(0), Fr(1))
def add(p, q): return tuple(a + b for a, b in zip(p, q))
def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def mul(c, p): return tuple(c * a for a in p)
def gdot(p, q): return sum(p[i] * Gm[i][i] * q[i] for i in range(3))
def cross(p, q): return (p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0])
def mv(M, p): return tuple(sum(M[i][j] * p[j] for j in range(3)) for i in range(3))
def mm(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def tr(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))
def det(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
                    + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def inv(M):
    d = det(M); assert d != 0
    C = [[(M[(j + 1) % 3][(i + 1) % 3] * M[(j + 2) % 3][(i + 2) % 3] - M[(j + 1) % 3][(i + 2) % 3] * M[(j + 2) % 3][(i + 1) % 3]) / d
          for j in range(3)] for i in range(3)]
    return tuple(tuple(r) for r in C)
def cols(a, b, c): return tuple(tuple((a, b, c)[j][i] for j in range(3)) for i in range(3))

def ctype(word, j, k): return hl(word, j) + hl(word, j + 1 if k else j - 1)

def keyed(C, k, t):
    """Keyed faces of an exact cell C (corners relative to its atom) of an atom with k (0 lower, 1 upper) and type t.
    Returns list of dicts: cls (H9/Hc/S/T), corners (cyclic), marks (per corner: (role, letter)), hedge (per edge i -> i+1 bool, Hc only)."""
    out = []
    for q, f in C['faces'].items():
        v = C['nbr'][q]; pts = [C['corners'][a] for a in f]; n = len(f)
        horiz = v[0] == 0 and v[1] == 0 and abs(v[2]) == Fr(3, 4)        # across the vertical bond
        if horiz:
            cls = 'H9' if n == 9 else 'Hc'; assert n in (6, 9) and (n == 9) == (t[0] == 'h')
        elif n == 6: cls = 'S'
        else:
            cls = 'T'; assert n == 3, n
        d = {'cls': cls, 'f': pts, 'v': v}
        if cls == 'S':
            zc = sum(p[2] for p in pts) / 6; mk = []
            for p in pts:
                if p[2] == zc: mk.append(('bare', None)); continue
                above = p[2] > zc; bump = above if k == 1 else not above
                mk.append(('bump', t[0]) if bump else ('sock', t[1]))
            d['marks'] = mk
        out.append(d)
    # horizontal dot: corners of the bare horizontal hexagon that also lie on a slanted hexagon
    Scorners = {p for d in out if d['cls'] == 'S' for p in d['f']}
    for d in out:
        if d['cls'] == 'Hc':
            d['hdot'] = [p in Scorners for p in d['f']]
            Sfaces = [set(e['f']) for e in out if e['cls'] == 'S']
            d['hedge'] = [any({d['f'][i], d['f'][(i + 1) % 6]} <= F for F in Sfaces) for i in range(6)]
    return out

def signature(faces, T=(Fr(0),) * 3, L=None):
    """Keyed polyhedron as a set: for each face, (class, frozenset of (corner, mark)). Corners mapped by L then +T."""
    I = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    L = L or I; s = set()
    for d in faces:
        mk = d.get('marks') or [None] * len(d['f'])          # real/true compared with the published marks only
        s.add((d['cls'], frozenset((add(mv(L, p), T), m) for p, m in zip(d['f'], mk))))
    return frozenset(s)

# ---- prototypes: upper atom of layer index 3, word[3] = A, word[4] = B (exact_census.py convention) ----
PW = {'cc': 'BCABCAB', 'hh': 'BABABAB', 'hc': 'CABABCA', 'ch': 'ABCABAB'}
PR = {}
for t, w in PW.items():
    assert ctype(w, 3, 1) == t, (t, w)
    C = exact_cell(w, 3, 1); assert C['cert'] and C['inside'] and C['euler']
    PR[t] = {'C': C, 'faces': keyed(C, 1, t)}
print('prototypes (upper atom, vertical bond down):', {t: (len(p['C']['corners']), sorted(len(d['f']) for d in p['faces'])) for t, p in PR.items()})

# ---- true neighbours of A over all windows ----
# A = upper atom of layer index 5 of an 11-letter word; word[5] = A, word[6] = B; A's type fixes word[4], word[7]. Neighbour atoms lie in
# layers 4..6 (checked), whose exact cells use word[1..9]; free letters word[1..3], word[8..9].
cache = {}
def true_cell(word, j, k):
    key = (word[j - 3:j + 4], k)
    if key not in cache:
        sub7 = word[j - 3:j + 4]; C = exact_cell(sub7, 3, k); assert C['cert'] and C['inside'] and C['euler']
        cache[key] = (C, keyed(C, k, ctype(sub7, 3, k)), ctype(sub7, 3, k))
    return cache[key]
def windows(t):
    own, nxt = t
    w4 = 'B' if own == 'h' else 'C'; w7 = 'A' if nxt == 'h' else 'C'
    out = []
    for f1 in itertools.product('ABC', repeat=3):
        for f2 in itertools.product('ABC', repeat=2):
            core = ''.join(f1) + w4 + 'AB' + w7 + ''.join(f2)                    # word[1..9]
            if not all(core[i] != core[i + 1] for i in range(8)): continue
            w = ('A' if core[0] != 'A' else 'B') + core + ('A' if core[-1] != 'A' else 'B')
            out.append(w)
    return out
TRUE = {}; NTRUE = 0; layers_seen = set()
for t in PR:
    sigs = {}
    for w in windows(t):
        assert ctype(w, 5, 1) == t
        CA = exact_cell(w, 5, 1); X = CA['X']
        assert signature(keyed(CA, 1, t)) == signature(PR[t]['faces'])           # A is the prototype in every window
        for q, f in CA['faces'].items():
            Y = add(X, CA['nbr'][q])
            j = int(Y[2]) if Y[2].denominator == 1 else int(Y[2] - Fr(3, 4)); k = 0 if Y[2].denominator == 1 else 1
            assert Fr(j) + (Fr(3, 4) if k else 0) == Y[2]; layers_seen.add(j)
            C, faces, tb = true_cell(w, j, k)
            sh = sub(Y, X)                                                         # neighbour atom relative to A's atom
            sig = signature(faces, sh)
            sigs.setdefault(sig, (tb, len(f), q)); NTRUE += 1
    TRUE[t] = sigs
print(f'true face contacts checked {NTRUE} over all windows; neighbour layers {sorted(layers_seen)} (A in layer 5); '
      f'distinct true keyed neighbours per A type: { {t: len(s) for t, s in TRUE.items()} }; exact cells computed {len(cache)}')
GEO = {t: {frozenset(c for _, fs in sig for c, _ in fs) for sig in s} for t, s in TRUE.items()}

# ---- placements ----
def placements(ta, tb):
    FA, FB = PR[ta]['faces'], PR[tb]['faces']; out = []
    for ia, fa in enumerate(FA):
        for ib, fb in enumerate(FB):
            f, h = fa['f'], fb['f']; k = len(f)
            if len(h) != k: continue
            for r in range(k):
                for rev in (False, True):
                    pi = [((r - i) % k) if rev else ((r + i) % k) for i in range(k)]
                    if any(gdot(sub(h[i], h[j]), sub(h[i], h[j])) != gdot(sub(f[pi[i]], f[pi[j]]), sub(f[pi[i]], f[pi[j]]))
                           for i in range(k) for j in range(i + 1, k)): continue
                    e1g, e2g = sub(h[1], h[0]), sub(h[2], h[0]); e1f, e2f = sub(f[pi[1]], f[pi[0]]), sub(f[pi[2]], f[pi[0]])
                    ng, nf = mv(Gi, cross(e1g, e2g)), mv(Gi, cross(e1f, e2f))
                    for eps in (1, -1):
                        L = mm(cols(e1f, e2f, mul(eps, nf)), inv(cols(e1g, e2g, ng)))
                        if mm(tr(L), mm(Gm, L)) != Gm: continue
                        T = sub(f[pi[0]], mv(L, h[0]))
                        if not all(add(mv(L, h[i]), T) == f[pi[i]] for i in range(k)): continue
                        if not (gdot(mul(-1, f[0]), nf) * gdot(sub(T, f[0]), nf) < 0): continue     # far side
                        out.append({'ta': ta, 'tb': tb, 'ia': ia, 'ib': ib, 'fa': fa, 'fb': fb, 'pi': pi, 'L': L, 'T': T,
                                    'proper': det(L) > 0})
    return out

def fits(p, key):
    fa, fb, pi = p['fa'], p['fb'], p['pi']
    if key == 'none': return True
    ca, cb = fa['cls'], fb['cls']
    if ca == 'Hc' or cb == 'Hc':
        if ca != cb: return False
        if 'HE' in key.split('+') or 'HEs' in key.split('+'):
            want_opp = 'HE' in key.split('+')
            for i in range(6):                     # B's edge (i, i+1) lies on A's edge (pi[i], pi[i+1])
                a0, a1 = pi[i], pi[(i + 1) % 6]
                ea = fa['hedge'][a0] if (a1 - a0) % 6 == 1 else fa['hedge'][a1]
                eb = fb['hedge'][i]
                if want_opp and ea == eb: return False
                if not want_opp and ea != eb: return False
        return True
    if ca == 'S' or cb == 'S':
        if ca != cb: return False
        for i in range(6):
            (r1, l1), (r2, l2) = fa['marks'][pi[i]], fb['marks'][i]
            if not ((r1 == r2 == 'bare') or ({r1, r2} == {'bump', 'sock'} and l1 == l2)): return False
        return True
    return True                                   # nine-gon with nine-gon, triangle with triangle: no marks

ALL = []
for ta in PR:
    for tb in PR: ALL += placements(ta, tb)
for p in ALL:
    sig = signature(PR[p['tb']]['faces'], p['T'], p['L'])
    p['real'] = sig in TRUE[p['ta']]
    p['geo'] = frozenset(c for _, fs in sig for c, _ in fs) in GEO[p['ta']]
    p['tilted'] = mv(p['L'], EZ) not in (EZ, mul(-1, EZ))
    p['k0'] = fits(p, 'K0')
# completeness: every true keyed neighbour is some real placement
comp = all(any(p['ta'] == t and p['real'] and signature(PR[p['tb']]['faces'], p['T'], p['L']) == s for p in ALL)
           for t in TRUE for s in TRUE[t])
print(f'placements {len(ALL)} (proper {sum(p["proper"] for p in ALL)}); real {sum(p["real"] for p in ALL)}; '
      f'every true contact a real placement: {comp}')
cls_of = lambda p: p['fa']['cls'] + '|' + p['fb']['cls']
print('face classes: placements / admitted by K0 / real / admitted not real (tilted among them) / same corners as a true cell but not real')
tab = {}
for p in ALL:
    a = tab.setdefault(cls_of(p), [0, 0, 0, 0, 0, 0]); a[0] += 1; a[1] += p['k0']; a[2] += p['real']
    a[3] += p['k0'] and not p['real']; a[4] += p['k0'] and not p['real'] and p['tilted']; a[5] += p['geo'] and not p['real']
for k_, v in sorted(tab.items()): print(f'   {k_}: {v[0]} / {v[1]} / {v[2]} / {v[3]} ({v[4]}) / {v[5]}')
k0_keeps_real = all(p['k0'] for p in ALL if p['real'])
real_untilted = all(not p['tilted'] for p in ALL if p['real'])
print(f'K0 admits every real placement: {k0_keeps_real}; every real placement untilted: {real_untilted}')
BOND = ('H9', 'Hc', 'S')
def report(key):
    bad = [p for p in ALL if fits(p, key) and not p['real'] and p['fa']['cls'] in BOND]
    realised = {(p['ta'], signature(PR[p['tb']]['faces'], p['T'], p['L'])) for p in ALL if p['real'] and fits(p, key)}
    allreal = {(t, s) for t in TRUE for s in TRUE[t]}
    by = {}
    for p in bad: by.setdefault((p['ta'], p['tb'], cls_of(p)), []).append(p)
    print(f'key {key}: bond-face placements admitted but not real: {len(bad)} (proper {sum(p["proper"] for p in bad)}, tilted '
          f'{sum(p["tilted"] for p in bad)}, same corners as a true cell {sum(p["geo"] for p in bad)}); every true contact still realised: '
          f'{realised == allreal}')
    for (a, b, c), lst in sorted(by.items()):
        ex = lst[0]
        print(f'     {a} on {b} across {c}: {len(lst)}; e.g. face {ex["ia"]} of {a} <- face {ex["ib"]} of {b}, matching {ex["pi"]}, '
              f'{"proper" if ex["proper"] else "improper"}, L e_z = {tuple(str(x) for x in mv(ex["L"], EZ))}')
    return bad, realised == allreal
print('--- the published key K0 ---'); badK0, _ = report('K0')
alldots = all(all(d['hdot']) and sum(d['hedge']) == 3 for p in PR.values() for d in p['faces'] if d['cls'] == 'Hc')
print('every corner of every bare horizontal hexagon lies on a slanted hexagon (no corner mark possible); 3 of its 6 edges border slanted hexagons:', alldots)
print('--- K0 + HE (marked edge meets unmarked edge) ---'); badHE, realHE = report('K0+HE')
print('--- control K0 + HEs (marked meets marked) ---'); badHEs, realHEs = report('K0+HEs')
print('--- control: shape only ---'); badN, _ = report('none')
# triangles: reported, not used by the rigidity argument
tri_bad = [p for p in ALL if p['fa']['cls'] == 'T' and not p['real']]
print(f'triangle placements not real (no key on triangles; the argument does not use triangle contacts): {len(tri_bad)} of '
      f'{sum(p["fa"]["cls"] == "T" for p in ALL)}')
ok = comp and k0_keeps_real and real_untilted and len(badN) > 0 and not realHEs and NTRUE > 0 and alldots
ok &= len(badHE) == 0 and realHE and len(badK0) == 24    # outcome as found: K0 leaves 24 (the 60-degree turns), K0 + HE faithful
print('OUTCOME: K0 faithful on bond faces' if not badK0 else f'OUTCOME: K0 NOT faithful on bond faces ({len(badK0)} admitted not real)',
      '| K0+HE faithful on bond faces:', (len(badHE) == 0 and realHE))
print('FINAL ok' if ok else 'FINAL FAIL')
