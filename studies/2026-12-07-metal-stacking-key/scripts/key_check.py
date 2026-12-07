# Full check of the proposed metal key (DICTO 7 Dec 2026, parent-paper child): RD with its six equatorial (in-plane) rhombi MARKED; TRD as is
# (its in-plane faces are trapezoids). Unmarked between-layer rhombi may meet freely. Question: can a cell attached on an unmarked rhombus
# have a layer direction different from its neighbour's (a tilted layer)? For every pair (A face f, B face g), unmarked rhombi, and every
# isometry taking g onto f with B on the far side (proper and improper: both cells are achiral), compare B's layer normal with A's.
# With Claude (Anthropic). Float. Control: the real stacking contacts must all appear among the allowed placements.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
def cell(seq, i):
    a1, a2 = np.array([1, 0, 0.]), np.array([.5, 3 ** .5 / 2, 0.]); POS = {'A': np.zeros(3), 'B': (a1 + a2) / 3, 'C': 2 * (a1 + a2) / 3}; dz = (2 / 3) ** .5
    P = np.array([POS[X] + m * a1 + n * a2 + np.array([0, 0, k * dz]) for k, X in enumerate(seq) for m, n in itertools.product(range(-3, 4), repeat=2)])
    c = POS[seq[i]] + np.array([0, 0, i * dz]); Q = P[(np.linalg.norm(P - c, axis=1) < 1.9) & (np.linalg.norm(P - c, axis=1) > 1e-9)] - c
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2; V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; F = []
    for q, (n, h) in enumerate(zip(N, d)):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-8], 9), axis=0)
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u)
        F.append(dict(n=n, poly=on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))], inplane=abs(Q[q][2]) < 1e-9))
    return F
RD = cell(list('ABCABCABC'), 4); TRD = cell(list('ABABABABA'), 4)
def label(F, kind):
    for f in F: f['mark'] = 'M' if (kind == 'RD' and f['inplane']) else ('T' if len(f['poly']) == 4 and kind == 'TRD' and f['inplane'] else 'U')
    return F
CELLS = {'RD': label(RD, 'RD'), 'TRD': label(TRD, 'TRD')}
Z = np.array([0, 0, 1.])
def isometries(P, Q):
    # all isometries mapping polygon Q's corners onto P's corners in reversed cyclic order (faces meet with opposite normals), proper or improper
    out = []; k = len(P)
    for r in range(k):
        for rev in (True, False):
            idx = [((r - i) % k) if rev else ((r + i) % k) for i in range(k)]
            A = Q - Q.mean(0); B = P[idx] - P.mean(0); H = A.T @ B; U, S, Vt = np.linalg.svd(H); R = Vt.T @ U.T
            for Rx in (R, Vt.T @ np.diag([1, 1, -1]) @ U.T):
                if np.allclose(A @ Rx.T, B, atol=1e-7): out.append((Rx, P.mean(0) - Rx @ Q.mean(0)))
    return out
tilts = 0; allowed = 0
for (ka, FA), (kb, FB) in itertools.product(CELLS.items(), repeat=2):
    for f in FA:
        if f['mark'] != 'U': continue
        for g in FB:
            if g['mark'] != 'U' or len(g['poly']) != len(f['poly']): continue
            for R, t in isometries(f['poly'], g['poly']):
                if (R @ g['n']) @ f['n'] > -1 + 1e-6: continue                      # B must lie on the far side
                allowed += 1; nB = R @ Z
                if abs(abs(nB @ Z) - 1) > 1e-6: tilts += 1
print(f'placements on unmarked rhombi allowed: {allowed}; with a TILTED layer direction: {tilts}')
print('FINAL ok' if allowed > 0 else 'FINAL FAIL')
# Second mark: on every between-layer rhombus, a dot at the corner nearest the cell's pole axis (largest |z|). Rule (a): dots coincide;
# rule (b): a dot meets the opposite acute corner (dot meets no dot). Count tilts and the legal (untilted) placements kept, by cell pair.
def dot_corner(f): return f['poly'][int(np.argmax(np.abs(f['poly'][:, 2])))]
def opp_corner(f):
    P = f['poly']; i = int(np.argmax(np.abs(P[:, 2]))); return P[(i + 2) % 4]
for rule in ('a', 'b'):
    tl = 0; kept = {}
    for (ka, FA), (kb, FB) in itertools.product(CELLS.items(), repeat=2):
        for f in FA:
            if f['mark'] != 'U': continue
            for g in FB:
                if g['mark'] != 'U' or len(g['poly']) != len(f['poly']): continue
                for R, t in isometries(f['poly'], g['poly']):
                    if (R @ g['n']) @ f['n'] > -1 + 1e-6: continue
                    img = R @ dot_corner(g) + t; target = dot_corner(f) if rule == 'a' else opp_corner(f)
                    if np.linalg.norm(img - target) > 1e-6: continue
                    if abs(abs((R @ Z) @ Z) - 1) > 1e-6: tl += 1
                    else: kept[(ka, kb)] = kept.get((ka, kb), 0) + 1
    print(f'rule ({rule}): tilted placements left {tl}; untilted placements kept by cell pair {kept}')
