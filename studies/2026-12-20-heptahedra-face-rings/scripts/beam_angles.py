# Beam angles round a corner axis (20 Dec 2026, DICTO: "so the first part of the DICTO icosahedron sequence should be 0, 72, 144,
# 216, 288, 360"; "my cut was from counting round the beams of my model at the very centre closest to central nodes, just select
# the most logical to reflect that kind of count"; earlier "counting upwards a few degrees at a time getting infinitely smaller
# divisions"; with Claude (Anthropic)).
# PURPOSE: pilot data. Axis from the centre through one corner of the solid. Nodes = vertices of the cut pieces (body + shells
# 1..7, construction of layer2.py / shells_deep.py, unchanged); beams = piece edges. Each node off the axis has an azimuth round
# the axis (0..360, measured from a fixed body node nearest the axis). Rings three ways: (a) by shell (vertices of the pieces of
# shell n), (b) by distance from the centre (spheres), (c) the beams AT the centre (edges of the body pieces that end at the
# centre), grouped by their angle from the axis (cones). For each ring: distinct azimuths (exact forms), gaps, smallest gap,
# whether the set contains the previous ring's set. Checks: symmetry (each ring's set is invariant under the axis rotation of the
# solid's corner order), exact identification of every angle, azimuths recomputed at 50 digits for the first rings.
# Usage: python3 beam_angles.py MAXSHELL -> beams.json
import sys, json, itertools, numpy as np
from fractions import Fraction
from mpmath import mp, mpf, atan2 as matan2, pi as mpi
exec(open('layer2.py').read().split('def spawn')[0])
mp.dps = 50
def spawn(pieces):
    return [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in pieces for m in (1, 2, 3)]
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
S5 = 5 ** 0.5
_D = np.arange(1, 401)[:, None]; _B = np.arange(-80, 81)[None, :]
def q5(x, tol=1e-9):
    """x -> (a, b, d) with x = (a + b sqrt5)/d (smallest d, then smallest |b|), or None"""
    A = np.round(x * _D - _B * S5); ok = np.abs((A + _B * S5) / _D - x) < tol
    if not ok.any(): return None
    i, j = np.argwhere(ok)[np.lexsort((np.abs(np.argwhere(ok)[:, 1] - 80), np.argwhere(ok)[:, 0]))][0]
    return int(A[i, j]), int(_B[0, j]), int(_D[i, 0])
def q5s(a, b, d):
    inner = f"{a}" if b == 0 else f"{a}{'+' if b > 0 else '-'}{'' if abs(b) == 1 else abs(b)}√5"
    return inner if d == 1 else (f"({inner})/{d}" if b else f"{Fraction(a, d)}")
def exact_az(th):
    """azimuth in degrees -> exact label: rational degrees, or k·3° ± arctan √q with q in Q(√5) (k·3° covers 18, 30, 36, 45, 60, 72)"""
    for d in range(1, 361):
        n = round(th / 180 * d)
        if abs(n / d * 180 - th) < 1e-7: return f"{float(Fraction(n, d) * 180):g}°"
    best = None
    for k in range(0, 121):
        p = th - 3 * k
        if abs(p) >= 90 or abs(p) < 1e-9: continue
        r = q5(np.tan(np.radians(abs(p))) ** 2)
        if r and (best is None or (abs(p) > 45, r[2], abs(r[1]), abs(p)) < best[0]):
            best = ((abs(p) > 45, r[2], abs(r[1]), abs(p)), f"{3 * k}° {'+' if p > 0 else '−'} arctan√({q5s(*r)})")
    return best[1] if best else f"{th:.9f}° (not identified)"
def cluster(a, tol=1e-6):
    a = np.sort(np.asarray(a) % 360); out = []
    for x in a:
        if out and x - out[-1][-1] < tol: out[-1].append(x)
        else: out.append([x])
    if len(out) > 1 and out[0][0] + 360 - out[-1][-1] < tol: out[0] = out.pop() + out[0]
    v = [float(np.mean([y - 360 if (y > 180 and min(g) < 180) else y for y in g]) % 360) for g in out]   # groups across 0° averaged across the wrap
    return np.array([0.0 if abs(x - 360) < tol or abs(x) < tol else x for x in v])
