"""Division completeness (29 Dec 2026): independent recomputation of every listed part that has rational walls with the Part IV/V
engine (fractions9.py: vertex enumeration from half-spaces, its own face and formula code): the same formula and exactly 1/k of the
parent's volume. Usage: dc_crosscheck.py TO|P16 list.json path/to/fractions9.py. With Claude (Anthropic)."""
import sys, json, os
from fractions import Fraction as Fr
pname, listfile, f9 = sys.argv[1:4]
src = open(f9).read(); src = src[:src.index('for name in which:')]
G = {'__file__': f9, '__name__': 'f9'}; exec(src, G)
H = G['PAR']['14-I' if pname == 'TO' else '16-I'](); V = G['polyF'](H); vol = G['volume'](V, G['faces'](V, H))
print('engine parent:', G['sig'](V, H)); ok = bad = skip = 0
for d in json.load(open(listfile)):
    if any('sqrt' in x for n in d['normals'] for x in n): skip += 1; continue
    Hp = H + [(tuple(-Fr(x) for x in n), Fr(0)) for n in d['normals']]; Vp = G['polyF'](Hp); s = G['sig'](Vp, Hp)
    good = (s == d['formula']) and G['volume'](Vp, G['faces'](Vp, Hp)) * d['k'] == vol
    ok += good; bad += not good
    if not good: print('   DIFFERS:', d['k'], d['formula'], 'engine', s)
print(f'{ok} parts agree with the engine (formula and volume), {bad} differ, {skip} with irrational walls not recomputed')
print('FINAL ok' if bad == 0 else 'FINAL FAIL')
