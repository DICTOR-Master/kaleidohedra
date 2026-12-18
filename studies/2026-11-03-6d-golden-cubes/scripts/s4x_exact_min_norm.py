"""Step 4, exact (claims sweep 18 Dec 2026, #90 Theorem 4(c)): the same search as s4_min_norm.py over {-4..4}^6, made
exact. Candidates are taken with a loose floating tolerance 1e-6 (every exact hit passes it, since rounding errors are
below 1e-12), and every candidate is then decided exactly in K: the pattern must hold at mu and fail at mu +- 1/100.
A vector with an entry of size 5 or more has norm at least 25, so every minimum below 25 found here is the true minimum.
usage (compute-host): python3 s4x_exact_min_norm.py -> ../data/s4x-exact-min-norm.json
"""
from sixd_lib import *          # noqa
import numpy as np
from s4_min_norm import targets, V, N, pattern_ok, exact_ok   # noqa: same targets, box and pattern
out = {}
d = K(Fr(1, 100))
for name, mu in targets:
    f = float(mu)
    cand = np.nonzero(pattern_ok(f, V, 1e-6))[0]
    vec = lambda i: [int(x) for x in V[i]]   # Python ints: numpy int64 overflows inside exact arithmetic
    hits = [i for i in cand if exact_ok(mu, vec(i)) and not exact_ok(mu + d, vec(i)) and not exact_ok(mu - d, vec(i))]
    if hits:
        nmin = int(min(N[i] for i in hits)); ex = [tuple(int(x) for x in V[i]) for i in hits if N[i] == nmin][:3]
        check(f'{name}: exact minimum norm {nmin} over {len(cand)} candidates, {len(hits)} exact hits, e.g. {ex[0]}', True)
        out[name] = {'mu': kstr(mu), 'min_norm': nmin, 'examples': ex, 'candidates': int(len(cand)), 'hits': len(hits)}
    else:
        check(f'{name}: no selecting vector in {{-4..4}}^6 ({len(cand)} candidates, all rejected exactly)', 'Golden' in name)
        out[name] = {'mu': kstr(mu), 'min_norm': None, 'candidates': int(len(cand))}
dump('s4x-exact-min-norm.json', out)
