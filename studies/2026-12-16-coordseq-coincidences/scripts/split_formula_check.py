"""Check of the proof of Theorem 1 (rule paper, 16 Dec 2026). Atomic layers t (bilayer k: lower t = 2k, upper t = 2k + 1); the edge
layer between t and t + 1 is vertical (displacement 0) for even t and a triangle eps(k) * D for odd t = 2k + 1. Proof: the atoms of layer
t reachable by walks of length n = d + 2m (d = |t - t0|) are exactly x0 + S(a + m, b + m), S(p, q) = pT + q(-T) (Minkowski), where
(a, b) is the split of the triangle crossings between t0 and t; |S(p, q)| = T_{p+q+1} + pq (Conway-Sloane's hexagon count).
So the shell count in layer t is f(a, b) = T_{s+1} + ab at m = 0 and 3(s + 2m) at m >= 1 (s = a + b); at t = t0: 1, then 3n.
Prediction S(n) = sum over layers; compared with the BFS coordination sequence (coinc.py) for every stacking of period <= P, n <= N.
With Claude (Anthropic). Usage: split_formula_check.py P N"""
import sys, os
P_, N0 = int(sys.argv[1]), int(sys.argv[2]); os.environ['PMAX'] = str(P_); os.environ['N'] = str(N0)
sys.argv = sys.argv[:1]
src = open('coinc.py').read()
exec(src.split('print(len(stacks)')[0])
def tri(n): return n * (n + 1) // 2
def predict(stack, k0, u0, N):
    p = len(stack); L = ['ABC'.index(c) for c in stack]
    eps = lambda k: 1 if (L[(k + 1) % p] - L[k % p]) % 3 == 1 else -1
    t0 = 2 * k0 + u0; out = [0] * (N + 1)
    for t in range(t0 - N, t0 + N + 1):
        d = abs(t - t0); a = b = 0
        lo, hi = min(t, t0), max(t, t0)
        for s in range(lo, hi):                      # edge layer between s and s + 1
            if s % 2 == 1:
                e = eps((s - 1) // 2) * (1 if t > t0 else -1)
                if e > 0: a += 1
                else: b += 1
        S_ = a + b
        for n in range(d, N + 1, 2):
            m = (n - d) // 2
            if t == t0: c = 1 if n == 0 else 3 * n
            elif m == 0: c = tri(S_ + 1) + a * b
            else: c = 3 * (S_ + 2 * m)
            out[n] += c
    return tuple(out)
bad = tot = 0
for s in sorted(stacks, key=lambda t: (len(t), t)):
    for k in range(len(s)):
        for u in (0, 1):
            tot += 1
            if predict(s, k, u, N0) != coordseq(s, k, u, N0):
                bad += 1
                if bad <= 3: print('MISMATCH', s, k, u, predict(s, k, u, 8), coordseq(s, k, u, 8))
print(f'{tot} atom kinds, period <= {P_}, n <= {N0}: {bad} mismatches')
print('FINAL ok: the formula of the proof reproduces every coordination sequence' if bad == 0 else 'FINAL FAIL')
# Corollary: S(n) = D(n) + a+ b+ + a- b- (D = cubic diamond)
def prods(stack, k0, u0, N):
    p = len(stack); L = ['ABC'.index(c) for c in stack]
    eps = lambda k: 1 if (L[(k + 1) % p] - L[k % p]) % 3 == 1 else -1
    t0 = 2 * k0 + u0; out = []
    for n in range(N + 1):
        tot = 0
        for t in (t0 + n, t0 - n) if n else ():
            a = b = 0
            for s in range(min(t, t0), max(t, t0)):
                if s % 2 == 1:
                    e = eps((s - 1) // 2) * (1 if t > t0 else -1)
                    a, b = (a + 1, b) if e > 0 else (a, b + 1)
            tot += a * b
        out.append(tot)
    return out
Dc = coordseq('ABC', 0, 0, N0); badc = 0
for s in stacks:
    for k in range(len(s)):
        for u in (0, 1):
            S = coordseq(s, k, u, N0); pr_ = prods(s, k, u, N0)
            if any(S[n] != Dc[n] + pr_[n] for n in range(N0 + 1)): badc += 1
print(f'Corollary S(n) = D(n) + a+b+ + a-b-: {badc} mismatches;', 'FINAL ok (corollary)' if badc == 0 else 'FINAL FAIL (corollary)')