ORDER = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
FOLD = {'dodecahedron': 3, 'icosahedron': 5, 'cube': 3, 'tetrahedron': 3, 'octahedron': 4}
MAXN = int(sys.argv[1]); S = solids(); res = {}; allok = True
for nm in ORDER:
    body = [(np.array(T, float), np.zeros(3)) for T in S[nm]]
    corners = np.unique(np.round(np.vstack([T[1:] for T, _ in body]), 9), axis=0)
    R = max(np.linalg.norm(corners, axis=1))
    vtx = [c for c in corners if abs(np.linalg.norm(c) - R) < 1e-9]           # corners of the solid (not face centres)
    A = np.array(sorted(vtx, key=lambda v: tuple(-v))[0])
    raw = np.vstack([T[1:] for T, _ in body]); A = raw[np.argmin(np.linalg.norm(raw - A, axis=1))]   # unrounded corner (a rounded axis tilts by 1e-10)
    ax = A / np.linalg.norm(A)
    layers = [body]; have = {key(*p) for p in body}
    for d in range(1, MAXN + 1):
        nxt = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]
        have |= {key(*p) for p in nxt}; layers.append(nxt)
    def nodes_of(layer):   # distinct nodes, kept unrounded (rounding only to find duplicates) so near-axis azimuths stay accurate
        P = np.vstack([cut(list(T)) + t for T, t in layer]); _, i = np.unique(np.round(P, 8), axis=0, return_index=True); return P[np.sort(i)]
    N0 = nodes_of(body)
    perp = lambda P: P - np.outer(P @ ax, ax)
    pd = np.linalg.norm(perp(N0), axis=1); off = pd > 1e-6
    cand = np.where(off & (pd < pd[off].min() + 1e-7))[0]; i0 = cand[np.argmax(N0[cand] @ ax)]   # body node nearest the axis, on the corner's side
    e1 = perp(N0[i0:i0 + 1])[0]; e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
    def az(P):
        return np.degrees(np.arctan2(P @ e2, P @ e1)) % 360
    def ring(P, label):
        pp = np.linalg.norm(perp(P), axis=1); on = P[pp <= 1e-6]; offP = P[pp > 1e-6]
        a = np.sort(cluster(az(offP))) if len(offP) else np.array([])
        gaps = np.diff(np.r_[a, a[:1] + 360]) if len(a) else np.array([])
        lab = [exact_az(x) for x in a] if len(a) <= 60 else ['not attempted'] * len(a)
        rot = np.sort(cluster(a + 360 / FOLD[nm])); sym = len(rot) == len(a) and bool(np.all(np.abs(rot - a) < 1e-5))
        return dict(ring=label, nodes=int(len(P)), on_axis=[float(x) for x in on @ ax], n_angles=int(len(a)), angles=[float(x) for x in a],
                    exact=lab, smallest_gap=float(gaps.min()) if len(gaps) else None, symmetric=bool(sym), min_off_axis=float(pp[pp > 1e-6].min()) if (pp > 1e-6).any() else None,
                    unidentified=sum('not identified' in s for s in lab))
    # (a) by shell
    A_rings = [ring(nodes_of(layers[d]), f"shell {d}") for d in range(MAXN + 1)]
    # (b) by distance from the centre (all nodes up to the last shell, spheres with radius below the last shell's reach)
    ALL = np.vstack([nodes_of(L) for L in layers]); _, ii = np.unique(np.round(ALL, 8), axis=0, return_index=True); ALL = ALL[np.sort(ii)]; r2 = np.round(np.einsum('ij,ij->i', ALL, ALL), 7)
    radii = np.unique(r2); B_rings = []
    for k, rr in enumerate(radii[:12]):
        lab = q5(float(rr), tol=1e-6); B_rings.append(ring(ALL[r2 == rr], f"r² = {q5s(*lab) if lab else rr}"))
    # (c) beams at the centre: body piece edges with one end at the centre, grouped by angle from the axis
    ends = []
    for T, t in body:          # the beam from the centre corner T0 towards corner Tx ends at the cut point 2/3 Tx + 1/3 T0
        for x in (1, 2, 3): ends.append(1 / 3 * np.array(T[0]) + 2 / 3 * np.array(T[x]))
    E = np.unique(np.round(np.array(ends), 9), axis=0); pol = np.round(np.degrees(np.arccos(np.clip(E @ ax / np.linalg.norm(E, axis=1), -1, 1))), 6)
    C_rings = [ring(E[pol == p], f"cone {p:.4f}°") for p in np.unique(pol)]
    for rl in (A_rings, B_rings, C_rings):
        for k, r in enumerate(rl):
            prev = rl[k - 1]['angles'] if k else []
            r['contains_previous'] = bool(k) and set(np.round(prev, 5)) <= set(np.round(r['angles'], 5))
            allok &= r['symmetric']
    # 50-digit recheck of the cone ring azimuths
    for r, p in zip(C_rings, np.unique(pol)):
        for P in E[pol == p]:
            if np.linalg.norm(perp(P[None])[0]) < 1e-7: continue
            hi = float((matan2(mpf(float(P @ e2)), mpf(float(P @ e1))) * 180 / mpi) % 360)
            assert min(abs(hi - a) % 360 for a in r['angles'] + [360]) < 1e-6
    res[nm] = dict(axis=ax.tolist(), e1=e1.tolist(), e2=e2.tolist(), fold=FOLD[nm], shells=A_rings, spheres=B_rings, cones=C_rings,
                   proj={f"{d}": (np.c_[nodes_of(layers[d]) @ e1, nodes_of(layers[d]) @ e2, nodes_of(layers[d]) @ ax]).round(6).tolist() for d in range(min(MAXN, 3) + 1)},
                   centre_beams=(np.c_[E @ e1, E @ e2, E @ ax]).round(6).tolist())
    for lab, rl in (('shells', A_rings), ('spheres', B_rings), ('cones', C_rings)):
        for r in rl[:8]:
            print(f"PROGRESS {(ORDER.index(nm) + 1) / 5:.2f} {nm} {lab} {r['ring']}: {r['n_angles']} angles, smallest gap {r['smallest_gap']}, "
                  f"contains previous {r['contains_previous']}, on axis {len(r['on_axis'])}, nearest off-axis {r['min_off_axis']}, symmetric {r['symmetric']}, unidentified {r['unidentified']}"
                  + (f"  {r['exact']}" if r['n_angles'] <= 12 else ''), flush=True)
# the test of the reading (DICTO): round the icosahedron's corner axis the centre beams nearest the axis stand at 0, 72, 144, 216, 288
ic = [r for r in res['icosahedron']['cones'] if r['n_angles']][0]
itest = ic['exact'] == ['0°', '72°', '144°', '216°', '288°']
print("icosahedron test: first cone of centre beams at", ic['exact'], "->", itest); allok &= itest
json.dump(res, open('beams.json', 'w'))
print("checks: every ring symmetric under the corner rotation, the icosahedron test:", allok)
print("FINAL ok" if allok else "FINAL FAIL")
