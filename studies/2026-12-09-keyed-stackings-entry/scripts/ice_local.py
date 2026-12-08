# DICTO · dictospheres.com — keyed stackings entry, ice: for every window, the sites within distance one of the atom
# that are not neighbours across a face of its cell, each with a Farkas certificate (non-negative multipliers of the
# face inequalities) showing that its bisector inequality holds on the whole cell. With Claude (Anthropic). Exact.
import sys, os, itertools, io, contextlib
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
with contextlib.redirect_stdout(io.StringIO()):
    import ice_data as D
from exact_ice import atom
def gd(p, q): return sum(D.G[i] * p[i] * q[i] for i in range(3))
def solve3(M, r):
    d = D.det(M)
    if d == 0: return None
    return tuple(D.det(tuple(tuple(r[a] if b == c else M[a][b] for b in range(3)) for a in range(3))) / d for c in range(3))
out = []; total = 0; ok = True
for w in D.WINS:
    word = D.word_of(w); k = 1 if w[0] else 0
    X = atom(word, 3, k)
    near = []
    for j in range(0, 7):
        for kk in (0, 1):
            for m in range(-3, 4):
                for n in range(-3, 4):
                    Y = atom(word, j, kk, m, n); dv = D.sub(Y, X)
                    if dv != (0, 0, 0) and gd(dv, dv) <= Fr(25, 24): near.append(dv)
    F = D.KF[w]; nus = [f['v'] for f in F]
    print("max face neighbour distance^2", max(gd(v, v) for v in nus), "faces outside near:", sum(1 for v in nus if v not in near))
    red = [dv for dv in near if dv not in nus]
    for dv in red:
        found = None
        for a, b, c in itertools.combinations(range(len(nus)), 3):
            # d = la nu_a + lb nu_b + lc nu_c
            M = tuple(tuple((nus[a], nus[b], nus[c])[jj][ii] for jj in range(3)) for ii in range(3))
            lam = solve3(M, dv)
            if lam is None or min(lam) < 0: continue
            if sum(l * gd(nus[x], nus[x]) for l, x in zip(lam, (a, b, c))) <= gd(dv, dv):
                found = [(x, l) for x, l in zip((a, b, c), lam)]; break
        if found is None: ok = False
        out.append((w, dv, found)); total += 1
    print(w, 'sites within distance one:', len(near), 'faces:', len(nus), 'redundant:', len(red))
print('redundant sites with a certificate:', sum(1 for o in out if o[2]), 'of', total)
print('FINAL ok' if ok else 'FINAL FAIL')
# Lean literals: per window, the redundant near sites with multipliers (proto face indices, rationals as num/den)
def zi(r):
    r = Fr(r) * 24; assert r.denominator == 1; return int(r)
lines = []
for w, dv, cert in out:
    # certificate in the window frame refers to faces of the window cell; map to proto face indices via K
    F = D.KF[w]; proto = D.PROTO[D.wtype(w)]; Kw = D.K[w]
    pidx = []
    for x, l in cert:
        nu = F[x]['v']
        pi = next(i for i, d in enumerate(proto) if D.mv(Kw, d['v']) == nu)
        pidx.append((pi, l))
    lines.append(f"  (⟨{'true' if w[0] else 'false'}, {w[1]}, {w[2]}, {w[3]}⟩, ⟨{zi(dv[0])}, {zi(dv[1])}, {zi(dv[2])}⟩, [" +
                 ', '.join(f"({pi}, {Fr(l).numerator}, {Fr(l).denominator})" for pi, l in pidx) + "])")
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../data/IceFarkas.lean.txt'), 'w').write(
    "/-- the sites within distance² 25/24 that are not neighbours across a face, with Farkas multipliers -/\n"
    "def iceRedundant : List (IWin × V3 × List (ℕ × ℤ × ℕ)) := [\n" + ',\n'.join(lines) + ']\n')
