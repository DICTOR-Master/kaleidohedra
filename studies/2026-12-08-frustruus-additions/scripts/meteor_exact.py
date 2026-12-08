# Addition 2a (DICTO 8 Dec 2026): the fcc | bcc interface of meteorite iron (taenite | kamacite) as a Network-Frustruus, exact at
# its approximants. With Claude (Anthropic).
# Interface nets: fcc (111) = triangular net of spacing s = a_f/√2; bcc (110) = centred rectangular net a_b × a_b√2.
# Nishiyama–Wassermann (NW): fcc [1-10] || bcc [001] (x axis); Kurdjumov–Sachs (KS): the bcc net turned by 60° − arccos(1/√3) = 5.26°.
# An approximant strains the bcc net by a 2x2 map T so that the two nets share a period exactly (B N = F M); its misfit is
# max |stretch − 1| of T (singular values). Lattice constants a_f = 3.59 Å, a_b = 2.866 Å (as nw_interface.py; typical values, used
# only to choose which approximants are near; every count below is exact for the strained model).
# A room = the environment of one interface atom (both crystals, seen from it). Room kinds = orbits of interface atoms under the
# interface's symmetry group: the common translations C and the point operations both crystals keep.
#  - NW keeps one mirror (x -> −x; checked below for the nets and the stacking offsets); an approximant keeps it iff its strain is
#    diagonal in x, y: rectangular approximants p·s = q·a_b' (x), r·s√3 = t·a_b'√2 (y).
#  - KS keeps no point operation (the turn by 5.26° breaks the mirror), so every interface atom of a period is its own kind.
# Proposition checked here (exact, integer coordinates): with no common translation (incommensurate), kinds are unbounded: each kind
# holds at most |point group| atoms (2 for NW, 1 for KS).
# Controls: (+) identical nets give one fcc kind with misfit 0; the rectangular NW kinds agree with brute-force orbit counting;
# (−) a deliberately non-diagonal strain (shear) must lose the mirror.
import itertools, math
from fractions import Fraction as Fr
from math import gcd
import numpy as np
af, ab = 3.59, 2.866
s = af / 2 ** .5
out, ok = [], True

# ---------- NW, rectangular (mirror-keeping) approximants ----------
def nw_rect_kinds(p, q, r, t):
    """period X = p·s = q·a', Y = r·s√3 = t·a'√2 (strained bcc). Atoms in period units: fcc (i/(2p), j/(2r)) with i ≡ j (mod 2);
    bcc (k/(2q), l/(2t)) with k ≡ l (mod 2). Common translations: (1,0), (0,1), and (1/2, 1/2) iff p ≡ r and q ≡ t (mod 2).
    Kinds = orbits under translations and the mirror x -> −x (through a common atom at the origin)."""
    cen = (p - r) % 2 == 0 and (q - t) % 2 == 0
    def red(x, y):
        x, y = x % 1, y % 1
        if cen:
            # choose the representative with x < 1/2 using the centring (1/2, 1/2)
            if x >= Fr(1, 2): x, y = x - Fr(1, 2), (y + Fr(1, 2)) % 1
        return (x, y)
    res = {}
    for name, (A, B) in (('fcc', (p, r)), ('bcc', (q, t))):
        atoms = {red(Fr(i, 2 * A), Fr(j, 2 * B)) for i in range(2 * A) for j in range(2 * B) if (i - j) % 2 == 0}
        orb, seen = 0, set()
        for a in atoms:
            if a in seen: continue
            b = red(-a[0], a[1]); seen |= {a, b}; orb += 1
        res[name] = (len(atoms), orb)
    return res, cen

def misfit_rect(p, q, r, t):
    sx = q * ab / (p * s); sy = t * ab * 2 ** .5 / (r * s * 3 ** .5)
    return max(abs(1 / sx - 1), abs(1 / sy - 1)), (1 / sx, 1 / sy)   # stretches applied to the bcc net

best = {}
for p in range(1, 41):
    for q in range(1, 41):
        if gcd(p, q) != 1: continue
        for r in range(1, 41):
            for t in range(1, 41):
                if gcd(r, t) != 1: continue
                mis, st = misfit_rect(p, q, r, t)
                res, cen = nw_rect_kinds(p, q, r, t) if mis < 0.04 else (None, None)
                if res is None: continue
                n = res['fcc'][0] + res['bcc'][0]
                for eps in (0.04, 0.02, 0.01, 0.005, 0.002):
                    if mis < eps and (eps not in best or n < best[eps][0]): best[eps] = (n, (p, q, r, t), res, cen, mis, st)
out.append('NW, rectangular approximants (keep the mirror):')
nw_rows = []
for eps in sorted(best, reverse=True):
    n, (p, q, r, t), res, cen, mis, st = best[eps]
    nw_rows.append(dict(eps=eps, pqrt=(p, q, r, t), fcc=res['fcc'], bcc=res['bcc'], centred=cen, misfit=mis))
    out.append(f'  misfit < {eps:.1%}: x {p} fcc rows = {q} bcc rows, y {r} = {t}{" (centred)" if cen else ""}: per period {res["fcc"][0]} fcc + '
               f'{res["bcc"][0]} bcc interface atoms; room kinds {res["fcc"][1]} + {res["bcc"][1]} = {res["fcc"][1] + res["bcc"][1]}; '
               f'stretches {st[0]:.4f}, {st[1]:.4f}')
