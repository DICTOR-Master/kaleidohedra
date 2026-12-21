"""Cell-contact rule (Fable for DICTO, 16 Dec 2026). Purpose: test the layer formula for the cell-contact counts against the exact BFS data.
Model: atomic layers t (bilayer k: lower 2k, upper 2k+1); Haegg sign e_k of the slanted bonds between 2k+1 and 2k+2 (letter k = h turns it).
Cell neighbours (cc_nbrs.py): 6 in the layer; the bonds; L_k - L_{k+1} and U_{k-1} - U_k when letter k = c (three each, the slanted triangle);
U_{j-1} - L_{j+1} when letter j = h (one, straight above). Every step's sideways move is free and depends on the two layers only, so the atoms
of layer t within n steps are a hexagon S(P, M), P - M = w(t) (signed number of slanted crossings), P + M = sig_n(t) = the largest total
'size' of a walk of n steps to t (size: 2 in-layer step, 1 slanted bond or c-step, 0 vertical bond or h-step).
|S| = F(sig, w) = T_{sig+1} + (sig^2 - w^2)/4. Count(n) = sum_t F(sig_n(t), w(t)) - F(sig_{n-1}(t), w(t)).
Then: partitions of the atom kinds by (a) the exact sequence, (b) the environment up to mirror, (c) candidate invariants.
With Claude (Anthropic). Usage: cc_rule.py datafile K [datafile2 K2]"""
import sys, re
from collections import defaultdict
def model(word, k0, up, N):
    p = len(word); L = lambda k: word[k % p]
    lo, hi = k0 - 2 * N - 3, k0 + 2 * N + 3
    eps = {lo: 1}
    for k in range(lo + 1, hi + 1): eps[k] = -eps[k - 1] if L(k) == 'h' else eps[k - 1]
    E = defaultdict(list)                                   # t -> (t', size)
    def add(a, b, s): E[a].append((b, s)); E[b].append((a, s))
    w = {2 * lo: 0}
    for k in range(lo, hi):
        w[2 * k + 1] = w[2 * k]; w[2 * k + 2] = w[2 * k] + eps[k]
        add(2 * k, 2 * k + 1, 0); add(2 * k + 1, 2 * k + 2, 1)
        if L(k) == 'c': add(2 * k, 2 * k + 2, 1); add(2 * k - 1, 2 * k + 1, 1)
        else: add(2 * k - 1, 2 * k + 2, 0)
    t0 = 2 * k0 + up; w0 = w[t0]; w = {t: v - w0 for t, v in w.items()}
    best = {t0: 0}; hist = [dict(best)]
    for n in range(1, N + 1):
        new = {t: s + 2 for t, s in best.items()}
        for t, s in best.items():
            for t2, sz in E[t]:
                if new.get(t2, -1) < s + sz: new[t2] = s + sz
        best = new; hist.append(dict(best))
    return t0, w, hist
F = lambda s, w: (s + 1) * (s + 2) // 2 + (s * s - w * w) // 4
def predict(word, k0, up, N):
    t0, w, hist = model(word, k0, up, N); out = []
    for n in range(N + 1):
        c = sum(F(s, w[t]) for t, s in hist[n].items())
        if n: c -= sum(F(s, w[t]) for t, s in hist[n - 1].items())
        out.append(c)
    return out
def invariants(word, k0, up, N):
    t0, w, hist = model(word, k0, up, N)
    first = {}
    for n in range(N + 1):
        for t in hist[n]: first.setdefault(t, n)
    I1 = tuple((tuple(sorted(hist[n].values())), sum(w[t] ** 2 for t in hist[n] if first[t] == n)) for n in range(N + 1))
    I1b = tuple((tuple(sorted(hist[n].values())), tuple(sorted(abs(w[t]) for t in hist[n] if first[t] == n))) for n in range(N + 1))
    def prof(sign): return tuple((first[t], abs(w[t]), tuple(hist[n].get(t, -1) for n in range(N + 1))) for t in sorted(first, key=lambda t: sign * (t - t0)))
    I2 = min(prof(1), prof(-1))
    return I1, I1b, I2
def envkey(word, k, up):
    p = len(word)
    return ''.join(word[(k + i) % p] for i in range(p)) if up else ''.join(word[(k - i) % p] for i in range(p))
args = sys.argv[1:]; kinds = {}
for fn, K in zip(args[0::2], args[1::2]):
    K = int(K); bad = tot = 0
    for line in open(fn):
        m = re.match(r'(\w+) layer (\d+) (lower|upper): cells \[([\d, ]+)\]', line)
        if not m: continue
        word, j, side, seq = m.group(1), int(m.group(2)), m.group(3), [int(x) for x in m.group(4).split(',')]
        p = len(word); k = (j + p + 3 * K + 6) % p; up = side == 'upper'; tot += 1
        pr = predict(word, k, up, K)
        if pr != seq:
            bad += 1
            if bad <= 5: print('MISMATCH', word, k, side, pr[:8], seq[:8])
        kinds[(word, k, up, K)] = tuple(seq)
    print(f'{fn.split("/")[-1]}: {tot} atom kinds to n = {K}: {bad} mismatches of the layer formula', flush=True)
    print('FINAL ok (formula reproduces every sequence)' if bad == 0 and tot else 'FINAL FAIL (formula)')
    if K != int(args[1]): continue
    ks = [x for x in kinds if x[3] == K]
    def classes(key):
        g = defaultdict(list)
        for x in ks: g[key(x)].append(x)
        return g
    inv = {x: invariants(x[0], x[1], x[2], K) for x in ks}
    parts = {'sequence': classes(lambda x: kinds[x]), 'environment up to mirror': classes(lambda x: envkey(*x[:3])),
             'I1 (sizes per step + sum w^2 at arrival)': classes(lambda x: inv[x][0]), 'I1b (sizes per step + |w| at arrival)': classes(lambda x: inv[x][1]),
             'I2 (per-layer profile up to mirror)': classes(lambda x: inv[x][2])}
    def pairs(g): return {frozenset((a, b)) for v in g.values() for i, a in enumerate(v) for b in v[i + 1:]}
    PS = pairs(parts['sequence'])
    for name, g in parts.items():
        P = pairs(g); print(f'{name}: {len(g)} classes, {len(P)} equal pairs; pairs in common with the sequence {len(P & PS)}; only here {len(P - PS)}; only sequence {len(PS - P)}')
    for name in ('environment up to mirror', 'I2 (per-layer profile up to mirror)', 'I1b (sizes per step + |w| at arrival)'):
        P = pairs(parts[name]); miss = sorted(tuple(sorted((a[0], a[1], 'U' if a[2] else 'L') for a in pr_)) for pr_ in PS - P)
        print(f'  equal sequence, not equal by {name}: {len(miss)}'); [print('     ', m) for m in miss[:12]]
