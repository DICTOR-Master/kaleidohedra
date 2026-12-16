"""(layer_rule2: DICTO 16 Dec "yes test it on the 164 pairs": adds orientation-count keys. Reasoning: each bilayer crossing moves the
reachable sites by a triangle pointing one of two ways; an h flips the way, a c keeps it; graph distance across several crossings is an
infimal convolution of the crossings' triangle gauges, which does not depend on their ORDER; so the count in layer j should depend only
on how many crossings point each way.) What decides the number of atoms in atomic layer j at distance n from an atom? Collect, over all atoms of all polytypes of period
<= 8, the column (c_n(j))_{n<=N} for each layer offset j; then test candidate keys: (a) the h/c labels of the bilayers from the start
to layer j; (b) only the start bilayer's label, the end bilayer's label and the side of the start atom; (c) nothing but (j, start
side). A key is consistent if no two atoms with the same key give different columns. With Claude (Anthropic)."""
import itertools, sys, os
from collections import Counter, defaultdict
sys.path.insert(0, '.')
from profile import shells, hc
exec(open('coinc.py').read().split('print(len(stacks)')[0].split("def coordseq")[0])
src = open('coinc.py').read(); exec(src[src.index('def hc'):src.index('print(len(stacks)')].replace('def hc', 'def hc_'))
N = int(os.environ.get("NN", 16)); J = int(os.environ.get("JJ", 6))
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
def orient(w):
    o, out = 0, []
    for ch in w:
        out.append(o)
        if ch == 'h': o ^= 1
    return out
def kO(c):                       # inner word = word without its last letter (key g is consistent); count crossings of each way
    w = c['word'][:-1]; o = orient(w); return (c['j'], c['u'], c['word'][:1], o.count(0), o.count(1))
def kOs(c):
    w = c['word'][:-1]; o = orient(w); return (c['j'], c['u'], c['word'][:1], min(o.count(0), o.count(1)), max(o.count(0), o.count(1)))
def kOn(c):
    w = c['word'][:-1]; o = orient(w); return (c['j'], c['u'], o.count(0), o.count(1))
test('(i) start label + crossings each way (relative to the first)', kO)
test('(j) start label + crossings each way, unordered', kOs)
test('(k) crossings each way only', kOn)
# necessity: do different keys (i) ever give the same column? (then the key is finer than needed)
from collections import defaultdict as dd
inv = dd(set)
for c in cols: inv[(c['j'], c['u'], c['col'])].add(kO(c)[2:])
print('columns carried by more than one key (i):', sum(1 for v in inv.values() if len(v) > 1), 'of', len(inv))
print('RESULT keys inconsistent:', RES)
print('run complete (read by hand)')
def split(w):                    # w = the letters strictly between the start and the end bilayer
    o, out = 0, [0]
    for ch in w:
        if ch == 'h': o ^= 1
        out.append(o)
    a = out.count(0); return (min(a, len(out) - a), max(a, len(out) - a))
def kS(c): return (c['j'], c['u'], split(c['word'][1:-1]))
test('(l) unordered split of the crossings between (h flips the way)', kS)
inv2 = dd(set)
for c in cols: inv2[(c['j'], c['u'], c['col'])].add(split(c['word'][1:-1]))
print('(l) necessity: columns carried by more than one split:', sum(1 for v in inv2.values() if len(v) > 1), 'of', len(inv2))
print('RESULT2 (l) inconsistent:', RES.get('(l)'))
