"""Andreini step 1, cached (DICTO 14 Dec 2026): build each Wythoff honeycomb once (wythoff.build, R=11), faces cached by shape,
certify (census = named cells; faces of inner cells shared by exactly two cells; one translation repeat fills its volume exactly),
save cells + lattice to cache/<G>.pkl. Logs every honeycomb as it finishes. With Claude (Anthropic)."""
import sys, pickle, os
from collections import Counter, defaultdict
import sympy
from wythoff import build, hfaces, kind, volume, lattice_basis, dot, sub, add, HC
os.makedirs('cache', exist_ok=True)
def run(name, R=11, COMPLETE=8):
    chambers, cells, T, expect = build(name, R)
    cache = {}; info = []
    for k, P, pts in cells:
        if max(abs(x) for x in P) > COMPLETE: continue
        key = frozenset(sub(v, P) for v in pts)
        if key not in cache:
            fs = hfaces(pts); cache[key] = ([(n, d - dot(n, P), frozenset(sub(v, P) for v in on)) for n, d, on in fs], kind(len(pts), fs), volume(fs, list(pts)))
        rel, kd, vol = cache[key]
        info.append({'k': k, 'P': P, 'faces': [(n, d + dot(n, P), frozenset(add(v, P) for v in on)) for n, d, on in rel], 'kind': kd, 'vol': vol})
    census = Counter(c['kind'] for c in info)
    fmap = defaultdict(int)
    for c in info:
        for n, d, on in c['faces']: fmap[on] += 1
    pair = all(fmap[on] == 2 for c in info if max(map(abs, c['P'])) <= COMPLETE - 3 for n, d, on in c['faces'])
    B, det = lattice_basis(T)
    Mi = sympy.Matrix([[sympy.Rational(B[j][i]) for j in range(3)] for i in range(3)]).inv()
    reps = {}
    for c in info:
        co = Mi * sympy.Matrix([sympy.Rational(x) for x in c['P']]); key = (c['k'], tuple(x - sympy.floor(x) for x in co))
        reps.setdefault(key, c)
    vol = sum(c['vol'] for c in reps.values()); fill = vol == det
    ok = set(census) == expect and pair and fill
    pickle.dump({'name': name, 'info': info, 'B': B, 'det': det}, open(f'cache/{name.split()[0]}.pkl', 'wb'))
    print(f'{name:26s} cells {dict(census)} faces paired {pair} det {det} repeat volume {vol} fill {fill} {"OK" if ok else "FAIL"}', flush=True)
    return ok
if __name__ == '__main__':
    ok = all([run(n) for n in (sys.argv[1:] or list(HC))])
    print('FINAL ok' if ok else 'FINAL FAIL', flush=True)
