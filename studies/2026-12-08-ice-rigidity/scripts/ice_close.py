# DICTO · dictospheres.com — Gap A, step 2 (DICTO 8 Dec 2026): can the 24 placements the published key admits but which are not real
# (ice_place.py: the bare horizontal hexagons of two c-cells met turned by 60 degrees) occur in a face-to-face tiling of space?
# With Claude (Anthropic). Exact (Fractions, u-coordinates; overlap is affine-invariant, so the separating-plane test runs in u-coordinates
# with ordinary dot products).
# Argument tested: let A meet B' across A's bare horizontal hexagon in one of the 24 ways. Take an edge e of that hexagon which A shares
# with one of its slanted hexagons S_A. In a tiling, S_A is covered by a whole face of one cell C, by a placement the key admits; on slanted
# hexagons every admitted placement is real (ice_place.py), so C is one of finitely many cells, all listed. Likewise the face of B' at e
# (its slanted hexagon S_B, when e is a marked edge of B' too, or its triangle) is covered by a cell D from B's admitted placements (all of
# them, real or not, for a triangle). The placement is IMPOSSIBLE in a tiling if for some edge e every choice of C and D makes two of
# A, B', C, D overlap (interiors meet); C and D may be the same cell (the edge then has three cells round it).
# Separating plane test (exact): two convex polytopes have disjoint interiors iff some plane separates them; it suffices to try the face
# planes of both and the planes parallel to one edge of each (Gottschalk-Lin-Manocha separating axis theorem).
# Controls (must PASS): the real contacts give no overlap with their true neighbours (a real horizontal contact with its true C, D from a
# stacking: some choice of C and D is overlap-free, for every edge); the overlap test reports overlap for a cell and its own translate by
# a small step, and none for a cell and its true neighbour. Control (must FAIL): with the 24 bad placements replaced by real ones, the
# argument must not report "impossible".
import io, contextlib, itertools, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
with contextlib.redirect_stdout(io.StringIO()): import ice_place as P
from fractions import Fraction as Fr
add, sub, mul, mv, cross = P.add, P.sub, P.mul, P.mv, P.cross
def udot(a, b): return sum(x * y for x, y in zip(a, b))

import numpy as np
from scipy.optimize import linprog

def poly(faces, L=None, T=(Fr(0),) * 3):
    I = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); L = L or I
    F = [[add(mv(L, p), T) for p in d['f']] for d in faces]
    V = sorted({p for f in F for p in f}); E = {}
    for f in F:
        for i in range(len(f)):
            e = sub(f[(i + 1) % len(f)], f[i]); k = next(x for x in e if x != 0); E[tuple(x / k for x in e)] = 1   # one per direction
    ctr = tuple(sum(v[t] for v in V) / len(V) for t in range(3)); H = []
    for f in F:
        n = cross(sub(f[1], f[0]), sub(f[2], f[0])); d = udot(n, f[0])
        if udot(n, ctr) > d: n, d = mul(-1, n), -d                         # outward: interior n.x < d
        H.append((n, d))
    return {'V': V, 'E': list(E), 'H': H}

def overlap(Pa, Pb):
    """Exact: True iff the interiors meet. Certificate either way: a rational point strictly inside both (from an LP, checked exactly),
    or a separating plane (face plane of either, or parallel to an edge of each), checked exactly."""
    H = Pa['H'] + Pb['H']
    A = np.array([[float(x) for x in n] + [float(np.linalg.norm([float(x) for x in n]))] for n, _ in H]); b = np.array([float(d) for _, d in H])
    r = linprog([0, 0, 0, -1], A_ub=A, b_ub=b, bounds=[(None, None)] * 3 + [(None, 1)], method='highs')
    if r.status == 0 and -r.fun > 1e-7:
        x = tuple(Fr(v).limit_denominator(10 ** 6) for v in r.x[:3])
        if all(udot(n, x) < d for n, d in H): return True
    axes = [n for n, _ in Pa['H']] + [n for n, _ in Pb['H']] + [cross(e, g) for e in Pa['E'] for g in Pb['E']]
    for n in axes:
        if not any(n): continue
        a = [udot(n, v) for v in Pa['V']]; bb = [udot(n, v) for v in Pb['V']]
        if max(a) <= min(bb) or max(bb) <= min(a): return False
    return True

