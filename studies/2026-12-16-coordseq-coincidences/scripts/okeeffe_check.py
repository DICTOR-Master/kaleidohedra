"""Rule paper, item (3) (18 Dec 2026). Purpose: test O'Keeffe's statement (Chem. Mater. 3 (1991) 332, abstract and p. 332 read):
"The type of site in a layer depends only on the type (h or c) of neighboring layers and not on the type of the layer itself",
against the Hägg sum rule's coordination sequences. Every atom of every stacking of period <= 8 is keyed by (type of the bilayer
below, type of the bilayer above), with the lower and upper atom of a bilayer kept apart and the key read from the atom's side
(the neighbour across its three interlayer bonds first); within each key, the first n at which two sequences differ is found.
Also with the key extended by the atom's own layer type (control: the statement says the own type adds nothing). Uses the fast
evaluation of published_check.py (checked there against indep_3d_check.predict). EXACT (integers). With Claude (Anthropic)."""
import itertools, os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'published_check.py')).read()
g = {'__file__': os.path.join(os.path.dirname(os.path.abspath(__file__)), 'published_check.py')}
exec(src[src.index('import sys'):src.index('g = {}')].replace('BD = sys.argv[1]', ''), g)
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
N = 60
def typ(st, k):
    P = len(st); return 'h' if st[(k - 1) % P] == st[(k + 1) % P] else 'c'
groups = {}; groups3 = {}
for P in range(2, 9):
    for st in itertools.product('ABC', repeat=P):
        st = ''.join(st)
        if any(st[i] == st[(i + 1) % P] for i in range(P)) or st[0] != 'A': continue
        for k0 in range(P):
            for up in (0, 1):
                far, near = (typ(st, k0 + 1), typ(st, k0 - 1)) if up else (typ(st, k0 - 1), typ(st, k0 + 1))
                seq = tuple(fast(st, k0, up, N)); key = (far, near)
                groups.setdefault(key, {})[seq] = f'{st}:{k0}{"u" if up else "l"}'
                groups3.setdefault(key + (typ(st, k0),), {})[seq] = f'{st}:{k0}{"u" if up else "l"}'
def first_split(gr):
    out = {}
    for key, d in sorted(gr.items()):
        seqs = list(d)
        if len(seqs) == 1: out[key] = (None, 1); continue
        n = min(next(i for i in range(N + 1) if a[i] != b[i]) for a, b in itertools.combinations(seqs, 2))
        out[key] = (n, len(seqs))
    return out
fs = first_split(groups); fs3 = first_split(groups3)
print('key (type across the bonds, type on the other side): first n where two sequences differ, number of distinct sequences')
for k, (n, c) in fs.items(): print(f'  {k}: {"never (n <= %d)" % N if n is None else n}, {c}')
print('with the own layer type added:')
for k, (n, c) in fs3.items(): print(f'  {k}: {"never (n <= %d)" % N if n is None else n}, {c}')
m = min(n for n, c in fs.values() if n is not None)
print(f'O\'Keeffe\'s statement holds under the rule for the first {m - 1} shells (n <= {m - 1}) and fails from n = {m}')
own = all(fs3[k][0] == fs[k[:2]][0] for k in fs3)       # the own layer type never splits a key earlier
print(f'own layer type splits no key earlier: {own}')
print('FINAL ok' if m >= 2 and own else 'FINAL FAIL')
