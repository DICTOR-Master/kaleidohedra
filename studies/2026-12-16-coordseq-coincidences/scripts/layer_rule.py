"""What decides the number of atoms in atomic layer j at distance n from an atom? Collect, over all atoms of all polytypes of period
<= 8, the column (c_n(j))_{n<=N} for each layer offset j; then test candidate keys: (a) the h/c labels of the bilayers from the start
to layer j; (b) only the start bilayer's label, the end bilayer's label and the side of the start atom; (c) nothing but (j, start
side). A key is consistent if no two atoms with the same key give different columns. With Claude (Anthropic)."""
import itertools, sys
from collections import Counter, defaultdict
sys.path.insert(0, '.')
from profile import shells, hc
exec(open('coinc.py').read().split('print(len(stacks)')[0].split("def coordseq")[0])
src = open('coinc.py').read(); exec(src[src.index('def hc'):src.index('print(len(stacks)')].replace('def hc', 'def hc_'))
N = 16; J = 6
cols = []
for s in sorted(stacks, key=lambda t: (len(t), t)):
    if len(s) > 8: continue
    h = hc(s); p = len(s)
    for k in range(p):
        for u in (0, 1):
            P = shells(s, k, u, N)
            for j in range(-J, J + 1):
                col = tuple(P[n].get(j, 0) for n in range(N + 1))
                kk = (k + (j + u) // 2) % p           # bilayer of atomic layer j
                step = 1 if j >= 0 else -1
                word = ''.join(h[(k + i) % p] for i in range(0, (j + u) // 2 + step, step)) if j >= 0 else ''.join(h[(k + i) % p] for i in range(0, (j + u) // 2 - 1, -1))
                cols.append(dict(col=col, j=j, u=u, word=word, start=h[k], end=h[kk]))
RES = {}
def test(name, f):
    m = defaultdict(set)
    for c in cols: m[f(c)].add(c['col'])
    bad = sum(1 for v in m.values() if len(v) > 1); RES[name[:3]] = bad
    print(f'key {name}: {len(m)} keys, {bad} inconsistent')
test('(a) word from start to layer j', lambda c: (c['j'], c['u'], c['word']))
test('(b) start label, end label, side', lambda c: (c['j'], c['u'], c['start'], c['end']))
test('(c) start label, side only', lambda c: (c['j'], c['u'], c['start']))
test('(d) side only', lambda c: (c['j'], c['u']))
test('(e) number of h in the word', lambda c: (c['j'], c['u'], c['word'].count('h')))
test('(f) start label + number of h after it', lambda c: (c['j'], c['u'], c['word'][:1], c['word'][1:].count('h')))
test('(g) word without its last letter', lambda c: (c['j'], c['u'], c['word'][:-1]))
test('(h) first two letters + number of h', lambda c: (c['j'], c['u'], c['word'][:2], c['word'].count('h')))
print('FINAL ok' if RES.get('(a)') == 0 and RES.get('(g)') == 0 else 'FINAL FAIL (word keys inconsistent)')
# which inner words give the same column? (key g, grouped by column)
G = defaultdict(set)
for c in cols: G[(c['j'], c['u'], c['col'])].add(c['word'][:-1])
for (j, u, col), ws in sorted(G.items()):
    if len(ws) > 1 and j > 0: print(f'  j={j:+d} u={u}: same column for words {sorted(ws)}')
