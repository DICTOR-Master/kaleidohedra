"""Hypothesis from layer_rule.py (16 Dec): an atom's coordination sequence depends only on its side u and on the distance (in
bilayers) to the nearest hexagonal bilayer above and below it, its own bilayer's label not counting. Test on every atom of every
polytype of period <= PMAX to N terms: same key -> same sequence? and same sequence -> same key? With Claude (Anthropic)."""
import os
from collections import defaultdict
src = open('coinc.py').read(); exec(src[:src.index('G = defaultdict(set)')].replace("print(len(stacks)", "(lambda *a, **k: None)(len(stacks)"))
N = int(os.environ.get('N', '40'))
def dist(h, k, step):
    p = len(h)
    for i in range(1, 2 * p + 1):
        if h[(k + step * i) % p] == 'h': return i
    return None                                   # no h at all (diamond)
K = defaultdict(set); S = defaultdict(set)
for s in stacks:
    h = hc(s)
    for k in range(len(s)):
        for u in (0, 1):
            up, dn = dist(h, k, 1), dist(h, k, -1)
            key = (up, dn) if u == 1 else (dn, up)    # read from the atom's bonded side first (lower atom bonds down)
            seq = coordseq(s, k, u, N); K[key].add(seq); S[seq].add(key)
bad = {k: v for k, v in K.items() if len(v) > 1}
print(f'{len(stacks)} polytypes, period <= {PMAX}, n <= {N}: {len(K)} keys, {len(S)} sequences')
print(f'keys with more than one sequence: {len(bad)}', sorted(bad)[:10])
multi = {s: v for s, v in S.items() if len(v) > 1}
print(f'sequences with more than one key: {len(multi)}', [sorted(v) for v in list(multi.values())[:10]])
print('FINAL ok' if not bad else 'FINAL: hypothesis FAILS')
