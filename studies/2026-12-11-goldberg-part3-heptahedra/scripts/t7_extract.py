# 7-VII: the two type-7 block tilings common to all members (p3-blk4): print block, pairing, motions for each member, and the
# pentagon's angles and side e, to read the exact construction (12 Dec 2026; with Claude (Anthropic)). Float.
import sys, pickle, numpy as np
sys.argv = ['t_block.py', '7', '2']
src = open('t_block.py').read(); exec(src[:src.index("if __name__ == '__main__':")])
from scipy.optimize import fsolve
ts = np.linspace(1.7, 3.0, 40)
members = [m for m in (member(7, t) for t in ts) if m is not None]
members = members[:: max(1, len(members) // 5)][:5]
want = None
for mi, (P, ang) in enumerate(members):
    lens = sorted({round(float(np.linalg.norm(P[(i + 1) % 5] - P[i])), 9) for i in range(5)})
    res = {}
    for how, pieces in blocks(P, 2):
        B = boundary(pieces)
        if B is None: continue
        for gens, desc in pairings(B, lens, pieces):
            if grow(pieces, gens, 6.0) == 'tiles': res.setdefault((how, signature(pieces, gens)), (pieces, gens, desc))
    want = set(res) if want is None else want & set(res)
    members[mi] = (P, ang, res)
print('common', len(want))
for K in sorted(want, key=str):
    print('== block', K[0])
    for P, ang, res in members[:2]:
        pieces, gens, desc = res[K]
        print('  angles deg', np.round(np.degrees(ang), 3), 'sides', np.round([np.linalg.norm(P[(i + 1) % 5] - P[i]) for i in range(5)], 4))
        print('  pairing', desc)
        lens = sorted({round(float(np.linalg.norm(P[(i + 1) % 5] - P[i])), 9) for i in range(5)})   # this member's
        Bd = boundary(pieces); keep, Ltot, point, corner_pos = nodes(Bd, lens)
        s0 = keep.index(min(keep, key=lambda q: min(abs(q - c) for c in corner_pos)))
        pos = keep[s0:] + [q + Ltot for q in keep[:s0]] + [keep[s0] + Ltot]
        def label(x):
            X = point(x)
            for a, Y in enumerate(pieces):
                for i, y in enumerate(Y):
                    if np.linalg.norm(X - y) < 1e-6: return f'{"PQ"[a]}{"ABCDE"[i]}'
            for a, Y in enumerate(pieces):
                for i in range(5):
                    u, v = Y[i], Y[(i + 1) % 5]; L = np.linalg.norm(v - u)
                    for l, nm in ((1.0, '1'), (lens[-1] if lens[-1] != 1.0 else lens[0], 'e')):
                        for st, en, sg in ((u, v, ''), (v, u, '-')):
                            if l < L - 1e-6 and np.linalg.norm(X - (st + l * (en - st) / L)) < 1e-6:
                                return f'{"PQ"[a]}{"ABCDE"[i]}{"ABCDE"[(i + 1) % 5]}@{sg}{nm}'
            return '?'
        for it in desc:
            print('     ', it[0], ' '.join(label(pos[q]) for q in it[1:]))
        for g in gens:
            R, t = g; d = np.linalg.det(R); th = np.degrees(np.arctan2(R[1, 0], R[0, 0]))
            fix = None
            if d > 0 and abs(th) > 1e-6: fix = np.linalg.solve(np.eye(2) - R, t)
            print(f'    det {d:+.0f} angle {th:8.3f} t {np.round(t, 4)} centre {None if fix is None else np.round(fix, 4)}')
print('FINAL ok' if want else 'FINAL none')
