"""Cell-contact rule search, step 1 (Fable for DICTO, 16 Dec 2026): the cell neighbours of each atom as (dk, side, lateral offset),
by the local c/h letters. Purpose: see which letters fix the neighbour set. With Claude (Anthropic). Usage: cc_nbrs.py word1,word2,..."""
import sys, os
from fractions import Fraction as Fr
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); ARGS = sys.argv[1:]; sys.argv = [sys.argv[0], '1']
exec(open(os.path.join(HERE, 'atomcell_exact.py')).read().split('words = words_upto')[0])
env = defaultdict(set)
for w in ARGS[0].split(','):
    nl = 4 * len(w) + 24; seq, p = layers(w, nl)
    def pos(k, i, j, up):
        x0, y0 = SITE[p[k]]; return (x0 + i + Fr(j, 2), y0 + Fr(j, 2), Fr(k, 3) + (Fr(1, 4) if up else 0))
    mid = nl // 2
    for k in range(mid, mid + len(w)):
        for up in (False, True):
            a = pos(k, 0, 0, up); cand = []
            for kk in range(k - 3, k + 4):
                for i in range(-3, 4):
                    for j in range(-3, 4):
                        for uu in (False, True):
                            q = pos(kk, i, j, uu)
                            if q != a and dot(sub(q, a), sub(q, a)) <= Fr(9, 4): cand.append(((kk, i, j, uu), q))
            V, F, H = cell(a, [q for _, q in cand]); summ = defaultdict(int)
            for idx in F:
                d = H[idx][0]; tag = next(t for t, q in cand if sub(q, a) == d)
                t_rel = 2 * (tag[0] - k) + int(tag[3]) - int(up)          # atomic layer difference
                summ[(t_rel, str(dot(d, d)), len(F[idx]))] += 1
            key = (''.join(seq[k - 2:k + 3]), 'U' if up else 'L')
            env[key].add(tuple(sorted(summ.items())))
for key in sorted(env):
    print(key, len(env[key]))
    for s in env[key]: print('    ', ' '.join(f'dt={t}:d2={d}:sides={n} x{c}' for (t, d, n), c in s))
