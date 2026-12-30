# Referee check of the counts paper (31 Dec 2026; with Claude (Anthropic)): the numbers printed in paper.html (Tables 1, 2, 3, the
# first terms of Theorem 5, the expanded coefficients of Table 2, the values of delta(n), Proposition 3(a)) against the exact data
# (b-files, gnomon_whole.json, the shell-distances counts.json). Usage (in a work directory holding paper/ = this paper folder,
# sd/study-counts.json = studies/2026-12-24-heptahedra-shell-distances/results/counts.json and gnomon_whole.json): python referee_check_exact.py
import json, re, html
P = open('paper/paper.html').read()
txt = re.sub(r'<[^>]+>', '', P)
S = json.load(open('sd/study-counts.json')); G = json.load(open('gnomon_whole.json'))
ok = True
def nums(s): return [int(x) for x in re.findall(r'\d+', s)]
# Table 1 and Table 3 rows
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    rows = re.findall(r'<tr><td>' + nm + r'</td><td class="terms">([^<]*)</td></tr>', P)
    b = [int(l.split()[1]) for l in open(f'paper/data/b-whole-shell-angles-{nm}.txt') if l.strip() and not l.startswith('#')]
    t3 = nums(rows[0]); t1 = nums(rows[1])
    r1 = t1 == b[:31]; r3 = t3 == S[nm]['dist'][:16]
    # Table 2 terms
    row2 = re.search(r'<tr><td>' + nm + r'</td><td>.*?<td class="terms">([^<]*)</td></tr>', P).group(1)
    parts = [nums(x) for x in row2.split('|')]
    g = G[nm]['rows']
    r2 = parts[0] == [x['shell']['V'] for x in g[:6]] and parts[1] == [x['shell']['E'] for x in g[:6]] and parts[2] == [x['shell']['F'] for x in g[:6]]
    # Theorem 5 first terms
    m = re.search(nm + r' ([\d, ]+) \| ([\d, ]+) \| ([\d, ]+)[;.]', txt)
    r5 = [nums(m.group(i)) for i in (1, 2, 3)] == [[x['figure'][k] for x in g[:5]] for k in ('V', 'E', 'F')]
    # formulas of Table 2 per solid
    N = G[nm]['c']
    r2f = all(x['shell']['E'] == 2 * N * (6 * x['n'] ** 2 + 9 * x['n'] + 4) + 2 and 2 * x['shell']['F'] == N * (14 * x['n'] ** 2 + 22 * x['n'] + 11) for x in g)
    r5f = all(4 * (x['figure']['E'] - 2 * x['n'] - 2) == N * (10 * x['n'] ** 3 + 51 * x['n'] ** 2 + 73 * x['n'] + 32) and 6 * x['figure']['F'] == N * (13 * x['n'] ** 3 + 51 * x['n'] ** 2 + 71 * x['n'] + 33) and 12 * (x['figure']['V'] - 2 * x['n'] - 3) == N * (8 * x['n'] ** 3 + 51 * x['n'] ** 2 + 85 * x['n'] + 42) and x['figure']['pieces'] * 6 == N * (x['n'] + 1) * (x['n'] + 2) * (2 * x['n'] + 3) for x in g)
    print(nm, 'Table1', r1, 'Table3', r3, 'Table2 terms', r2, 'Thm5 terms', r5, 'Table2 formulas', r2f, 'Thm5 formulas', r5f)
    ok &= r1 and r3 and r2 and r5 and r2f and r5f
# per-solid expanded formulas in Table 2
exp = {'dodecahedron': (270, 450, 214, 720, 1080, 482, 420, 660, 330), 'icosahedron': (90, 150, 74, 240, 360, 162, 140, 220, 110), 'cube': (108, 180, 88, 288, 432, 194, 168, 264, 132), 'tetrahedron': (18, 30, 18, 48, 72, 34, 28, 44, 22), 'octahedron': (36, 60, 32, 96, 144, 66, 56, 88, 44)}
for nm, e in exp.items():
    N = G[nm]['c']; R = N // 2 + 2
    good = all([9 * N // 2 == e[0], 15 * N // 2 == e[1], (5 * N) // 2 + 2 * R == e[2], 12 * N == e[3], 18 * N == e[4], 8 * N + 2 == e[5], 7 * N == e[6], 11 * N == e[7], 11 * N // 2 == e[8]])
    print(nm, 'expanded coefficients', good); ok &= good
# delta(n) values quoted
D = S['dodecahedron']['dist']
M = [(9 * n * n + 38 * n + 24 + (n % 2)) // 4 for n in range(len(D))]
delta = [m - d for m, d in zip(M, D)]
print('delta 0..23', delta[:24], 'max', max(delta), 'at', [n for n, x in enumerate(delta) if x == max(delta)], 'n=11,23,35,47,59,71:', [delta[n] for n in (11, 23, 35, 47, 59, 71)])
ok &= delta[:7] == [0] * 7 and max(delta) == 22 and min(delta) >= 0
T, I = S['tetrahedron']['dist'], S['icosahedron']['dist']
pa = all(T[n] == I[n] for n in range(0, len(I), 2)) and all(T[n] < I[n] for n in range(1, len(I), 2))
print('Prop 3(a) on the study lists (to', len(I) - 1, '):', pa); ok &= pa
print('FINAL ok' if ok else 'FINAL FAIL')
