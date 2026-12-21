"""Closed forms for the candidate sequences (22 Dec 2026). Purpose: find the least period q such that the shell counts are a
quasi-polynomial a(n) = A_r n^2 + B_r n + C_r (n = r mod q) from some n0 on, fitted on n0..n0+3q-1 and checked on ALL terms to n = 80
(EXACT, Fractions); gives the empirical g.f. denominators. These are fits to proved terms, not proofs. With Claude (Anthropic).
Usage: fit_forms.py TERMSFILE"""
import sys
from fractions import Fraction as Fr
rows = []; cur = None
for ln in open(sys.argv[1]):
    if ln.startswith('KINDS'): cur = ln.split(None, 1)[1].strip()
    elif ln.strip().startswith('SHELL'): rows.append((cur, [int(x) for x in ln.split()[1].split(',')]))
def fit3(pts):
    (x0, y0), (x1, y1), (x2, y2) = pts
    A = Fr(y0, (x0 - x1) * (x0 - x2)) + Fr(y1, (x1 - x0) * (x1 - x2)) + Fr(y2, (x2 - x0) * (x2 - x1))
    B = Fr(y1 - y0, x1 - x0) - A * (x0 + x1); C = y0 - A * x0 * x0 - B * x0
    return A, B, C
for who, s in rows:
    N = len(s) - 1; done = False
    for q in range(1, 25):
        for n0 in range(0, 16):
            if n0 + 3 * q > N - 10: continue
            forms = {}
            for r in range(q):
                xs = [n for n in range(n0, N + 1) if n % q == r][:3]; forms[r] = fit3([(x, s[x]) for x in xs])
            if all(forms[n % q][0] * n * n + forms[n % q][1] * n + forms[n % q][2] == s[n] for n in range(n0, N + 1)):
                print(f'{who}: period {q}, valid from n = {n0} to n = {N} (all checked):')
                for r in range(q): print(f'   n = {r} mod {q}: a(n) = {forms[r][0]}*n^2 + {forms[r][1]}*n + {forms[r][2]}')
                done = True; break
        if done: break
    if not done: print(f'{who}: no quasi-polynomial of period <= 24 found')
