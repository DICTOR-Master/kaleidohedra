"""OEIS (18 Dec 2026; DICTO: a pilot worksheet for the Hägg sum sequences). Purpose: list the atom coordination sequences, from the Hägg
sum rule (published_check.fast, checked there against indep_3d_check.predict), of every atom kind of every stacking of period <= PMAX
(stackings up to rotation and reflection), n = 0..50; group atom kinds with the same sequence; mark those equal to a known OEIS entry
(A008253, A008264, A403005, A403066, A401417, A403291, A403317, A403318, A403319, from the b-files); print the rest, smallest period first,
for an OEIS search. EXACT (integers). With Claude (Anthropic). Usage: hagg_new_sequences.py BFILE_DIR PMAX"""
import sys, os, itertools
BD, PMAX = sys.argv[1], int(sys.argv[2])
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
def canon(s):
    best = None
    for t in (s, s[::-1]):
        for r in range(len(t)):
            u = t[r:] + t[:r]; m = {}
            for c in u:
                if c not in m: m[c] = 'ABC'[len(m)]
            w = ''.join(m[c] for c in u); best = w if best is None or w < best else best
    return best
stacks = set()
for p in range(2, PMAX + 1):
    for s in itertools.product('ABC', repeat=p):
        if s[0] == 'A' and all(s[i] != s[(i + 1) % p] for i in range(p)):
            t = canon(''.join(s))
            if all(len(t) % q or t != t[:q] * (len(t) // q) for q in range(1, len(t))): stacks.add(t)
stacks = sorted(stacks, key=lambda t: (len(t), t))
def hc(st): P = len(st); return ''.join('h' if st[(k - 1) % P] == st[(k + 1) % P] else 'c' for k in range(P))
known = {}
for a in ['008253', '008264', '403005', '403066', '401417', '403291', '403317', '403318', '403319']:
    v = {}
    for ln in open(os.path.join(BD, f'b{a}.txt')):
        q = ln.split()
        if len(q) >= 2 and not ln.startswith('#'): v[int(q[0])] = int(q[1])
    known[tuple(v[i] for i in range(min(len(v), 51)))] = 'A' + a
N = 50; seqs = {}
for st in stacks:
    for k0 in range(len(st)):
        for up in (0, 1):
            seqs.setdefault(tuple(fast(st, k0, up, N)), []).append((st, hc(st), k0, up))
def known_of(s):
    for kk, a in known.items():
        if s[:len(kk)] == kk: return a
nk = 0
for s, at in sorted(seqs.items(), key=lambda x: (len(x[1][0][0]), x[1][0][0], x[1][0][2])):
    a = known_of(s); st = sorted({x[0] + '(' + x[1] + ')' for x in at})
    if a: nk += 1
    print(f'{a or "NEW?":8} {len(at):3} atom kinds in {len(st)} stackings: {", ".join(st[:4])}{" ..." if len(st) > 4 else ""} | {",".join(map(str, s[:16]))}')
print(f'{len(stacks)} stackings, {sum(len(v) for v in seqs.values())} atom kinds (per period), {len(seqs)} distinct sequences, {nk} known')
print('FINAL ok' if nk == 9 else 'FINAL FAIL (expected all nine known sequences to appear)')
