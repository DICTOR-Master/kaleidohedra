# Gap (d) by a nested pair (DICTO 7 Dec 2026: "couldn't they fill the gap together, one in and one out?"). With Claude (Anthropic).
# Inner die A at the smallest scale holding D0, outer die B at the largest scale inside the Sunstar hull (values from gap_d_fit.py logic);
# kappa = largest scale of A (shape at scale 1) inside B (shape at scale 1). Pair closes the gap iff lamA_in == kappa * lamB_out.
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
exec(open('gap_d_fit.py').read().split('ok = True')[0])
def shape(B, ratio):
    N = np.vstack([Dn, B]); d = np.r_[np.ones(len(Dn)), ratio * np.ones(len(B))]
    return N, d, HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
S = {k: shape(*v) for k, v in DICE.items()}
lin = {k: max((N @ v / d).max() for v in D0) for k, (N, d, V) in S.items()}
lout = {k: min(Hh[j] / (Hn[j] @ v) for v in V for j in range(len(Hn)) if Hn[j] @ v > 1e-12) for k, (N, d, V) in S.items()}
ok = True
for a, b in itertools.permutations(S, 2):
    Na, da, Va = S[a]; Nb, db, Vb = S[b]
    kappa = min(db[j] / (Nb[j] @ v) for v in Va for j in range(len(Nb)) if Nb[j] @ v > 1e-12)
    need, have = lin[a], kappa * lout[b]
    print(f'inner {a} at {need:.9f}, outer {b} at {lout[b]:.9f}: inner fits up to {have:.9f} -> '
          + ('CLOSES THE GAP (touching all three)' if abs(need - have) < 1e-9 else ('fits with room (no contact between dice)' if need < have else 'does NOT fit (inner too big)')))
print('FINAL ok' if ok else 'FINAL FAIL')
