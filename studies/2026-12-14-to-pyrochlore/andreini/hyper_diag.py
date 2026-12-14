"""Cross-proof of the body-diagonal law in n dimensions (DICTO 14 Dec 2026: "more cross-proofs ... maybe help with 4D or even 6D").
A diamond-type split through faces on the hypercube's body diagonals needs n+1 diagonal vectors in {+-1}^n forming a regular
simplex about the centre: pairwise dot -1. Exhaustive exact search (clique of size n+1 in the 'dot = -1' graph), n = 3..8.
Predictions checked independently: PARITY (dot = n mod 2, so even n impossible) and HADAMARD (possible iff a Hadamard matrix of
order n+1 exists: n+1 in {2, 4, 8, ...}, i.e. n = 3, 7 here; n = 5 impossible: no order-6 Hadamard matrix). Classical link
(regular simplices in the cube <-> Hadamard matrices) credited, not ours. With Claude (Anthropic)."""
import itertools, sys
def search(n):
    V = list(itertools.product((-1, 1), repeat=n)); V = [v for v in V if v[0] == 1] + [v for v in V if v[0] == -1]
    adj = {i: {j for j in range(len(V)) if j != i and sum(a * b for a, b in zip(V[i], V[j])) == -1} for i in range(len(V))}
    # by symmetry (sign flips) fix the first vertex to all-ones
    best = []
    def grow(clique, cand):
        nonlocal best
        if len(clique) == n + 1: best = clique; return True
        for c in sorted(cand):
            if c > clique[-1] and grow(clique + [c], cand & adj[c]): return True
        return False
    grow([0], adj[0]); return [V[i] for i in best]
HAD = {4, 8, 12, 16}          # Hadamard orders > 2 are multiples of 4 (all realised up to 16); orders 2: n = 1
ok = True
for n in range(3, 9):
    S = search(n); found = bool(S)
    pred_parity = n % 2 == 1; pred_had = (n + 1) in HAD
    agree = found == pred_had and (not found or pred_parity)
    ok &= agree
    print(f'n={n}: regular simplex of diagonals {"FOUND" if found else "none"}; parity allows {pred_parity}; Hadamard order {n+1} exists {pred_had}; {"agree" if agree else "DISAGREE"}' + (f'  e.g. {S}' if found and n == 3 else ''))
print('FINAL ok' if ok else 'FINAL FAIL')
