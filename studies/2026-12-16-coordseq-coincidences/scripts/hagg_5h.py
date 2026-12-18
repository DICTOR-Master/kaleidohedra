"""OEIS pilot (18 Dec 2026): the atom kinds of 5H (stacking ABABC, Zhdanov (41), layers h h c c c; corrected 18 Dec: first mislabelled 15R, which is (32) with letter period 15)
and their Hägg sum sequences (published_check.fast), n = 0..60, with each atom's layer type and the type of the layer its three
interlayer bonds go to. Second way: breadth-first search on the 3D atom model (indep_3d_check: coordinates, bonds by least distance),
n = 0..30. Control: the sequences must differ from A008253, A008264 and from each other. With Claude (Anthropic)."""
import sys, os
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
srci = open(os.path.join(H, 'indep_3d_check.py')).read(); gi = {'PMAX': 2, 'N': 30, 'itertools': __import__('itertools')}
exec(srci[srci.index('def canon'):srci.index('kinds = mism')].replace('global bad_deg; ', ''), gi)
st = 'ABABC'; P = 5
typ = lambda k: 'h' if st[(k - 1) % P] == st[(k + 1) % P] else 'c'
out = {}; ok2 = True
for k0 in range(P):
    for up in (0, 1):
        s = fast(st, k0, up, 60); b = gi['bfs'](st, (['ABC'.index(c) for c in st][k0],) * 2 + (4 * k0 + 3 * up,))
        ok2 &= b == s[:31]
        across = typ(k0 + 1) if up else typ(k0 - 1)
        out.setdefault(tuple(s), []).append(f'layer {k0} ({st[k0]}, {typ(k0)}) {"upper" if up else "lower"} atom, bonds across to an {across} layer')
for s, w in out.items():
    print(' / '.join(w)); print('   ', ','.join(map(str, s)))
dia = [1, 4, 12, 24, 42, 64, 92, 124]; lon = [1, 4, 12, 25, 44, 67, 96, 130]
ctrl = all(list(s[:8]) not in (dia, lon) for s in out) and len(out) == 5
print(f'rule = 3D breadth-first search for every atom, n <= 30: {ok2}; five distinct sequences, none diamond or lonsdaleite: {ctrl}')
print('FINAL ok' if ok2 and ctrl else 'FINAL FAIL')
