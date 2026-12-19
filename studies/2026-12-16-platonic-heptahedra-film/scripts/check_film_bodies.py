"""Platonic heptahedra film, 20 Dec 2026 correction check: the film's pieces (film-data.json, from gen_film_data.py) are the #126 bodies
of the angle sequence and their shells, overlap-free. For every solid: (1) the core = layer2.py's body (studies/2026-12-20-heptahedra-
angle-sequence: cut(T) for each cone T), as sets of pieces after scaling both to circumradius 1; (2) shells 1 and 2 by the film's rule
(each core piece moved by (2/3)(a X1 + b X2 + c X3), a + b + c = n, from the shell vectors in the data) = layer2's shells (its spawn
rule, duplicates removed) and hold (n+1)(n+2)/2 x core pieces; (3) for the corrected solids I, T, O: no two pieces through shell 2
overlap (LP depth, layer2's ov, same tolerance 1e-7). With Claude (Anthropic). Usage: check_film_bodies.py film-data.json layer2.py"""
import sys, json, itertools, numpy as np
data = json.load(open(sys.argv[1]))
exec(open(sys.argv[2]).read().split('DEPTH =')[0])   # cut, ov, solids, spawn, key (layer2's own code)
NAME = {'D': 'dodecahedron', 'I': 'icosahedron', 'C': 'cube', 'T': 'tetrahedron', 'O': 'octahedron'}
S = solids(); ok = True
pkey = lambda V: tuple(sorted(tuple(np.round(v, 6)) for v in V))
for k in 'DICTO':
    pieces = data['solids'][k]['pieces']; N = len(pieces)
    tets = S[NAME[k]]; R = max(np.linalg.norm(x) for T in tets for x in T[1:])
    L = [[(T, O) for T in tets]]; have = {key(*p) for p in L[0]}
    for _ in range(2):
        nxt = [p for p in {key(*p): p for p in spawn(L[-1])}.values() if key(*p) not in have]; have |= {key(*p) for p in nxt}; L.append(nxt)
    mine = []
    for n in range(3):
        sh = []
        for P in pieces:
            for i in range(n + 1):
                for j in range(n + 1 - i):
                    d = i * np.array(P['a'][0]) + j * np.array(P['a'][1]) + (n - i - j) * np.array(P['a'][2]); sh.append(np.array(P['v']) + d)
        mine.append(sh)
        theirs = {pkey(cut(T) / R + t / R) for T, t in L[n]}; ours = {pkey(V) for V in sh}
        same = ours == theirs and len(sh) == len(ours) == N * (n + 1) * (n + 2) // 2
        print(f'{k} shell {n}: film {len(sh)} pieces ({len(ours)} distinct), layer2 {len(theirs)}; same set: {same}', flush=True); ok &= same
    if k in 'ITO':
        allp = [V for sh in mine for V in sh]; worst = 0.0
        for a, b in itertools.combinations(range(len(allp)), 2):
            A, B = allp[a], allp[b]
            if np.linalg.norm(A.mean(0) - B.mean(0)) > 2.5: continue
            worst = max(worst, ov(A, B))
        print(f'{k}: {len(allp)} pieces through shell 2, worst overlap depth {worst:.2e}', flush=True); ok &= worst < 1e-7
print('FINAL ok (cores = #126 bodies, shells 1-2 = layer2 shells, I T O overlap-free to shell 2)' if ok else 'FINAL FAIL')
