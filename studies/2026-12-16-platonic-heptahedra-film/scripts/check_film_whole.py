"""Platonic heptahedra film REBUILD: the film's whole shells (data/film-data-whole.json) are exactly the whole shells of the
whole-shells study (studies/2026-12-21-heptahedra-whole-shells, whole_shells.py: build pieces H(T) + 2n, window pieces
H'(T) + 2m + (2,2,2) - o in 3x coordinates, its exact geometry). For every solid and whole shell 0, 1, 2: the film's pieces (moved:
corners v + sum m_j a_j; turned: flip + sum m_j a_j) as sets of corner sets equal the study's (after scaling both to circumradius 1),
(d+1)^2 x core pieces, no duplicates. Controls (must FAIL, each solid, whole shell 1 and 2): (a) the window pieces taken unturned
(the core piece moved by sum m = n - 1); (b) the turned pieces moved by sum m = n in place of n - 1. With Claude (Anthropic).
Usage (run from the whole-shells study's scripts/ folder, which whole_shells.py's geometry reads): check_film_whole.py film-data-whole.json"""
import sys, json, numpy as np
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)
W0 = (2, 2, 2)
def corners(kind, c):
    if kind == 'H': return [tuple(c[i] + o[i] for i in range(3)) for o in OFFS]
    return [tuple(c[i] + W0[i] - o[i] for i in range(3)) for o in OFFS]
comps = lambda d: [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)] if d >= 0 else []
data = json.load(open(sys.argv[1])); Sf = solids()
NAME = {'D': 'dodecahedron', 'I': 'icosahedron', 'C': 'cube', 'T': 'tetrahedron', 'O': 'octahedron'}
pkey = lambda V: tuple(sorted(tuple(np.round(v, 6) + 0.0) for v in V))
ok = True; out = {}
for k in 'DICTO':
    body, scale, VV, kk = exact_body(NAME[k], Sf)
    R = max(np.linalg.norm(vf(X) * scale) for T in body for X in T)
    S = data['solids'][k]; PC = S['pieces']; N = len(PC); res = {}
    def film(entries, turned=True, extra=0):
        sh = []
        for i, kind, m in entries:
            m = list(m)
            if kind == 1 and extra: m[0] += extra
            base = np.array(PC[i]['flip'] if (kind == 1 and turned) else PC[i]['v']); a = np.array(PC[i]['a'])
            sh.append(base + m[0] * a[0] + m[1] * a[1] + m[2] * a[2])
        return sh
    for d in range(3):
        theirs = {pkey([vf(comb(T, c)) * scale / 3 / R for c in corners('H', tuple(2 * x for x in n))]) for T in body for n in comps(d)}
        theirs |= {pkey([vf(comb(T, c)) * scale / 3 / R for c in corners('W', tuple(2 * x for x in m))]) for T in body for m in comps(d - 1)}
        sh = film(S['whole'][d]); ours = {pkey(x) for x in sh}
        same = ours == theirs and len(sh) == len(ours) == N * (d + 1) ** 2
        line = f'{k} whole shell {d}: film {len(sh)} pieces ({len(ours)} distinct, {sum(1 for e in S["whole"][d] if e[1] == 1)} turned), study {len(theirs)}; same set: {same}'
        if d >= 1:
            ca = {pkey(x) for x in film(S['whole'][d], turned=False)} == theirs
            cb = {pkey(x) for x in film(S['whole'][d], extra=1)} == theirs
            line += f'; controls equal (must be False): unturned {ca}, moved one step too far {cb}'; ok &= not ca and not cb
        print(line, flush=True); ok &= same; res[d] = dict(pieces=len(sh), distinct=len(ours), study=len(theirs), same=bool(same))
    out[k] = res
json.dump(out, open(sys.argv[1].replace('film-data-whole.json', 'check-whole.json'), 'w'), indent=1)
print('FINAL ok (film whole shells 0-2 = the whole-shells study pieces; (d+1)^2 x core; controls fail)' if ok else 'FINAL FAIL')
