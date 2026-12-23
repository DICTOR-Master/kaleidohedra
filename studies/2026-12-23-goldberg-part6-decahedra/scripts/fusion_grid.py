"""Part VI (23 Dec 2026): grid of members for Goldberg's fusions of two heptahedra into 10-II to 10-VIII. Purpose: look for
ten-faced convex unions of two copies (mirror or direct) of 7-XIII, 7-XIII-0, 7-XIV, 7-XVII sharing a whole face, over a grid of
exact members, since the members of fusion.py gave none. With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as R
from collections import Counter
from fusion import HP, glue_all, key_of, mirror, TARGET10
def grid(key, reps):
    e = next(x for x in HP.ENTRIES if x['key'] == key); G = e['G']; hits = Counter()
    for rep in reps:
        try: P, _, _ = HP.numeric(e['build'], rep)
        except Exception as ex: continue
        pts = [tuple(R(x) for x in p) for p in P.pts]
        for lab, Q in (('mirror', mirror(pts, G)), ('direct', pts)):
            for VU, FU, pr, img in glue_all(pts, Q, G):
                F_, E_, code = key_of(VU, FU)
                if F_ == 10: hits[(lab, f'{E_} {code}', rep)] += 1
    print(f'{key}: {len(reps)} members; ten-faced unions: {len(hits)}')
    for k, v in sorted(hits.items(), key=str)[:40]: print('   ', k[0], k[1], TARGET10.get(k[1], ''), 'at', k[2])
    sys.stdout.flush()
    return len({k[2] for k in hits}), hits
if __name__ == "__main__":
    h = [R(1, 2), R(1), R(3, 2), R(2), R(3)]
    out = []
    out.append(grid('7-XIII', [(H, s, s2) for H in (2, 3, 4) for s in h if s < H for s2 in h if s2 < H]))
    out.append(grid('7-XIII-0', [(H, s) for H in (R(1), R(3, 2), 2, 3, 4) for s in h]))
    out.append(grid('7-XIV', [(g,) for g in (R(1, 4), R(1, 3), R(1, 2), R(2, 3), R(1), R(3, 2), R(2), R(3))]))
    out.append(grid('7-XVII', [(r, s) for r in (R(-1), R(1, 2), R(2), R(3), R(4)) for s in (R(1, 2), R(1), R(2), R(3)) if r != s and r + 2 * s != 0]))
    # the outcome reported in the paper: no ten-faced convex union of two copies on these grids
    print('FINAL ok' if all(not h for _, h in out) else 'FINAL FAIL (a ten-faced union was found: the paper must change)')