def compose(L1, T1, L2, T2):            # x -> L1 (L2 x + T2) + T1
    return P.mm(L1, L2), add(mv(L1, T2), T1)

admitted = [p for p in P.ALL if P.fits(p, 'K0')]
def on_face(t, i): return [p for p in admitted if p['ta'] == t and p['ia'] == i]

def edge_faces(faces, a, b):
    return [i for i, d in enumerate(faces) if a in d['f'] and b in d['f']]

def verdict(p, verbose=False):
    """For placement p on a horizontal hexagon: per edge of A's hexagon, is every choice of C, D overlapping?"""
    ta, tb = p['ta'], p['tb']; FA, FB = P.PR[ta]['faces'], P.PR[tb]['faces']
    PA = poly(FA); PB = poly(FB, p['L'], p['T'])
    if overlap(PA, PB): return 'A,B overlap', []
    Li = P.inv(p['L'])
    out = []
    f = p['fa']['f']
    for i in range(6):
        a, b = f[i], f[(i + 1) % 6]
        ia = [j for j in edge_faces(FA, a, b) if FA[j]['cls'] != 'Hc']; assert len(ia) == 1
        # B's corners at a, b (in B's own frame)
        a_, b_ = mv(Li, sub(a, p['T'])), mv(Li, sub(b, p['T']))
        ib = [j for j in edge_faces(FB, a_, b_) if FB[j]['cls'] != 'Hc']; assert len(ib) == 1
        Cs = [poly(P.PR[q['tb']]['faces'], q['L'], q['T']) for q in on_face(ta, ia[0])]
        Ds = []
        for q in on_face(tb, ib[0]):
            L2, T2 = compose(p['L'], p['T'], q['L'], q['T']); Ds.append(poly(P.PR[q['tb']]['faces'], L2, T2))
        Cok = [C for C in Cs if not overlap(C, PB)]
        Dok = [D for D in Ds if not overlap(D, PA)]
        free = sum(1 for C in Cok for D in Dok if C["V"] == D["V"] or not overlap(C, D))      # C and D may be one cell
        out.append((i, FA[ia[0]]['cls'], FB[ib[0]]['cls'], len(Cs), len(Cok), len(Ds), len(Dok), free))
    return ('impossible' if any(o[-1] == 0 for o in out) else 'not excluded'), out

bad = [p for p in admitted if not p['real'] and p['fa']['cls'] == 'Hc']
real_h = [p for p in admitted if p['real'] and p['fa']['cls'] == 'Hc']
print(f'placements on bare horizontal hexagons: admitted not real {len(bad)}, real {len(real_h)}')
# overlap test controls
proto = P.PR['cc']['faces']; Pc = poly(proto)
tiny = poly(proto, None, (Fr(1, 100), Fr(0), Fr(0)))
nb = next(q for q in P.ALL if q['real'] and q['ta'] == 'cc' and q['tb'] == 'cc')
ctl_ov = overlap(Pc, tiny) and not overlap(Pc, poly(P.PR['cc']['faces'], nb['L'], nb['T']))
print('overlap test: a cell and its small translate overlap, a cell and a true neighbour do not:', ctl_ov)
allimp = True
for p in bad:
    v, det_ = verdict(p); allimp &= v == 'impossible'
    print(f'  {p["ta"]} on {p["tb"]}, matching {p["pi"]}, {"proper" if p["proper"] else "improper"}: {v}; per edge (i, A face, B face, '
          f'C choices, C not overlapping B, D choices, D not overlapping A, free C-D pairs): {det_}')
realfree = True
for p in real_h:
    v, det_ = verdict(p); realfree &= v == 'not excluded'
print('control: every real horizontal contact is not excluded by the argument:', realfree)
ok = ctl_ov and realfree and len(bad) == 24
print('OUTCOME:', 'all 24 admitted-not-real placements are IMPOSSIBLE in a tiling of space' if allimp else 'some of the 24 are NOT excluded by this local test')
print('FINAL ok' if ok else 'FINAL FAIL')
