"""Dehn screen for the stretches (lead only): D(P + segment) = D(P), checked exactly on test cases with the Dehn engine
of studies/2026-12-22-dehn-table (exact face structure, certified angle relations, minimal-polynomial zero tests).

Purpose: the README proves that every stretch (any direction, any length) has the Dehn invariant of the solid it comes
from; this script is the exact computational control of that statement on eight stretches, equal-edged and telescoped,
and computes nothing new beyond it.
usage: python dehn_check.py OUTDIR
"""
import sys, os, json
import sympy as sp
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'dehn_engine'))
import dehn_engine as DE

OUT = sys.argv[1]
s2, s3, s5 = sp.sqrt(2), sp.sqrt(3), sp.sqrt(5)
phi = (1 + s5) / 2
R = sp.Rational
log = open(os.path.join(OUT, 'dehn_check.log'), 'w')


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s)
    log.write(s + '\n')
    log.flush()


def cyc(v):
    return [(v[0], v[1], v[2]), (v[1], v[2], v[0]), (v[2], v[0], v[1])]


def signs(v):
    import itertools
    return list({tuple(x * s for x, s in zip(v, sg)) for sg in itertools.product([1, -1], repeat=3)})


import itertools
T = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
C = list(itertools.product([1, -1], repeat=3))
O = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
CO = list({w for v in set(itertools.permutations((1, 1, 0))) for w in signs(v)})
TO = list({w for v in itertools.permutations((0, 1, 2)) for w in signs(v)})
TT = [tuple(a * b for a, b in zip(v, sg)) for v in set(itertools.permutations((3, 1, 1)))
      for sg in itertools.product([1, -1], repeat=3) if sg.count(-1) % 2 == 0]
ICO = list({w for v in signs((0, 1, phi)) for w in cyc(v)})
DOD = C + list({w for v in signs((0, 1 / phi, phi)) for w in cyc(v)})
cases = [
    ('tetrahedron, 3-fold, equal-edged (J7)', T, sp.Matrix([1, 1, 1]) * 2 * s2 / s3),
    ('tetrahedron, 2-fold, equal-edged', T, sp.Matrix([0, 0, 2 * s2])),
    ('octahedron, 3-fold, telescoped', O, sp.Matrix([1, 1, 1])),
    ('cube, 3-fold, equal-edged', C, sp.Matrix([1, 1, 1]) * 2 / s3),
    ('cuboctahedron, 3-fold, equal-edged (J36)', CO, sp.Matrix([1, 1, 1]) * s2 / s3),
    ('truncated tetrahedron, 3-fold, telescoped', TT, sp.Matrix([1, 1, 1])),
    ('truncated octahedron, 4-fold, telescoped', TO, sp.Matrix([0, 0, 1])),
    ('icosahedron, 5-fold, telescoped', ICO, sp.Matrix([0, 1, phi])),
    ('dodecahedron, 5-fold (dual frame axis), telescoped', DOD, sp.Matrix([0, phi, 1])),
]
ok_all = True
out = []
for name, P, u in cases:
    P = [tuple(sp.sympify(x) for x in v) for v in P]
    S = P + [tuple(sp.expand(v[k] + u[k]) for k in range(3)) for v in P]
    S = list(dict.fromkeys(S))
    # corners only (points inside the hull or inside a face are dropped; stretch.py proves exactly which points are corners)
    from scipy.spatial import ConvexHull
    import numpy as np
    S = [S[i] for i in sorted(ConvexHull(np.array([[float(x) for x in v] for v in S])).vertices)]
    dP, _ = DE.Poly('P', P).dehn()
    dS, _ = DE.Poly('S', S).dehn()
    eq = DE.dvec_eq(dP, dS)
    ok_all &= eq
    say(f'{"PASS" if eq else "FAIL"} {name}: D(P) = {dP}   D(S) = {dS}')
    out.append(dict(case=name, DP={k: str(v) for k, v in dP.items()}, DS={k: str(v) for k, v in dS.items()}, equal=bool(eq)))
say('new basis angles met:', DE.NEWLOG)
json.dump(out, open(os.path.join(OUT, 'dehn_check.json'), 'w'), indent=1)
say('FINAL ok' if ok_all else 'FINAL FAIL')
