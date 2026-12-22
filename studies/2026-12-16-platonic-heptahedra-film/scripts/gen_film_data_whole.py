"""Platonic heptahedra film, REBUILD (DICTO 21-22 Dec 2026, decision 2a): the film's data on WHOLE shells, as #126 defines them
(studies/2026-12-21-heptahedra-whole-shells): whole shell n = every core piece moved by (2/3)(a X1 + b X2 + c X3), a + b + c = n,
PLUS the turned window pieces H' (the piece's point reflection in the centre of its parallelepiped, the 'flip' already in the data)
moved by (2/3)(a X1 + b X2 + c X3), a + b + c = n - 1; whole shell 0 = the core. (n + 1)^2 pieces per core piece.
Steps: (1) regenerate the pieces with gen_film_data.py (unchanged) into a temporary file and require it to equal the live
data/film-data.json (so the rebuild uses exactly the checked pieces); (2) add to each solid 'whole': for n = 0, 1, 2 the list of
[piece, kind (0 moved, 1 turned window piece), [a, b, c]]; (3) the number row: terms-whole.json read from the whole-shells study's
results/whole_shells_R1.json ('whole_R1', first three terms), never retyped. The live film's data/film-data.json and data/terms.json
are not touched. With Claude (Anthropic). Usage: gen_film_data_whole.py <whole_shells_R1.json>"""
import sys, json, subprocess, tempfile, os
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data')
with tempfile.TemporaryDirectory() as td:
    tmp = os.path.join(td, 'film-data.json')
    subprocess.run([sys.executable, os.path.join(HERE, 'gen_film_data.py'), tmp], check=True)
    same = json.load(open(tmp)) == json.load(open(os.path.join(DATA, 'film-data.json')))
print(f'regenerated pieces equal the live data/film-data.json: {same}')
d = json.load(open(os.path.join(DATA, 'film-data.json')))
comps = lambda n: [[a, b, n - a - b] for a in range(n + 1) for b in range(n + 1 - a)] if n >= 0 else []
ok = same
for k in d['order']:
    S = d['solids'][k]; N = len(S['pieces']); S['whole'] = []
    for n in range(3):
        L = [[i, 0, m] for i in range(N) for m in comps(n)] + [[i, 1, m] for i in range(N) for m in comps(n - 1)]
        S['whole'].append(L); ok &= len(L) == N * (n + 1) ** 2
    print(f'{k}: {N} core pieces; whole shells 0-2: {[len(x) for x in S["whole"]]} pieces (moved + turned)')
d['about'] = 'film-data.json plus, per solid, "whole": whole shells 0..2 as [piece, kind 0 moved / 1 turned window piece (the flip), [a,b,c]]; moved by a a0 + b a1 + c a2'
json.dump(d, open(os.path.join(DATA, 'film-data-whole.json'), 'w'), separators=(',', ':'))
R = json.load(open(sys.argv[1])); NAME = {'D': 'dodecahedron', 'I': 'icosahedron', 'C': 'cube', 'T': 'tetrahedron', 'O': 'octahedron'}
T = {'about': 'The rebuilt film\'s number row (DICTO 21-22 Dec 2026, decision 2a): for each solid the heptahedra angle sequence on WHOLE shells (#126: moved pieces plus the turned window pieces), terms for whole shells 0, 1, 2. Read by scripts/gen_film_data_whole.py from the whole-shells study, not retyped.',
     'provisional': False, 'source': 'studies/2026-12-21-heptahedra-whole-shells/results/whole_shells_R1.json (whole_R1), exact (job hws-exact)',
     'label': 'angles per shell', 'solids': {k: {'name': NAME[k].capitalize(), 'terms': R[NAME[k]]['whole_R1'][:3]} for k in d['order']}}
json.dump(T, open(os.path.join(DATA, 'terms-whole.json'), 'w'), indent=2)
print('terms (whole shells 0-2):', {k: v['terms'] for k, v in T['solids'].items()})
print('FINAL ok (pieces as the live film, whole shells (n+1)^2 x core pieces)' if ok else 'FINAL FAIL')
