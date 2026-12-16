"""Cell-contact rule, step 3 (Fable for DICTO, 16 Dec 2026). Purpose: look at the per-layer data (arrival step rho, signed crossings w,
deficit kappa = 2n - size) of chosen atoms, and check with the layer formula how far their counts agree. With Claude (Anthropic).
Usage: cc_rule_look.py N word:k:U word:k:L ..."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[1:]; sys.argv = sys.argv[:1]
exec(open(os.path.join(HERE, 'cc_rule.py')).read().split('args = sys.argv')[0])
N = int(A[0]); seqs = []
for spec in A[1:]:
    word, k, side = spec.split(':'); k = int(k); up = side == 'U'
    t0, w, hist = model(word, k, up, N); first = {}
    for n in range(N + 1):
        for t in hist[n]: first.setdefault(t, n)
    seq = predict(word, k, up, N); seqs.append(seq)
    print(spec, 'count', seq[:16])
    p = len(word)
    for sgn, name in ((1, 'up  '), (-1, 'down')):
        ts = [t0 + sgn * d for d in range(0, 34)]
        print('  ', name, 'letter+side:', ' '.join(word[(t // 2) % p] + 'LU'[t % 2] for t in ts))
        print('  ', name, 'rho  :', ' '.join(f'{first[t]:2d}' for t in ts))
        print('  ', name, '|w|  :', ' '.join(f'{abs(w[t]):2d}' for t in ts))
        print('  ', name, 'kappa:', ' '.join(f'{2 * N - hist[N][t]:2d}' for t in ts))
        print('  ', name, 'kappa at arrival:', ' '.join(f'{2 * first[t] - hist[first[t]][t]:2d}' for t in ts))
    stable = all(2 * n - hist[n][t] == 2 * N - hist[N][t] for t in first for n in range(first[t], N + 1))
    print('   size = 2n - kappa from arrival on, for every layer:', stable)
for i in range(1, len(seqs)):
    d = [n for n in range(N + 1) if seqs[i][n] != seqs[0][n]]
    print(f'{A[1]} vs {A[1 + i]}: equal to n = {N}' if not d else f'{A[1]} vs {A[1 + i]}: first difference at n = {d[0]}')
