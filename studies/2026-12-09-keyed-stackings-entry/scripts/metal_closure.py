# DICTO · dictospheres.com — keyed stackings entry: prototype of the global step for the two close-packed cells, in the
# integer units of the Lean entry (1/24 of the frame). With Claude (Anthropic).
# Windows w = (d1, d2) = (a(i-1) - a(i), a(i+1) - a(i)) in {1,2}^2; canonical linear motions K(w): K(2,1) = K(1,1) = id,
# K(1,2) = z-flip (RD), K(2,2) = y-flip (TRD). Sym(A): linear motions (N, q) carrying the keyed prototype to itself.
# Closure: for every window w, sigma in Sym(type w), admitted placement p of a cell B on the prototype: K(w) sigma p =
# trans(delta) K(w') sigma' with delta a nearest-neighbour vector of the window, w' by the rule (in-plane: w' = w; up:
# w'.1 = -w.2; down: w'.2 = -w.1; the other letter by the type of B), sigma' in Sym(B). Coverage: for every w, sigma,
# the faces give all 12 nearest-neighbour vectors.
import sys, os, itertools, io, contextlib
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
with contextlib.redirect_stdout(io.StringIO()):
    import metal_census as MC
    from metal_data import DATA
S = 24
def sc(p): return tuple(int(Fr(c) * S) for c in p)
CELLS = {}
for k in ('RD', 'TRD'):
    C, F = DATA[k]
    CELLS[k] = {'corners': [sc(c) for c in C], 'faces': [{'nu': sc(d['nu']), 'c': [sc(C[i]) for i in d['idx']],
               'cls': {'rdIn': 1, 'trdIn': 2, 'btw': 3}[d['cls']],
               'cm': [1 if j == d.get('dot') else 2 if 'dot' in d and j == (d['dot'] + 2) % 4 else 0 for j in range(4)],
               'em': [j in d.get('edges', []) for j in range(4)]} for d in F]}
