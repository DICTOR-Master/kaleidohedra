"""DICTO 16 Dec 2026 ("probably at least notes"): the cell-contact counts, EXACT. Two atoms are joined when their Voronoi cells share a
face (exact cells of atomcell_exact.py); shell n = atoms at graph distance n. For every primitive c/h word up to MAXP, each atom kind of one
period: the sequence to K shells. Control: the bond faces alone give the known atom counts (c: 1, 4, 12, 24, 42, 64, ... = A005893);
c's cell-contact counts compared with the floating survey (1, 16, 66, 156, 286, ...). Kinds by absolute layer (no symmetry assumed).
With Claude (Anthropic). Usage: cellcontact_counts.py MAXP K"""
import sys, os, itertools, time
from fractions import Fraction as Fr
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__)); ARGS = sys.argv[1:]; sys.argv = [sys.argv[0], '1']
exec(open(os.path.join(HERE, 'atomcell_exact.py')).read().split('words = words_upto')[0])
MAXP, K = int(ARGS[0]), int(ARGS[1])
t0 = time.time(); pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
def run(w):
    nl = 2 * len(w) + 6 * K + 12; seq, p = layers(w, nl)
    def pos(k, i, j, up):
        x0, y0 = SITE[p[k]]; return (x0 + i + Fr(j, 2), y0 + Fr(j, 2), Fr(k, 3) + (Fr(1, 4) if up else 0))
    NB = {}
    def nbrs(k, up):
        if (k, up) in NB: return NB[(k, up)]
        a = pos(k, 0, 0, up); cand = []
        for kk in range(k - 3, k + 4):
            for i in range(-3, 4):
                for j in range(-3, 4):
                    for uu in (False, True):
                        q = pos(kk, i, j, uu)
                        if q != a and dot(sub(q, a), sub(q, a)) <= Fr(9, 4): cand.append(((kk, i, j, uu), q))
        V, F, H = cell(a, [q for _, q in cand])
        face = []
        for idx in F:
            d = H[idx][0]; tag = next(t for t, q in cand if sub(q, a) == d)
            face.append((tag, dot(d, d) == Fr(3, 8)))
        NB[(k, up)] = face; return face
    def bfs(start, bonds_only):
        seen = {start}; front = [start]; out = [1]
        for _ in range(K):
            nxt = []
            for (k, i, j, up) in front:
                if k < 4 or k > nl - 5: raise SystemExit(f'region too small {w}')
                for (kk, di, dj, uu), isb in nbrs(k, up):
                    if bonds_only and not isb: continue
                    m = (kk, i + di, j + dj, uu)
                    if m not in seen: seen.add(m); nxt.append(m)
            front = nxt; out.append(len(nxt))
        return out
    mid = nl // 2; res = {}
    for k in range(mid, mid + len(w)):
        for up in (False, True):
            st = (k, 0, 0, up); res[(k - mid, up)] = (bfs(st, False), bfs(st, True), None)
    return res
def words(P):
    out = []
    for n in range(1, P + 1):
        for w in itertools.product('ch', repeat=n):
            w = ''.join(w)
            if n > 1 and any(n % d == 0 and w == w[:d] * (n // d) for d in range(1, n)): continue
            if min(w[k:] + w[:k] for k in range(n)) != w: continue
            out.append(w)
    return out
import multiprocessing as mp
WS = os.environ['WORDS'].split(',') if os.environ.get('WORDS') else words(MAXP)   # WORDS: test chosen words only
with mp.get_context('fork').Pool(min(16, len(WS))) as pool: RES = pool.map(run, WS)
ok = True; allseq = {}
for w, res in zip(WS, RES):
    for (k, up), (cs, bs, _) in sorted(res.items()):
        print(f'{w} layer {k} {"upper" if up else "lower"}: cells {cs} | bonds {bs}', flush=True); allseq.setdefault(tuple(cs), set()).add(w)
        if w == 'c': ok &= bs[:6] == [1, 4, 12, 24, 42, 64] and cs[:5] == [1, 16, 66, 156, 286]
sh = {s: v for s, v in allseq.items() if len(v) > 1}
print(f'distinct cell-contact sequences {len(allseq)}; shared by different words {len(sh)}')
for s, v in sorted(sh.items()): print('  shared', list(s), sorted(v))
print('FINAL ok (controls pass; read by hand)' if ok else 'FINAL FAIL (control)')
