"""Rule paper, bullet-proof item (2) (DICTO 18 Dec 2026, "I want the paper bullet proof"; "1 a 2 a"). Purpose: compare the Hägg
sum rule (Theorem 1 summed over layers, as indep_3d_check.predict states it) with every coordination sequence of a diamond-type
stacking published in the OEIS by someone else: A008253 (diamond; Grosse-Kunstleve et al.) and A008264 (tridymite, lonsdaleite,
wurtzite; Grosse-Kunstleve), all terms of their b-files (n = 0..1000). The b-files are read from files given on the command line
(fetched from oeis.org, saved in results/). The same layer sums are evaluated with prefix sums of the Hägg signs (fast); that
evaluation is first checked equal to indep_3d_check.predict for every atom of every stacking of period <= 6 to n = 40.
DICTO's own polytype entries (A403005, A403066, A401417, A403291, A403317, A403318) are compared too, but are not independent.
Control: the cubic-diamond rule (every Hägg sum replaced by s) must fail on A008264. EXACT (integers). With Claude (Anthropic).
Usage: published_check.py BFILE_DIR"""
import sys, os, itertools
BD = sys.argv[1]
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'indep_3d_check.py')).read()
g = {}; exec(src[src.index('T = lambda'):src.index('kinds = mism')], g)
def fast(stack, k0, up, N, control=False):
    P = len(stack); L = ['ABC'.index(c) for c in stack]
    sign = lambda k: 1 if (L[(k + 1) % P] - L[k % P]) % 3 == 1 else -1
    t0 = 2 * k0 + up; T = lambda r: r * (r + 1) // 2
    # prefix sums over k in a window large enough
    K0 = (t0 - N) // 2 - 2; K1 = (t0 + N) // 2 + 2
    pre = [0]
    for k in range(K0, K1 + 1): pre.append(pre[-1] + sign(k))
    def S(a, b):                    # sum of signs for k in [a, b)
        return pre[b - K0] - pre[a - K0] if b > a else 0
    out = []
    for n in range(N + 1):
        tot = 0
        for t in range(t0 - n, t0 + n + 1):
            d = abs(t - t0)
            if (n - d) % 2: continue
            if t == t0: tot += 1 if n == 0 else 3 * n; continue
            lo, hi = min(t, t0), max(t, t0)
            a = -((-(lo - 1)) // 2); b = (hi - 2) // 2 + 1        # k with 2k+1 >= lo and 2k+2 <= hi
            s = max(0, b - a); sig = s if control else abs(S(a, b)); m = (n - d) // 2
            tot += T(s + 1) + (s * s - sig * sig) // 4 if m == 0 else 3 * (s + 2 * m)
        out.append(tot)
    return out
g['N'] = 40; ok_eq = True
for P in range(1, 7):
    for st in itertools.product('ABC', repeat=P):
        st = ''.join(st)
        if any(st[i] == st[(i + 1) % P] for i in range(P)): continue
        for k0 in range(P):
            for up in (0, 1):
                ok_eq &= fast(st, k0, up, 40) == g['predict'](st, k0, up)
print(f'fast evaluation equals indep_3d_check.predict (period <= 6, n <= 40, every atom): {ok_eq}', flush=True)
def bfile(a):
    v = {}
    for ln in open(os.path.join(BD, f'b{a}.txt')):
        p = ln.split()
        if len(p) >= 2 and not ln.startswith('#'): v[int(p[0])] = int(p[1])
    return [v[i] for i in range(len(v))]
allok = ok_eq
for a, stack, k0, up, what in [('008253', 'ABC', 0, 0, 'diamond (independent)'), ('008264', 'AB', 0, 0, 'lonsdaleite (independent)')]:
    pub = bfile(a); N = len(pub) - 1; pr = fast(stack, k0, up, N)
    bad = [n for n in range(N + 1) if pr[n] != pub[n]]
    print(f'A{a} {what}: n = 0..{N}, mismatches {len(bad)}{" first at " + str(bad[0]) if bad else ""}', flush=True); allok &= not bad
    if a == '008264':
        c = fast(stack, k0, up, 40, control=True); cb = sum(c[n] != pub[n] for n in range(41))
        print(f'  control (Hägg sums ignored) differs from A008264 at {cb} of 41 terms (must be > 0)'); allok &= cb > 0
for a, stack in [('403005', 'ABAC'), ('403066', 'ABCACB'), ('401417', 'ABCACB'), ('403291', 'ABCACB'), ('403317', 'ABACBABC'), ('403318', 'ABACBABC')]:
    pub = bfile(a); N = len(pub) - 1
    hits = [(k0, up) for k0 in range(len(stack)) for up in (0, 1) if fast(stack, k0, up, N) == pub]
    print(f'A{a} (DICTO, not independent) {stack}: n = 0..{N}, atoms matching every term: {hits}', flush=True); allok &= bool(hits)
# A403319 (DICTO, submitted, awaiting publication): terms from the submitted text, file b403319.txt made from it
pub = bfile('403319'); N = len(pub) - 1
hits = [(k0, up) for k0 in range(8) for up in (0, 1) if fast('ABACBABC', k0, up, N) == pub]
print(f'A403319 (DICTO, awaiting publication) ABACBABC: n = 0..{N}, atoms matching every term: {hits}', flush=True); allok &= bool(hits)
# the statements in DICTO's entries that tie classes to other sequences, to n = 1000: 4H cubic atoms = A008264 (comment on A403005),
# 8H middle cubic atoms = A403005 (A403005 and A403317 comments; compared to A403005's published terms and to 4H h atoms to n = 1000)
lon = bfile('008264'); Nl = len(lon) - 1
c4 = all(fast('ABAC', k0, up, Nl) == lon for k0 in (0, 2) for up in (0, 1))
print(f'4H cubic atoms (bilayers A) = A008264 at every term n = 0..{Nl}: {c4}', flush=True); allok &= c4
h4 = fast('ABAC', 1, 0, 1000); mid = [fast('ABACBABC', k0, up, 1000) for k0 in (3, 7) for up in (0, 1)]
c8 = all(m == h4 for m in mid) and h4[:len(bfile('403005'))] == bfile('403005')
print(f'8H middle cubic atoms (bilayers 3, 7) = 4H hexagonal atoms = A403005, n = 0..1000: {c8}', flush=True); allok &= c8
print('FINAL ok' if allok else 'FINAL FAIL')
