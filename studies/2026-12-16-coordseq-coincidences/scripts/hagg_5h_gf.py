"""5H pilot (18 Dec 2026): empirical g.f. of the 5H hexagonal-layer atoms bonded to the other hexagonal layer (ABABC, bilayer 1 upper
atom), from the A403005 program to n = 300: the least m with a(x) (1 - x)^2 (1 - x^m) a polynomial of degree <= 150, zero from there through n = 300.
EXACT (integers). With Claude (Anthropic)."""
import os
H = os.path.dirname(os.path.abspath(__file__)); g = {'__name__': 'lib'}; exec(open(os.path.join(H, 'a403005_coordseq.py')).read(), g)
N = 300; a = g['coordseq']('ABABC', 1, 1, N)

def times(s, d):
    out = [0] * len(s)
    for i in range(len(s)):
        for j, c in enumerate(d):
            if i - j >= 0: out[i] += c * s[i - j]
    return out
for m in range(1, 121):
    d = [1, -2, 1]; dm = [1] + [0] * (m - 1) + [-1]
    den = [0] * (len(d) + len(dm) - 1)
    for i, x in enumerate(d):
        for j, y in enumerate(dm): den[i + j] += x * y
    num = times(a, den)
    nz = max([i for i, c in enumerate(num) if c] or [0])
    if nz <= N // 2:                       # numerator ends by n = 150, zero for the other 150 terms checked
        num = num[:nz + 1]
        while num and num[-1] == 0: num.pop()
        terms = ' + '.join((f'{c}*x^{i}' if i > 1 else (f'{c}*x' if i == 1 else str(c))) for i, c in enumerate(num) if c).replace('1*x', 'x').replace('+ -', '- ')
        print(f'm = {m}: Empirical g.f.: ({terms})/((1-x)^2*(1-x^{m})); checked to n = {N}'); print('FINAL ok'); break
else: print('FINAL FAIL (no g.f. with m <= 120)')
