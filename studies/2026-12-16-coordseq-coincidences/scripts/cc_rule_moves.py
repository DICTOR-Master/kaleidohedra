"""Cell-contact rule, step 5 (Fable for DICTO, 16 Dec 2026). Purpose: for every non-mirror coincidence found by cc_rule_search.py, test
(a) that the two environments differ only by blocks  c^k hh <-> hh c^k  (one reversed Haegg sign moved along a run of c);
(b) that every layer outside those blocks has the same arrival step rho, deficit kappa and |w| in both, so that only the layers inside
    the blocks change and their changes cancel between the blocks above and below the atom;
(c) where the atom sits between the nearest block above and below (in atomic layers, block centre to atom).
Also counts how many single moves  chh <-> hhc  (all words up to P, every atom) keep the count and how many do not.
With Claude (Anthropic). Usage: cc_rule_moves.py P N"""
import sys, os, re
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[1:]; sys.argv = sys.argv[:1]
src = open(os.path.join(HERE, 'cc_rule_search.py')).read()
ARGS = list(A); exec(src.split('P_, N = int')[0]); P_, N = int(ARGS[0]), int(ARGS[1])
exec('def words' + src.split('def words')[1].split('import multiprocessing')[0])
def blocks(e1, e2):
    p = len(e1); diff = [i for i in range(p) if e1[i] != e2[i]]
    if not diff: return None
    for r in range(p):                                  # rotate so that no block wraps
        a, b = e1[r:] + e1[:r], e2[r:] + e2[:r]; out = []; i = 0; ok = True
        while i < p:
            if a[i] == b[i]: i += 1; continue
            j = i
            while j < p and a[j:j + 1] != b[j:j + 1]: j += 1
            m = None
            for jj in range(i + 3, p + 1):                # smallest block c^k hh / hh c^k starting at i
                x, y = a[i:jj], b[i:jj]; k = jj - i - 2
                if (x == 'c' * k + 'hh' and y == 'hh' + 'c' * k) or (y == 'c' * k + 'hh' and x == 'hh' + 'c' * k): m = jj; break
            if m is None: ok = False; break
            out.append(((i + r) % p, m - i)); i = m
        if ok: return out
    return False
def layerdata(env, N):
    t0, w, hist = model(env, 0, True, N); first = {}
    for n in range(N + 1):
        for t in hist[n]: first.setdefault(t, n)
    return {t - t0: (first[t], 2 * N - hist[N][t], abs(w[t])) for t in first if abs(t - t0) <= N}
def seq(env, N): return tuple(predict(env, 0, True, N))
def main():
    import multiprocessing as mp
    WS = words(P_)
    with mp.get_context('fork').Pool(16) as pool: R = [x for r in pool.map(run, WS, chunksize=8) for x in r]
    g = {}
    for word, k, up, s, law in R: g.setdefault(s, set()).add(envkey(word, k, up))
    multi = sorted((sorted(v, key=lambda e: (len(e), e)) for v in g.values() if len(v) > 1), key=lambda v: (len(v[0]), v))
    okA = okB = 0
    for v in multi:
        e1, e2 = v[0], v[1]; p = len(e1); bl = blocks(e1, e2)
        d1, d2 = layerdata(e1, N), layerdata(e2, N)
        inside = set()
        if bl:
            for st, ln in bl:
                for q in range(-N, N):
                    for i in range(st, st + ln): inside.update((2 * (i + q * p) - 1, 2 * (i + q * p)))      # relative to the root U_0 (layer 1)
        differ = [t for t in d1 if t in d2 and d1[t] != d2[t]]
        b_ok = bool(bl) and all(t in inside for t in differ)
        okA += bool(bl); okB += b_ok
        cen = ''
        if bl and len(bl) == 1:
            st, ln = bl[0]; c = 2 * st + ln - 1.5; cen = f' block centre above at +{c}, below at -{2 * p - c}'
        print(f'  {e1} = {e2}: blocks (start, length) {bl}; layers that differ all inside the blocks: {b_ok}; differing layers within reach {len(differ)}{cen}')
    print(f'{len(multi)} coincidences (period <= {P_}, n <= {N}): {okA} are moves c^k hh <-> hh c^k; {okB} have every other layer unchanged')
    envs = sorted(set(e for v in g.values() for e in v)); cls = {e: s for s, v in g.items() for e in v}
    tot = keep = 0; can = lambda e: min(e, 'x')        # env keys are already canonical for the root; mirror handled through cls
    for e in envs:
        p = len(e)
        for i in range(1, p - 2):                        # block not touching the root bilayer 0 and not wrapping
            if e[i:i + 3] == 'chh':
                f = e[:i] + 'hhc' + e[i + 3:]
                if f in cls:
                    tot += 1; keep += cls[f] == cls[e]
    print(f'single moves chh -> hhc away from the atom\'s own bilayer, all environments: {tot}; of these the count is kept in {keep}')
main()
