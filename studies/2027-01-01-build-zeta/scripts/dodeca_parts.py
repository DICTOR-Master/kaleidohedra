# Dodecahedron: the closed parts of X(n) (dodecahedron-angles paper, Theorem 4(c), 5(b)).
# Purpose: check the mean of 12L(n)/n (README, residue of Z_{12L} at s = 2) and record the observed mean of X(n)/n.
# Usage: python3 -I dodeca_parts.py PAPER_TSV OUT.json
import sys, json
from math import gcd, pi
N = 200000
phi = list(range(N + 10))
for p in range(2, N + 10):
    if phi[p] == p:
        for k in range(p, N + 10, p): phi[k] -= phi[k] // p
def cprime(M):  # #{1 <= b < M/2 : gcd(b, M) = 1, 3 does not divide b}
    return sum(1 for b in range(1, (M + 1) // 2) if 2 * b < M and gcd(b, M) == 1 and b % 3)
CP = {}
def ell(Nn):
    if Nn % 2 or Nn < 6: return 0
    f4 = Nn % 4 == 0
    v = (Nn // 2 - 1 - f4)
    assert v % 2 == 0
    r = v // 2
    if f4:
        M = Nn // 2
        if M not in CP: CP[M] = cprime(M)
        r -= CP[M]
    return r
def L(n): return ell(n) + ell(n + 1) + ell(n + 2)
out = {}
out['L(1..30) = paper'] = [L(n) for n in range(1, 31)] == [0, 0, 0, 1, 1, 1, 0, 2, 2, 3, 1, 4, 3, 5, 2, 6, 4, 7, 3, 8, 5, 8, 3, 9, 6, 10, 4, 11, 7, 11]
NL = 20000
s = 0; rows = []
for n in range(1, NL + 1):
    s += 12 * L(n)
    if n in (1000, 5000, 10000, 20000): rows.append([n, s / (n * n / 2)])
out['sum_{n<=N} 12L(n) / (N^2/2)'] = rows
out['predicted Res_{s=2} Z_12L = 9/2 - 27/(4 pi^2)'] = 4.5 - 27 / (4 * pi * pi)
X = {}
for line in open(sys.argv[1]):
    t = line.split()
    if not t or not t[0].isdigit(): continue
    X[int(t[0])] = int(t[3])
out['observed sum X / sum n (n <= 320)'] = sum(X[n] for n in range(1, 321)) / (320 * 321 / 2)
out['observed sum X / sum n (n <= 160)'] = sum(X[n] for n in range(1, 161)) / (160 * 161 / 2)
print(json.dumps(out, indent=1)); json.dump(out, open(sys.argv[2], 'w'), indent=1)
