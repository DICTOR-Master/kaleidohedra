# Addition 2b (DICTO 8 Dec 2026): twisted bilayer graphene as a Network-Frustruus, exact. With Claude (Anthropic).
# Model: layer A = honeycomb L ∪ (L + δ), L = Z[ω] (ω = e^{2πi/3}, unit bond-lattice vectors 1 and -ω²... we use L = Z + Zω),
# δ = (1 - ω)/3 ... (any vector with ωδ ≡ δ mod L and δ ∉ L: the second sublattice). Layer B = layer A turned by θ about the atom at
# the origin (AA stacking there), above A. Commensurate: e^{iθ} = ζ = α/ᾱ with α = a + bω ∈ Z[ω] (classical; Lopes dos Santos et al.
# 2007, Shallcross et al. 2008/2010, Mele 2010 use the indices (m, r): we take α = (m + r) + mω... and check N against their formula).
# A room = the environment of an atom (both layers, seen from the atom). Two atoms have congruent environments iff a symmetry of the
# bilayer maps one to the other, so room kinds = orbits of atoms under the bilayer's symmetry group: translations of the coincidence
# lattice C = L ∩ ζL, the turn by 120° about the AA atom (ω), and the in-plane half turns that swap the layers (they pair each orbit
# of layer A with one of layer B and fix no atom, as the atoms lie off the mid-plane). So kinds = orbits of layer-A atoms under <C, ω>.
# Exact: elements of Q(ω) as pairs of Fractions; C by Hermite normal form; orbits by union-find over the classes mod C.
# Update 8 Dec (review): when 3 | r the two layers also share a hexagon centre (sixfold axis, Mele's D6 family); its 60° turn is added.
# Controls: (+) N = 4 [L : C] equals the classical count 4(3m² + 3mr + r²) (gcd(r, 3) = 1) or 4(m² + mr + r²/3) (3 | r); the float
# environments of tbg.py (rounded positions) give the same kinds at m = 1, 2 (computed here in floats, compared up to 120° turns);
# (−/+) θ = 0 (AA stacking) must give 1 kind; an incommensurate turn has C = {0} (no common translation).
import sys, itertools, math
from fractions import Fraction as Fr
from math import gcd
import numpy as np
# Q(ω): x + yω, ω² = -1 - ω
def mul(p, q): a, b = p; c, d = q; return (a * c - b * d, a * d + b * c - b * d)
def conj(p): a, b = p; return (a - b, -b)                 # conj(ω) = ω² = -1 - ω
def norm(p): a, b = p; return a * a - a * b + b * b
def inv(p): n = Fr(norm(p)); c = conj(p); return (c[0] / n, c[1] / n)
def sub(p, q): return (p[0] - q[0], p[1] - q[1])
def add(p, q): return (p[0] + q[0], p[1] + q[1])
W = (0, 1)
DELTA = (Fr(1, 3), Fr(2, 3))                             # (1 + 2ω)/3 = i/√3: ω·DELTA - DELTA ∈ L (checked below)

def hnf2(vecs):
    """integer 2D lattice spanned by vecs -> basis ((p, q), (0, r)) with p, r > 0, 0 <= q < r? (upper form on coordinates)"""
    M = [list(v) for v in vecs]
    # column 0: gcd reduction
    rows = [r for r in M]
    def reduce(rows, col):
        piv = None
        while True:
            nz = [r for r in rows if r[col] != 0]
            if len(nz) <= 1: break
            nz.sort(key=lambda r: abs(r[col])); p = nz[0]
            for r in nz[1:]:
                k = r[col] // p[col]; r[0] -= k * p[0]; r[1] -= k * p[1]
        nz = [r for r in rows if r[col] != 0]
        return (nz[0] if nz else None), [r for r in rows if r[col] == 0]
    p, rest = reduce(rows, 0)
    g = 0
    for r in rest: g = gcd(g, abs(r[1]))
    if p[0] < 0: p = [-p[0], -p[1]]
    q = p[1] % g if g else p[1]
    return (p[0], q), (0, g)

