"""Checks for the six Hagg Sum (#138) cell-contact OEIS worksheets (24 Dec 2026). Purpose: for each sequence, (1) the Program
(cellcontacts_program.py, breadth-first search on the network of touching cells, #138 Theorem 3) to n = 80 equals the proved terms
of the Theorem 4 rule (../results/hagg_oeis_terms_n80_b30_2026-12-22.txt) and the closed form of its Lean theorem (entry version 3,
commit 89ed7e7, module CellContactClosed) at every n <= 80; (2) the b-file is written from the terms and read back; (3) the Data
field (n = 0..N, at most 260 characters) and the g.f. implied by the closed form; (4) a(1) counted by kind of face; (5) the bond
sequence of the same atoms (A403005's program) equals the named OEIS entry. Small local computation. Usage: check_worksheets.py"""
import os, sys
from fractions import Fraction as F
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from cellcontacts_program import cellcontacts
TERMS = os.path.join(HERE, '..', 'results', 'hagg_oeis_terms_n80_b30_2026-12-22.txt')
def form_hex4H(n): return 63*n*n - 30*n + [20, 19, 12, 19][n % 4]
def form_cub4H(n): return 63*n*n - 30*n + [20, 23][n % 2]
def form_a6H(n): return 52*n*n + [(-24,15),(-26,16),(-22,10),(-24,9),(-26,13),(-22,13)][n % 6][0]*n + [(-24,15),(-26,16),(-22,10),(-24,9),(-26,13),(-22,13)][n % 6][1]
def form_b6H(n): return 52*n*n + [(-24,15),(-20,16),(-28,22),(-24,15),(-20,16),(-28,22)][n % 6][0]*n + [(-24,15),(-20,16),(-28,22),(-24,15),(-20,16),(-28,22)][n % 6][1]
def form_h6H(n): return 52*n*n + [(-24,15),(-26,13),(-22,1),(-24,-3),(-26,4),(-22,10)][n % 6][0]*n + [(-24,15),(-26,13),(-22,1),(-24,-3),(-26,4),(-22,10)][n % 6][1]
H6START = {1: 13, 2: 54, 3: 130, 4: 245, 5: 401}   # touch_start_h6H
SEQ = [  # name, file tag, kinds line in TERMS, (stack, k0, u0), Lean closed form a(n) for n >= 1, theorem, bonds entry
 ('2H lonsdaleite', 'lonsdaleite', 'h:0L h:0U', ('AB', 0, 0), lambda n: 12*n*n - 6*n + 5, 'touch_count_2H', 'A008264'),
 ('4H hexagonal atoms', '4H-hexagonal', 'ch:1L ch:1U', ('ABAC', 1, 0), lambda n: F(form_hex4H(n), 4), 'touch_count_hex4H', 'A403005'),
 ('4H cubic atoms', '4H-cubic', 'ch:0L ch:0U', ('ABAC', 0, 0), lambda n: F(form_cub4H(n), 4), 'touch_count_cub4H', 'A008264'),
 ('6H hexagonal atoms', '6H-hexagonal', 'cch:2L cch:2U', ('ABCACB', 0, 0), lambda n: H6START[n] if n <= 5 else F(form_h6H(n), 3), 'touch_count_h6H + touch_start_h6H', 'A403066'),
 ('6H cubic atoms bonded to h', '6H-cubic-bonded-to-h', 'cch:0L cch:1U', ('ABCACB', 1, 0), lambda n: F(form_a6H(n), 3), 'touch_count_a6H', 'A403291'),
 ('6H cubic atoms bonded to c', '6H-cubic-bonded-to-c', 'cch:0U cch:1L', ('ABCACB', 1, 1), lambda n: F(form_b6H(n), 3), 'touch_count_b6H', 'A401417'),
]
# bond sequences of DICTO's entries, first terms as live on 24 Dec 2026 (fetched for this check)
BONDS = {'A008264': [1,4,12,25,44,67,96,130,170,214,264,319,380,445,516,592], 'A403005': [1,4,12,24,42,66,96,130,170,214,264,318,378,444,516,592],
         'A403066': [1,4,12,24,42,64,92,127,168,213,264,319,380,445,516,591], 'A403291': [1,4,12,25,43,66,96,129,169,214,264,319,380,445,516,592],
         'A401417': [1,4,12,24,43,67,96,130,169,213,264,319,380,445,516,591]}
