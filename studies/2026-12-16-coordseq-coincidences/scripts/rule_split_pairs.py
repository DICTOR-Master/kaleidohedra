"""DICTO 16 Dec 2026 ("yes test it on the 164 pairs"). The per-layer rule (layer_rule2.py, key (l)): the number of atoms in atomic layer j
at each distance depends only on (j, the atom's side u, and the unordered split of the crossings between the start and the end bilayer
into the two ways, an h turning the way and a c keeping it). So an atom's whole count is fixed by its PROFILE, the split for every layer j
within reach. Test on the atom kinds of all stackings of period <= P: atom counts equal  <=>  profiles equal? Reports, for pairs of atom
kinds in DIFFERENT stackings: how many have equal counts (to n = N), how many equal profiles, and whether the two sets coincide.
With Claude (Anthropic). Usage: rule_split_pairs.py P N"""
import sys, itertools
from collections import defaultdict
P_, N0 = int(sys.argv[1]), int(sys.argv[2])
sys.argv = sys.argv[:1]
sys.path.insert(0, '.')
from profile import shells, hc
import os; os.environ['PMAX'] = str(P_); os.environ['N'] = str(N0)
exec(open('coinc.py').read().split('print(len(stacks)')[0].split("def coordseq")[0])
src = open('coinc.py').read(); exec(src[src.index('def hc'):src.index('print(len(stacks)')].replace('def hc', 'def hc_'))
def split(w):
    o, out = 0, [0]
    for ch in w:
        if ch == 'h': o ^= 1
        out.append(o)
    a = out.count(0); return (min(a, len(out) - a), max(a, len(out) - a))
kinds = []
for s in sorted(stacks, key=lambda t: (len(t), t)):
    if len(s) > P_: continue
    h = hc(s); p = len(s)
    for k in range(p):
        for u in (0, 1):
            Pn = shells(s, k, u, N)
            seq = tuple(sum(Pn[n].values()) for n in range(N + 1))
            prof = []
            for j in range(-N, N + 1):
                if j >= 0: word = ''.join(h[(k + i) % p] for i in range(0, (j + u) // 2 + 1))
                else: word = ''.join(h[(k + i) % p] for i in range(0, (j + u) // 2 - 1, -1))
                prof.append(split(word[1:-1]))
            kinds.append((s, k, u, seq, tuple(prof)))
def pairs(key):
    g = defaultdict(list)
    for x in kinds: g[key(x)].append(x)
    out = set()
    for v in g.values():
        for a, b in itertools.combinations(v, 2):
            if a[0] != b[0]: out.add(frozenset([(a[0], a[1], a[2]), (b[0], b[1], b[2])]))
    return out
A = pairs(lambda x: x[3]); B = pairs(lambda x: min((x[2], x[4]), (1 - x[2], x[4][::-1])))   # the mirror z -> -z swaps the side and reverses the layers
print(f'period <= {P_}, n <= {N}: {len(kinds)} atom kinds, {len(set(x[0] for x in kinds))} stackings')
print(f'pairs (different stackings) with equal atom counts: {len(A)}; with equal profiles (up to the mirror): {len(B)}')
print(f'equal profile but different counts: {len(B - A)} (must be 0: the per-layer rule)')
print(f'equal counts but different profiles: {len(A - B)}')
for z in sorted(A - B, key=str)[:12]: print('   ', sorted(z))
print('RULE EXPLAINS ALL' if A == B else 'RULE DOES NOT EXPLAIN ALL', '; run complete (read by hand)')
