"""Hägg sum lists (18 Dec 2026), two checks. (1) Per bilayer: equal (up, down) Hägg sum lists (up to the mirror) <=> equal atom
counts (Hägg sum rule, published_check.fast, n = 0..60, both atoms of the bilayer), over all bilayers of all stackings of period <= 8.
(2) Per stacking: the Hägg sum lists of ALL its bilayers taken together (the cyclic sequence of (up, down) pairs, up to rotation and
mirror): do two different stackings of period <= 12 share it? EXACT. With Claude (Anthropic). Usage: hagg_profiles2.py"""
import os, itertools
H = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(H, 'hagg_profiles.py')).read(); g = {'sys': __import__('sys'), 'itertools': itertools}
import sys; sys.argv = ['x', '12']; exec(src[src.index('PMAX = int'):src.index('seen = {}')], g)
srcf = open(os.path.join(H, 'published_check.py')).read(); exec(srcf[srcf.index('def fast'):srcf.index("g['N'] = 40")], g)
stacks, lists, fast = g['stacks'], g['lists'], g['fast']
# (1)
items = []
for st in [s for s in stacks if len(s) <= 8]:
    for k in range(len(st)):
        u, d = lists(st, k); key = min((u, d), (d, u))
        cnt = tuple(sorted([tuple(fast(st, k, 0, 60)), tuple(fast(st, k, 1, 60))]))
        items.append((key, cnt, st, k))
bad = 0
for (k1, c1, s1, b1), (k2, c2, s2, b2) in itertools.combinations(items, 2):
    if (k1 == k2) != (c1 == c2): bad += 1
print(f'(1) {len(items)} bilayers of period <= 8: equal Hägg sum lists <=> equal atom counts, exceptions: {bad}')
# (2)
def sig(st):
    seq = [lists(st, k) for k in range(len(st))]
    forms = []
    for r in range(len(seq)):
        rot = seq[r:] + seq[:r]; forms.append(tuple(rot))
        mir = [(d, u) for (u, d) in reversed(rot)]; forms.append(tuple(mir))
    return min(forms)
S = {}
for st in stacks: S.setdefault(sig(st), []).append(st)
same = [v for v in S.values() if len(v) > 1]
print(f'(2) {len(stacks)} stackings of period <= 12: stackings sharing the lists of all their bilayers: {same if same else "none"}')
print('FINAL ok' if bad == 0 and not same else 'FINAL FAIL (see above)')