def mv(M, p): return tuple(sum(M[i][j] * p[j] for j in range(3)) for i in range(3))
def mm(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def g3(p, q): return 3 * p[0] * q[0] + 9 * p[1] * q[1] + 2 * p[2] * q[2]
I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
def isG(N, q):
    cols = [tuple(N[i][j] for i in range(3)) for j in range(3)]
    return all(g3(cols[i], cols[j]) == (q * q * (3, 9, 2)[i] if i == j else 0) for i in range(3) for j in range(3))
# keyed symmetries: linear (N, q) with q in {1, 2}, mapping each face (corners, marks) to a face
def keyed_faces(cell, N=I3, q=1):
    out = set()
    for f in cell['faces']:
        img = []
        for c in f['c']:
            v = mv(N, c)
            if any(x % q for x in v): return None
            img.append(tuple(x // q for x in v))
        out.add((f['cls'], frozenset(zip(img, f['cm'])), frozenset(frozenset((img[j], img[(j + 1) % 4])) for j in range(4) if f['em'][j])))
    return frozenset(out)
def sym(cell):
    base = keyed_faces(cell); res = []
    vals = [Fr(n, 2) for n in range(-6, 7)]
    # columns: images of e_x, e_y, e_z, G-orthogonal; search small integer N with q = 2
    for N in itertools.product(range(-3, 4), repeat=9):
        pass
    return res
# faster: symmetries = linear motions permuting the corner set; enumerate via three independent corners
def symmetries(cell):
    C = cell['corners']; base = keyed_faces(cell); res = []
    a, b, c = C[0], C[1], None
    for x in C:
        M = (a, b, x)
        if (a[0] * (b[1] * x[2] - b[2] * x[1]) - a[1] * (b[0] * x[2] - b[2] * x[0]) + a[2] * (b[0] * x[1] - b[1] * x[0])) != 0: c = x; break
    B = tuple(tuple((a, b, c)[j][i] for j in range(3)) for i in range(3))   # columns a, b, c
    detB = (B[0][0] * (B[1][1] * B[2][2] - B[1][2] * B[2][1]) - B[0][1] * (B[1][0] * B[2][2] - B[1][2] * B[2][0]) + B[0][2] * (B[1][0] * B[2][1] - B[1][1] * B[2][0]))
    adj = tuple(tuple((B[(j + 1) % 3][(i + 1) % 3] * B[(j + 2) % 3][(i + 2) % 3] - B[(j + 1) % 3][(i + 2) % 3] * B[(j + 2) % 3][(i + 1) % 3]) for j in range(3)) for i in range(3))
    for x, y, z in itertools.product(C, repeat=3):
        D = tuple(tuple((x, y, z)[j][i] for j in range(3)) for i in range(3))
        L = tuple(tuple(Fr(v, detB) for v in r) for r in mm(D, adj))
        q = 1
        for r in L:
            for v in r: q = q * v.denominator // __import__('math').gcd(q, v.denominator)
        N = tuple(tuple(int(v * q) for v in r) for r in L)
        if not isG(N, q): continue
        if keyed_faces(cell, N, q) == base: res.append((N, q))
    return res
SYM = {k: symmetries(CELLS[k]) for k in CELLS}
print('keyed symmetries:', {k: len(v) for k, v in SYM.items()}, 'q values', {k: sorted({q for _, q in v}) for k, v in SYM.items()})
# --- closure, exact in Fractions (frame units: 1 = 24 of the Lean units) ---
def Fm(N, q): return tuple(tuple(Fr(v, q) for v in r) for r in N)
KW = {(2, 1): I3, (1, 1): I3, (1, 2): ((1, 0, 0), (0, 1, 0), (0, 0, -1)), (2, 2): ((1, 0, 0), (0, -1, 0), (0, 0, 1))}
TYPE = {(2, 1): 'RD', (1, 2): 'RD', (1, 1): 'TRD', (2, 2): 'TRD'}
POSV = {0: (Fr(0), Fr(0)), 1: (Fr(1, 2), Fr(1, 6)), 2: (Fr(1), Fr(1, 3))}
def inlat(x, y): return (2 * y).denominator == 1 and (x - y).denominator == 1
def nn_ok(w, d):
    if d[2] == 0: return inlat(d[0], d[1])
    if d[2] == 1: P = POSV[w[1]]
    elif d[2] == -1: P = POSV[w[0]]
    else: return False
    return inlat(d[0] - P[0], d[1] - P[1])
def wnext(w, d, B):
    if d[2] == 0: return w if TYPE[w] == B else None
    if d[2] == 1:
        d1 = (-w[1]) % 3; d2 = d1 if B == 'TRD' else (-d1) % 3
    else:
        d2 = (-w[0]) % 3; d1 = d2 if B == 'TRD' else (-d2) % 3
    return (d1, d2)
ADM = {}
for A, B in itertools.product(('RD', 'TRD'), repeat=2):
    for fi in range(12):
        for g in range(12):
            for p in MC.cands(A, fi, B, g):
                if MC.fits(p): ADM.setdefault(A, []).append((B, p['L'], p['T'], fi))
symF = {k: [Fm(N, q) for N, q in v] for k, v in SYM.items()}
bad = 0; nchk = 0; deltas = {}
for w, K in KW.items():
    A = TYPE[w]
    for s in symF[A]:
        KS = mm(K, s)
        for B, L, T, fi in ADM[A]:
            nchk += 1
            Lc = mm(KS, L); d = mv(KS, T)
            if not nn_ok(w, d): bad += 1; continue
            w2 = wnext(w, d, B)
            if w2 is None: bad += 1; continue
            sp = mm(KW[w2], Lc)    # K(w2) is an involution
            if sp not in symF[B]: bad += 1; continue
            deltas.setdefault((w, s), set()).add(d)
print('closure checks', nchk, 'failures', bad)
print('nearest-neighbour vectors reached per (window, symmetry):', sorted({len(v) for v in deltas.values()}))
print('FINAL ok' if bad == 0 and {len(v) for v in deltas.values()} == {12} else 'FINAL FAIL')
# --- Lean literals of the keyed symmetry groups (integer N, q) ---
def lv(v): return f'⟨{v[0]}, {v[1]}, {v[2]}⟩'
def lm(N): return f'⟨{lv(N[0])}, {lv(N[1])}, {lv(N[2])}⟩'
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../data/MetalSym.lean.txt'), 'w') as fh:
    for k, name in (('RD', 'rdSym'), ('TRD', 'trdSym')):
        # put the identity first
        L = sorted(SYM[k], key=lambda s: (s != (I3, 1)))
        fh.write(f'/-- the keyed symmetries of the {k} (linear motions carrying the keyed cell to itself) -/\n')
        fh.write(f'def {name} : List RMotion := [\n' + ',\n'.join(f'  ⟨{lm(N)}, ⟨0, 0, 0⟩, {q}⟩' for N, q in L) + ']\n\n')