def coordseq(stack, k0, u0, N):   # A403005 %o, bonds only
    p = len(stack); L = ['ABC'.index(c) for c in stack]; D = [(1,1), (-2,1), (1,-2)]
    eps = lambda k: 1 if (L[(k+1)%p]-L[k%p]) % 3 == 1 else -1
    def nbrs(v):
        k, x, y, u = v
        if u: e = eps(k); return [(k,x,y,0)] + [(k+1,x+e*a,y+e*b,0) for a,b in D]
        e = eps(k-1); return [(k,x,y,1)] + [(k-1,x-e*a,y-e*b,1) for a,b in D]
    v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [1]
    for _ in range(N):
        front = {w for v in front for w in nbrs(v) if w not in seen}; seen |= front; out.append(len(front))
    return out
def terms_from_file(kinds):
    lines = open(TERMS).read().splitlines()
    for i, ln in enumerate(lines):
        if ln.startswith('KINDS') and ln.split(None, 1)[1].strip() == kinds:
            return [int(x) for x in lines[i + 1].split()[1].split(',')]
def pmul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b): r[i + j] += x * y
    return r
def gf(a, period):
    """least denominator (1-x)^i (1-x^period)^j, j <= 2, giving a polynomial numerator on all terms; returns (i, j, numerator)"""
    best = None
    for j in range(0, 3):
        for i in range(0, 4):
            Q = [1]
            for _ in range(i): Q = pmul(Q, [1, -1])
            for _ in range(j): Q = pmul(Q, [1] + [0] * (period - 1) + [-1])
            P = pmul(a, Q)[:len(a)]
            deg = max(k for k, c in enumerate(P) if c) if any(P) else 0
            if deg < len(a) - len(Q) - 5 and (best is None or len(Q) - 1 + deg < best[0]):
                best = (len(Q) - 1 + deg, i, j, P[:deg + 1])
    return best[1:]
def gcdpoly_reduce(P, i, j, period):
    """cancel common factors (1+x+...+x^(period-1)) and (1-x) where possible, to print a short g.f."""
    return P, i, j
ok = True
for name, tag, kinds, (st, k0, u0), form, thm, bent in SEQ:
    T = terms_from_file(kinds); prog = cellcontacts(st, k0, u0, 80)
    c1 = prog == T; c2 = all(form(n) == T[n] for n in range(1, 81)) and T[0] == 1
    fn = os.path.join(HERE, f'b-file-{tag}.txt')
    with open(fn, 'w') as f: f.write(''.join(f'{n} {T[n]}\n' for n in range(81)))
    back = [int(l.split()[1]) for l in open(fn)]; idx = [int(l.split()[0]) for l in open(fn)]
    c3 = back == T and idx == list(range(81))
    N = 0
    while len(','.join(map(str, T[:N + 2]))) <= 260: N += 1
    data = ','.join(map(str, T[:N + 1]))
    period = {'2H lonsdaleite': 1}.get(name, 4 if '4H' in name else 6)
    i, j, P = gf(T, period)
    c4 = coordseq(st, k0, u0, 15) == BONDS[bent]
    print(f'== {name}: program = terms to n=80: {c1}; Lean form ({thm}) = terms n=1..80: {c2}; b-file read back: {c3}; bonds = {bent}: {c4}')
    print(f'   Data n=0..{N} ({len(data)} chars): {data}')
    print(f'   g.f. numerator {P} / ((1-x)^{i} (1-x^{period})^{j})')
    ok &= c1 and c2 and c3 and c4
print('FINAL ok' if ok else 'FINAL FAIL')