def coincidence(zeta):
    """C = L ∩ ζL as an HNF basis in L-coordinates (x, y) <-> x + yω"""
    # ζL spanned by ζ and ζω; L + ζL rational lattice; C = L ∩ ζL. Work with denominators: D·(L ∩ ζL) = DL ∩ DζL (integer lattices)
    g1, g2 = zeta, mul(zeta, W)
    D = 1
    for x in g1 + g2: D = D * x.denominator // gcd(D, x.denominator)
    A = [(D, 0), (0, D)]; B = [(int(g1[0] * D), int(g1[1] * D)), (int(g2[0] * D), int(g2[1] * D))]
    # intersection of two integer lattices: v = A u = B w; solve via kernel of [A | -B] (4 unknowns, 2 equations) by brute HNF on kernel
    # use: v ∈ A-lattice iff coordinates divisible by D; enumerate B-lattice points in a box and keep those in DZ²
    pts = []
    R = 60
    det = abs(B[0][0] * B[1][1] - B[0][1] * B[1][0])
    for i in range(-R, R + 1):
        for j in range(-R, R + 1):
            v = (i * B[0][0] + j * B[1][0], i * B[0][1] + j * B[1][1])
            if v[0] % D == 0 and v[1] % D == 0 and v != (0, 0): pts.append((v[0] // D, v[1] // D))
    if not pts: return None
    b1, b2 = hnf2(pts)
    return b1, b2

def reduce_mod(v, C):
    (p, q), (_, r) = C
    x, y = v                                                # in L-coordinates (Fractions allowed for the δ sublattice: reduce integer part)
    k = math.floor(x / p); x -= k * p; y -= k * q
    k = math.floor(y / r); y -= k * r
    return (x, y)

def kinds(zeta):
    C = coincidence(zeta)
    (p, q), (_, r) = C; idx = p * r                         # [L : C]
    atoms = [(Fr(i), Fr(j)) for i in range(p) for j in range(r)] + [(Fr(i) + DELTA[0], Fr(j) + DELTA[1]) for i in range(p) for j in range(r)]
    key = {reduce_mod(a, C): n for n, a in enumerate(atoms)}
    assert len(key) == 2 * idx
    par = list(range(len(atoms)))
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    fixed = 0
    for n, a in enumerate(atoms):
        b = reduce_mod(mul(W, a), C); m = key[b]
        if m == n: fixed += 1
        par[find(n)] = find(m)
    # further layer-preserving turns: about a common hexagon centre (60°) or a common bond midpoint (180°) of the two layers
    zi = inv(zeta); extra = []
    H6 = (2 * DELTA[0], 2 * DELTA[1])                                   # a hexagon centre of A (2δ)
    BM = [(DELTA[0] / 2, DELTA[1] / 2), mul(W, (DELTA[0] / 2, DELTA[1] / 2)), mul(mul(W, W), (DELTA[0] / 2, DELTA[1] / 2))]
    isint = lambda v: v[0].denominator == 1 and v[1].denominator == 1
    for base, k, rot in [(H6, 6, (Fr(1), Fr(1)))] + [(b_, 2, (Fr(-1), Fr(0))) for b_ in BM]:   # 1 + ω = e^{iπ/3}; −1
        for i in range(p):
            for j in range(r):
                c = (Fr(i) + base[0], Fr(j) + base[1]); cb = mul(zi, c)
                same = any(isint(sub(cb, bb)) for bb in ([H6] if k == 6 else BM))
                if not same: continue
                extra.append((k, c))
                for n, a in enumerate(atoms):
                    img = add(c, mul(rot, sub(a, c))); m = key[reduce_mod(img, C)]
                    par[find(n)] = find(m)
                break
            else: continue
            break
    K = len({find(i) for i in range(len(atoms))})
    return idx, K, fixed, extra

def zeta_mr(m, r):
    """commensurate turn for indices (m, r): the classical angle cos θ = (3m² + 3mr + r²/2)/(3m² + 3mr + r²); found as α/ᾱ with
    α = (m + r) + (2m + r)·(-ω)... we search α among small Eisenstein integers for the exact cos θ"""
    target = Fr(6 * m * m + 6 * m * r + r * r, 2 * (3 * m * m + 3 * m * r + r * r))
    for a in range(-3 * (m + r) - 3, 3 * (m + r) + 4):
        for b in range(-3 * (m + r) - 3, 3 * (m + r) + 4):
            al = (Fr(a), Fr(b))
            if norm(al) == 0: continue
            z = mul(al, inv(conj(al)))
            # cos θ = Re ζ = x - y/2 for ζ = x + yω; take the turn with sin θ > 0 (y > 0)
            if z[0] - z[1] / 2 == target and z[1] > 0: return z, (a, b)
    raise RuntimeError('no α')

out, ok = [], True
assert sub(mul(W, DELTA), DELTA)[0].denominator == 1 and sub(mul(W, DELTA), DELTA)[1].denominator == 1
idx0, K0, f0, x0 = kinds((Fr(1), Fr(0)))
out.append(f'control θ = 0 (AA stacking): [L:C] = {idx0}, kinds = {K0} (must be 1: the sixfold turn about a common hexagon centre exchanges the sublattices)'); ok &= K0 == 1
rows = []
for m in range(1, 9):
    for r in range(1, 7):
        if gcd(m, r) != 1: continue
        z, al = zeta_mr(m, r)
        idx, K, fx, ext = kinds(z)
        Ncl = 4 * (3 * m * m + 3 * m * r + r * r) if r % 3 else 4 * (m * m + m * r + r * r // 3)
        th = math.degrees(math.acos(float(z[0] - z[1] / 2)))
        rows.append((m, r, th, 4 * idx, Ncl, K, fx, sorted({k for k, c in ext})))
        ok &= 4 * idx == Ncl
for m, r, th, N, Ncl, K, fx, ext in rows:
    pred = Fr(N + 8, 6) if r % 3 else Fr(N + 8, 12)
    out.append(f'(m, r) = ({m}, {r}): θ = {th:.4f}°, N = {N} (classical {Ncl}), room kinds {K}; extra turns about common centres of order '
               f'{ext or "none"}; {"(N + 8)/6" if r % 3 else "(N + 8)/12"} = {pred}')
    ok &= pred == K and ((6 in ext) == (r % 3 == 0)) and set(ext) <= {2, 6}
r1 = [(m, K) for m, r, th, N, Ncl, K, fx, ext in rows if r == 1]
form = all(K == 2 * m * m + 2 * m + 2 for m, K in r1)
out.append(f'r = 1 family: kinds = 2m² + 2m + 2 for m = 1..8: {form}'); ok &= form
# float cross-check against tbg.py-style environments (rounded positions of all atoms within radius 2.6, both layers), compared up to
# turns by 120° (3 ∤ r) or 60° (3 | r) about the atom
def float_kinds(m, r, R=16):
    z, al = zeta_mr(m, r)
    w = np.exp(2j * np.pi / 3); zc = complex(float(z[0]), 0) + float(z[1]) * w
    d = complex(float(DELTA[0]), 0) + float(DELTA[1]) * w
    A = [i + j * w + s for i in range(-R, R + 1) for j in range(-R, R + 1) for s in (0, d)]
    B = [zc * p for p in A]
    allp = np.array([(p.real, p.imag, 0.0) for p in A] + [(p.real, p.imag, 1.0) for p in B])
    envs = set(); nt = 3 if r % 3 else 6
    for p in A:
        if abs(p) > R * 0.4: continue
        q = allp - np.array([p.real, p.imag, 0]); q = q[np.linalg.norm(q, axis=1) < 2.6]
        best = None
        for k in range(nt):
            c, s = math.cos(2 * math.pi * k / nt), math.sin(2 * math.pi * k / nt)
            rq = np.c_[c * q[:, 0] - s * q[:, 1], s * q[:, 0] + c * q[:, 1], q[:, 2]]
            t = tuple(sorted(tuple(np.round(v, 4) + 0.0) for v in rq)); best = t if best is None or t < best else best
        envs.add(best)
    return len(envs)
exact = {(m, r): K for m, r, th, N, Ncl, K, fx, ext in rows}
for m, r in ((1, 1), (2, 1), (1, 3), (2, 3)):
    fk = float_kinds(m, r); out.append(f'float cross-check (m, r) = ({m}, {r}): {fk} environment kinds (exact {exact[(m, r)]})'); ok &= fk == exact[(m, r)]
print('\n'.join(out))
print('FINAL ok' if ok else 'FINAL FAIL')
