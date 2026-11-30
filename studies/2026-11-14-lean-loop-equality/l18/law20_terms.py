# PILOT for l = 20 (1 Dec 2026, DICTO "yes start the length 20 pilot now"; with Claude (Anthropic)), generalised from law18_terms.py:
# Theorem 5 (b) at l = 18 through the Lean pipeline's own definitions (30 Nov 2026, with Claude (Anthropic)).
# For a flip at bilayer 0 (sigma(0) = 0, centre c = (0, 0)) the change at a root-side site v is minus the sum, over the shape
# classes Z, of shapeValRS(6, 8) + shapeValRS(8, 6) (Lean: flip_change, sumWc_18_iff, sum18_regroup, shape_sum18, G18_complete).
# Here every definition is mirrored from the Lean library: arcList (paths of i edges from upA k b to upA k a through far atoms,
# no repeats), meetCountL, wRootL with typB, wRL through the mirror (mirS, mirA), aFL with the half-turn p -> c - p, shapeValRS,
# Z = the nrm classes of the anchored candidates (candQuadsN with L = [2, 4], n = 6 and L = [2, 4, 6], n = 8) and their
# half-turns. Letters: root a1 = sigma(-1), a2 = sigma(-2); far b1 = sigma(1), b2 = sigma(2); all others 0.
# Check: the change equals #102's law -c * (h0' - h0), h0 = [sigma(1) = sigma(-1)], with c = 42 (lower atom, bilayer 0),
# 24 (lower, -1), 30 (upper, -1), 12 (upper, -2), 0 otherwise, for all 4 x 4 letter patterns and all root-side kinds of v.
import itertools, sys
from functools import lru_cache
SV = [(1, 1), (-2, 1), (1, -2), (-1, -1), (2, -1), (-1, 2)]

def make(sig):
    def site(a): j, x, y, u = a; s = sig(j); return x % 3 == s and y % 3 == s
    def nbrs(w):
        j, x, y, u = w
        cand = [(j, x, y, 1 - u)] + [(j + 1, x + dx, y + dy, 0) for dx, dy in SV] + [(j - 1, x - dx, y - dy, 1) for dx, dy in SV]
        out = []
        for z in cand:
            if not (site(w) and site(z)): continue
            j2, x2, y2, u2 = z
            if j == j2 and (x, y) == (x2, y2) and u != u2: out.append(z)
            elif j2 == j + 1 and u == 1 and u2 == 0 and (x2 - x, y2 - y) in SV: out.append(z)
            elif j == j2 + 1 and u2 == 1 and u == 0 and (x - x2, y - y2) in SV: out.append(z)
        return out
    far = lambda a: a[0] > 0 or (a[0] == 0 and a[3] == 1)
    @lru_cache(maxsize=None)
    def ext(n, p):
        if n == 0: return [p]
        return [l for x in nbrs(p[0]) if far(x) and x not in p for l in ext(n - 1, (x,) + p)]
    @lru_cache(maxsize=None)
    def arcs(a, b, i):   # arcList sig 0 a b i, as tuples newest first (head = upA 0 a)
        return [l for l in ext(i, ((0, b[0], b[1], 1),)) if l[0] == (0, a[0], a[1], 1)]
    return ext, arcs

def meetC(arcs, a, b, c, d, n):
    return sum(1 for i in range(n + 1) for l1 in arcs(a, b, i) for l2 in arcs(c, d, n - i) if set(l1) & set(l2))

def wroot(arcs, a, b, c, d, n, w):
    t = 0
    for i in range(n + 1):
        for l1 in arcs(a, b, i):
            for l2 in arcs(c, d, n - i):
                if set(l1) & set(l2): continue
                t += sum(1 for y in l1 + l2 if y[0] == w[0] and y[3] == w[3] and (y[1] - w[1]) % 3 == 0 and (y[2] - w[2]) % 3 == 0)
    return t

