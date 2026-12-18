"""Hägg sum sequences (DICTO 18 Dec 2026, "1 a"): for a bilayer k of a stacking, the Hägg sums layer by layer going outward:
up: |e_k|, |e_k + e_(k+1)|, |e_k + e_(k+1) + e_(k+2)|, ...; down: |e_(k-1)|, |e_(k-1) + e_(k-2)|, ... (e = Hägg sign of a crossing:
+ if the letters go on cyclically A->B->C, - otherwise; both atoms of a bilayer have the same lists). Purpose: do two different
stackings (not the same crystal up to rotation, reflection or a shift) give a bilayer the same up AND down lists? Every stacking of
period <= PMAX, lists of length 4 x period (they are periodic or grow linearly, so this decides). Control: diamond gives 1, 2, 3, ..., lonsdaleite
1, 0, 1, 0, ..., and the hexagonal and cubic bilayers of 4H differ. EXACT. With Claude (Anthropic).
Usage: hagg_profiles.py PMAX"""
import sys, itertools
PMAX = int(sys.argv[1]); L = 48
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
def lists(st, k):
    P = len(st); Lt = ['ABC'.index(c) for c in st]; e = lambda j: 1 if (Lt[(j + 1) % P] - Lt[j % P]) % 3 == 1 else -1
    up, s = [], 0
    for j in range(L): s += e(k + j); up.append(abs(s))
    dn, s = [], 0
    for j in range(L): s += e(k - 1 - j); dn.append(abs(s))
    return tuple(up), tuple(dn)
seen = {}
for st in stacks:
    for k in range(len(st)):
        u, d = lists(st, k)
        key = min((u, d), (d, u))                    # the mirror z -> -z swaps up and down
        seen.setdefault(key, set()).add(st)
shared = {k: v for k, v in seen.items() if len(v) > 1}
print(f'{len(stacks)} stackings of period <= {PMAX}; {sum(len(s) for s in stacks)} bilayers; {len(seen)} distinct (up, down) pairs of Hägg sum lists')
print(f'pairs of lists found in two or more different stackings: {len(shared)}')
for k, v in list(shared.items())[:12]:
    print('  ', sorted(v), '| up', ','.join(map(str, k[0][:12])), '| down', ','.join(map(str, k[1][:12])))
for st in ('ABC', 'AB', 'ABAC', 'ABACBABC'):
    for k in range(len(st)):
        u, d = lists(st, k); print(f'  {st} bilayer {k}: up {",".join(map(str, u[:10]))} ... | down {",".join(map(str, d[:10]))} ...')
ctrl = lists('ABC', 0)[0][:6] == (1, 2, 3, 4, 5, 6) and lists('AB', 0)[0][:6] == (1, 0, 1, 0, 1, 0) and lists('ABAC', 1) != lists('ABAC', 0)
print(f'control (diamond 1,2,3,...; lonsdaleite 1,0,1,0,...; 4H h and c bilayers differ): {ctrl}')
print('FINAL ok' if ctrl else 'FINAL FAIL')
