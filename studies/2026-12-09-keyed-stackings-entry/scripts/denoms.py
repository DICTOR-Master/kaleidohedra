# keyed stackings entry: denominators of corners and placement matrices (ice and metal), to choose an integer scale.
import sys, os, io, contextlib, math
from fractions import Fraction as Fr
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../2026-12-08-ice-rigidity/scripts'))
with contextlib.redirect_stdout(io.StringIO()): import ice_place as P
def lcm(a, b): return a * b // math.gcd(a, b)
d = 1
for t, pr in P.PR.items():
    for x in pr['C']['corners']:
        for c in x: d = lcm(d, Fr(c).denominator)
print('ice corner denominator lcm', d)
dl = 1; dT = 1; mx = 0
for p in P.ALL:
    for r in p['L']:
        for c in r: dl = lcm(dl, Fr(c).denominator)
    for c in p['T']: dT = lcm(dT, Fr(c).denominator)
print('ice L denominator lcm', dl, 'T denominator lcm', dT, 'placements', len(P.ALL))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
with contextlib.redirect_stdout(io.StringIO()): import metal_census as M
ALL = []
import itertools
for A, B in itertools.product(('RD', 'TRD'), repeat=2):
    for fi in range(12):
        for g in range(12): ALL += M.cands(A, fi, B, g)
dl = 1
for p in ALL:
    for r in p['L']:
        for c in r: dl = lcm(dl, Fr(c).denominator)
print('metal L denominator lcm', dl)