def nrm(P):
    sx = sum(p[0] for p in P); sy = sum(p[1] for p in P)
    fx, fy = -(sx // 12), -(sy // 12)
    return frozenset((p[0] + 3 * fx, p[1] + 3 * fy) for p in P)

def classes(ext, n, L):
    Z = set(); b0 = (0, 0)
    offs = range(-OFF, OFF + 1)
    for i in L:
        L1 = [l for l in ext(i, ((0, 0, 0, 1),)) if l[0][0] == 0 and l[0][3] == 1]
        for f in [(b0[0] + dx, b0[1] + dy) for dx in offs for dy in offs if dx % 3 == 0 and dy % 3 == 0]:
            L2 = [l for l in ext(n - i, ((0, f[0], f[1], 1),)) if l[0][0] == 0 and l[0][3] == 1]
            for l1 in L1:
                s1 = set(l1)
                for l2 in L2:
                    if not (s1 & set(l2)): continue
                    q = ((l1[0][1], l1[0][2]), b0, (l2[0][1], l2[0][2]), f)
                    if len(set(q)) < 4: continue
                    Z.add(nrm(q)); Z.add(nrm([(-p[0], -p[1]) for p in q]))
    return Z

def shapeVal(arcsR, arcsF, v, r, s, P):
    p1, p2, p3, p4 = P
    ms = [(p1, p2, p3, p4), (p1, p3, p2, p4), (p1, p4, p2, p3)]
    vm = (-v[0], v[1], v[2], 1 - v[3])                                   # mirA v
    wR = [wroot(arcsR, m[0], m[1], m[2], m[3], r, vm) for m in ms]
    neg = lambda p: (-p[0], -p[1])
    aF = [meetC(arcsF, neg(m[0]), neg(m[1]), neg(m[2]), neg(m[3]), s) - meetC(arcsF, m[0], m[1], m[2], m[3], s) for m in ms]
    return wR[0] * (aF[1] + aF[2]) + wR[1] * (aF[0] + aF[2]) + wR[2] * (aF[0] + aF[1])


import os, time
OFF = int(os.environ.get('OFF', '20'))
L20 = 20
# side splits (r root, s far) with r + s = l - 4, both >= 6 (at 18 only (6,8), (8,6) survive: minimal-root and short-far terms vanish);
# EXTRA=1 also evaluates the (4, s) and (r, 4) terms to confirm they vanish at 20.
SPL = [(6, 10), (8, 8), (10, 6)] + ([(4, 12), (12, 4)] if os.environ.get('EXTRA') else [])
ZERO = os.environ.get('SPLITS')                          # ZERO mode: only the given splits, whose sum must vanish (e.g. SPLITS="4,12;12,4")
if ZERO: SPL = [tuple(map(int, x.split(','))) for x in ZERO.split(';')]
LAW = {(0, 0): 204, (-1, 0): 12, (-1, 1): 114, (-2, 1): 30}     # #102 Theorem 5 (b), l = 20: 30, 114, 204, 12 at h_{k-2..k+1}
kinds = [(j, u) for j in (0, -1, -2, -3) for u in (0, 1) if not (j == 0 and u == 1)]
PATS = [(1, 0), (1, 2), (2, 0), (2, 1)]
FAR = [tuple(map(int, x.split(','))) for x in os.environ['FAR'].split(';')] if os.environ.get('FAR') else PATS
ROOT = [tuple(map(int, x.split(','))) for x in os.environ['ROOT'].split(';')] if os.environ.get('ROOT') else PATS
KIND = [tuple(map(int, x.split(','))) for x in os.environ['KIND'].split(';')] if os.environ.get('KIND') else kinds
ok = True; nZ = {}; t0 = time.time()
for b1, b2 in FAR:
    sigF = lambda j, b1=b1, b2=b2: {1: b1, 2: b2}.get(j, 0)
    extF, arcsF = make(sigF)
    Z = set()
    for n in sorted({s for _, s in SPL} | {6}):
        Z |= classes(extF, n, list(range(2, n, 2)))
    nZ[(b1, b2)] = len(Z); print(f"far {b1}{b2}: {len(Z)} classes ({time.time() - t0:.0f} s)", flush=True)
    for a1, a2 in ROOT:
        sigR = lambda j, a1=a1, a2=a2: {1: a1, 2: a2}.get(j, 0)
        _, arcsR = make(sigR)
        h0 = int(b1 == a1); h0n = int((-b1) % 3 == a1)
        for j, u in KIND:
            s_ = {0: 0, -1: a1, -2: a2, -3: 0}[j]
            v = (j, s_, s_, u)
            parts = {rs: sum(shapeVal(arcsR, arcsF, v, rs[0], rs[1], tuple(sorted(S))) for S in Z) for rs in SPL}
            change = -sum(parts.values())
            want = 0 if ZERO else -LAW.get((j, u), 0) * (h0n - h0)
            good = change == want; ok &= good
            print(f"far {b1}{b2} root {a1}{a2} v=(bilayer {j}, {'upper' if u else 'lower'}): change {change:6d}, law {want:6d}  parts {parts}  ({time.time() - t0:.0f} s)",
                  "" if good else "  MISMATCH", flush=True)
print("classes per far pattern:", nZ)
print("FINAL ok" if ok else ("FINAL FAIL (the split terms do not vanish)" if ZERO else "FINAL FAIL (change differs from #102's law at 20)"))
