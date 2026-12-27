"""Goldberg division atlas (28 Dec 2026; DICTO: "if all divisions of parent solids are known there is probably little else to
find"; one connected study). Engine: Part V's exact division search (fractions9.py, read-only, its face-count filter 'F9' lifted so
EVERY division is kept): for each parent (Part IV/V exact builds: truncated octahedron 14-I, pencil cube, ten-of-diamonds, 16-I and its
11-faced half, 12-II, 12-II-0, 12-V, 12-V-0, the symmetric hexagonal prism), every division into congruent parts by its own
symmetries that the engine knows: halves by central planes (normals with entries -3..3), quarters by two central planes, sixths by
three planes through a 3-fold or other axis and by halved thirds, thirds by half-planes about (1,1,1) (t over a fine rational grid).
Each division's part formula is matched against every printed Goldberg row we hold (targets.py: 8- to 12-). Output: per parent, every
part formula with an example cut and the symbols it matches; then the printed rows matched by no division. With Claude (Anthropic)."""
import os, sys, collections
HERE = os.path.dirname(os.path.abspath(__file__)); P5 = os.path.join(HERE, '..', '..', '2026-12-23-goldberg-part5-enneahedra', 'scripts')
src = open(os.path.join(P5, 'fractions9.py')).read().replace("startswith('F9 ')", "startswith('F')")
src = src[:src.index('for name in which:')]
G = {'__file__': os.path.join(P5, 'fractions9.py'), '__name__': 'f9'}; exec(src, G)
sys.path.insert(0, HERE); import targets
T = targets.load(); byf = collections.defaultdict(list)
for sym, (e, f) in T.items(): byf[f].append(sym)
which = sys.argv[1:] or list(G['PAR'])
for name in which:
    H = G['PAR'][name](); V = G['polyF'](H); c, Gr = G['group'](V)
    print(f'== {name}: parent {G["sig"](V, H)}, {len(Gr)} symmetries', flush=True)
    G['search_halves'](name, H); print('   halves done', flush=True)
    G['search_quarters'](name, H); print('   quarters done', flush=True)
    G['search_sixths'](name, H); G['sixths_more'](name, H); print('   sixths done', flush=True)
    G['wedge_thirds'](name, H, [None] + sorted({G['Fr'](i, q) for q in range(1, 13) for i in range(-3 * q, 3 * q + 1)})); print('   thirds done', flush=True)
    for (p, k, s), how in sorted(G['found'].items()):
        if p != name: continue
        form = s.split()[-1]; hits = byf.get(form, [])
        print(f'   {k:4s} {s:26s} {"= " + ", ".join(hits) if hits else "(no printed row)":40s} e.g. {how}', flush=True)
allf = {s.split()[-1] for (p, k, s) in G['found']}
print('== printed rows matched by no division of these parents:')
print('   ' + ', '.join(sym for sym, (e, f) in T.items() if f not in allf))
