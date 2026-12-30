# Queries for the OEIS search of 31 Dec 2026 (counts paper): every sequence of the paper, 8 terms from n = 0 (offset 0) and
# 8 terms from n = 1 (offset 1), and the kernels of the c-multiples. Terms from the exact data (b-files, gnomon_whole.json,
# the shell-distances counts.json) and the proved formulas. Output: queries.tsv (label TAB terms). With Claude (Anthropic).
import json
# Run in a work directory holding paper/ (this paper folder), sd/results/counts.json (the shell-distances study) and gnomon_whole.json.
G = json.load(open('gnomon_whole.json')); D = json.load(open('sd/results/counts.json'))
ORD = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
c = {'dodecahedron': 60, 'icosahedron': 20, 'cube': 24, 'tetrahedron': 4, 'octahedron': 8}
SURF = {'dodecahedron': ((150, 360, 212), (60, 150, 92)), 'icosahedron': ((50, 120, 72), (20, 90, 72)), 'cube': ((60, 120, 62), (24, 60, 38)),
        'tetrahedron': ((10, 24, 16), (4, 12, 16)), 'octahedron': ((20, 36, 24), (8, 24, 24))}
Q = []
def add(label, seq):
    Q.append((label + ' n=0..7', seq[:8])); Q.append((label + ' n=1..8', seq[1:9]))
for nm in ORD:
    ang = [int(l.split()[1]) for l in open(f'paper/data/b-whole-shell-angles-{nm}.txt') if l.strip() and not l.startswith('#')]
    add(f'{nm} angles', ang)
    add(f'{nm} corners of whole shell', D[nm]['corners'])
    add(f'{nm} distances', D[nm]['dist'])
    add(f'{nm} free faces', D[nm]['faces_free'])
    rows = G[nm]['rows']
    add(f'{nm} edges of whole shell', [r['shell']['E'] for r in rows])
    add(f'{nm} faces of whole shell', [r['shell']['F'] for r in rows])
    add(f'{nm} edges of filled build', [r['figure']['E'] for r in rows])
    add(f'{nm} faces of filled build', [r['figure']['F'] for r in rows])
    (a, b, cc), (s1, s2, s3) = SURF[nm]
    add(f'{nm} surface corners', [a * n * n + b * n + cc for n in range(10)])
    add(f'{nm} surface spikes', [s1 * n * n + s2 * n + s3 for n in range(10)])
    add(f'{nm} surface pits', [(a - s1) * n * n + (b - s2) * n + (cc - s3) for n in range(10)])
# kernels (the c-free parts)
K = {'corners kernel 9n^2+15n+7 (x c/2, +4)': lambda n: 9 * n * n + 15 * n + 7, 'edges kernel 6n^2+9n+4': lambda n: 6 * n * n + 9 * n + 4,
     'faces kernel 14n^2+22n+11': lambda n: 14 * n * n + 22 * n + 11, 'free faces kernel 4n^2+5n+4': lambda n: 4 * n * n + 5 * n + 4,
     'filled-build edges kernel 10n^3+51n^2+73n+32': lambda n: 10 * n ** 3 + 51 * n * n + 73 * n + 32,
     'filled-build faces kernel 13n^3+51n^2+71n+33': lambda n: 13 * n ** 3 + 51 * n * n + 71 * n + 33}
for lab, f in K.items(): add(lab, [f(n) for n in range(10)])
Q.append(('CONTROL squares', [1, 4, 9, 16, 25, 36, 49, 64]))
with open('queries.tsv', 'w') as fh:
    for lab, s in Q: fh.write(lab + '\t' + ','.join(map(str, s)) + '\n')
print(len(Q), 'queries')