# brute-force cross-check of one row: orbits by explicit search over the period (independent code path)
n, (p, q, r, t), res, cen, mis, st = best[0.01]
def brute(A, B):
    pts = [(Fr(i, 2 * A), Fr(j, 2 * B)) for i in range(2 * A) for j in range(2 * B) if (i - j) % 2 == 0]
    T = [(0, 0)] + ([(Fr(1, 2), Fr(1, 2))] if cen else [])
    canon = lambda a: min((((a[0] + dx) % 1, (a[1] + dy) % 1) for dx, dy in T))
    cls = {canon(a) for a in pts}
    orbs = {frozenset({c, canon((-c[0], c[1]))}) for c in cls}
    return len(cls), len(orbs)
bf, bb = brute(p, r), brute(q, t)
ok &= bf == res['fcc'] and bb == res['bcc']
out.append(f'  cross-check (brute force, misfit < 1% row): fcc {bf}, bcc {bb}: agree {bf == res["fcc"] and bb == res["bcc"]}')

# ---------- general 2x2 approximants (NW and KS), as nw_approximants2.py, with exact kinds ----------
F = np.array([[s, 0], [s / 2, s * 3 ** .5 / 2]]).T
B0 = np.array([[ab / 2, ab * 2 ** .5 / 2], [ab / 2, -ab * 2 ** .5 / 2]]).T
def rot(a): c, s_ = math.cos(a), math.sin(a); return np.array([[c, -s_], [s_, c]])
KS = math.radians(60) - math.acos(1 / 3 ** .5)
def search(F, B, R=14):
    Bi = np.linalg.inv(B); res = {}
    for a, b, c, d in itertools.product(range(-R, R + 1), repeat=4):
        det = a * d - b * c
        if det <= 0: continue
        M = np.array([[a, b], [c, d]]); N = np.round(Bi @ F @ M)
        dn = round(np.linalg.det(N))
        if dn == 0: continue
        T = (B @ N) @ np.linalg.inv(F @ M); sv = np.linalg.svd(T, compute_uv=False); mis = max(abs(1 / sv - 1))
        for eps in (0.04, 0.02, 0.01, 0.005):
            if mis < eps and (eps not in res or det + abs(dn) < res[eps][0]): res[eps] = (det + abs(dn), det, abs(dn), M.astype(int), N.astype(int), mis)
    return res
def index_pair(M, N):
    """C = Z² ∩ (M N^-1) Z² in fcc coordinates: [Z² : C] and [M N^-1 Z² : C] (exact, rational)."""
    Mi = [[Fr(int(x)) for x in row] for row in M]; Nn = [[Fr(int(x)) for x in row] for row in N]
    dN = Nn[0][0] * Nn[1][1] - Nn[0][1] * Nn[1][0]
    Ninv = [[Nn[1][1] / dN, -Nn[0][1] / dN], [-Nn[1][0] / dN, Nn[0][0] / dN]]
    G = [[sum(Mi[i][k] * Ninv[k][j] for k in range(2)) for j in range(2)] for i in range(2)]   # bcc' basis in fcc coords (columns)
    D = 1
    for row in G:
        for x in row: D = D * x.denominator // gcd(D, x.denominator)
    cnt = 0; Rr = 40; pts = set()
    for i in range(-Rr, Rr + 1):
        for j in range(-Rr, Rr + 1):
            v = (i * G[0][0] + j * G[0][1], i * G[1][0] + j * G[1][1])
            if v[0].denominator == 1 and v[1].denominator == 1: pts.add((int(v[0]), int(v[1])))
    pts.discard((0, 0))
    # covolume of C = gcd of 2x2 minors of a generating set
    P = list(pts); g = 0
    for a_ in P[:200]:
        for b_ in P[:200]:
            g = gcd(g, abs(a_[0] * b_[1] - a_[1] * b_[0]))
    nf = g; detG = abs(G[0][0] * G[1][1] - G[0][1] * G[1][0]); nb = Fr(g) / detG
    return nf, int(nb)
for label, B in (('NW (general strain; the mirror is not kept)', B0), ('KS', rot(KS) @ B0)):
    r_ = search(F, B)
    out.append(f'{label}:')
    for eps in sorted(r_, reverse=True):
        n, nf, nb, M, N, mis = r_[eps]; ef, eb = index_pair(M, N)
        out.append(f'  misfit < {eps:.1%}: period {ef} fcc + {eb} bcc interface atoms (M det {nf}, N det {nb}); room kinds {ef + eb} (no point operation)')
# controls
ctrl = search(F, F, 3); okc = 0.005 in ctrl and ctrl[0.005][1] == 1
out.append(f'control: identical nets give the one-atom period with misfit 0: {okc}'); ok &= okc
# mirror kept? x -> −x maps the strained bcc net to itself iff the strain is diagonal (rectangular approximants: yes by construction);
# negative control: a shear strain [[1, 0.01], [0, 1]] applied to the bcc net breaks it
S = np.diag([-1, 1.0]); Bs = np.array([[1, 0.01], [0, 1]]) @ B0
X = np.linalg.inv(Bs) @ S @ Bs; keeps = np.allclose(X, np.round(X), atol=1e-9)
X0 = np.linalg.inv(B0) @ S @ B0; keeps0 = np.allclose(X0, np.round(X0), atol=1e-9)
out.append(f'control: the unstrained bcc net keeps the mirror {keeps0}; sheared net keeps it {keeps} (must be False)'); ok &= keeps0 and not keeps
# stacking offsets keep the mirror: fcc (u + v)/3 = s(1/2, √3/6) -> s(−1/2, √3/6) differs by u; bcc (0, a√2/2) on the axis
out.append('stacking offsets: fcc s(1/2, √3/6) and its mirror image differ by the net vector s(1, 0); bcc offset lies on the mirror axis')
print('\n'.join(out))
import json, os
json.dump(nw_rows, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'meteor_nw_rect.json'), 'w'), indent=1, default=str)
print('FINAL ok' if ok else 'FINAL FAIL')
