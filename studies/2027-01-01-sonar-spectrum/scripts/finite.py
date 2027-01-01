# Cross-check of the limit harmonics c_k (spec.py) against the exact direction sets of whole shells (1 January 2027).
# Purpose: count the directions round the axis of whole shell n exactly (counts paper, Proposition 1 and Section 2:
# every corner of every piece, nodes on the axis left out), check a(n) against the paper's data / Theorem 1, and
# compare S_k(n)/a(n) = (1/a) sum exp(i k theta) with c_k, with the 1/n correction 2 S(2n)/a(2n) - S(n)/a(n).
# Keys exact (integers; Z[phi] for the icosahedron; the dodecahedron keys of the dodecahedron study, whose functions
# are copied below unchanged); angles and sums in floating point (observed, not a proof).
# Usage: finite.py SOLIDS SPEC.json[,SPEC2.json] DATA_DIR OUT.json n1 n2 ...   (SOLIDS e.g. TOCI or D)
import sys, json, math, itertools, re
import numpy as np
SOL = sys.argv[1]; SPECS = sys.argv[2].split(','); DATA = sys.argv[3]; OUT = sys.argv[4]; NS = [int(x) for x in sys.argv[5:]]
ck = {}
for f in SPECS:
    for name, d in json.load(open(f)).items():
        ck[name] = {r['k']: float(re.match(r'\[?([-+0-9.e]+)', r['c_k']).group(1)) for r in d['rows']}
phf = (1 + 5 ** 0.5) / 2

# ------------------------------------------------------------------ Proposition 1: corner triples of whole shell n
def level(L):
    g = np.arange(L + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel()
    k = A_ + B_ <= L; A_, B_ = A_[k], B_[k]; return A_, B_, L - A_ - B_
def triples(n):
    out = []
    for L, kind in ((2 * n, 'E0'), (2 * n + 2, 'E1'), (2 * n + 4, 'E2'), (2 * n + 3, 'O3'), (2 * n + 1, 'O1')):
        a, b, c = level(L); odd = (a % 2) + (b % 2) + (c % 2)
        if kind in ('E0', 'E1'): m = odd == 0
        elif kind == 'E2': m = (odd == 0) & (a >= 2) & (b >= 2) & (c >= 2)
        else:
            ev = [np.where(x % 2 == 0, x, 0) for x in (a, b, c)]
            m = (odd == 1) & ((ev[0] + ev[1] + ev[2] > 0) if kind == 'O3' else ((ev[0] >= 2) | (ev[1] >= 2) | (ev[2] >= 2)))
        out.append(np.stack([a[m], b[m], c[m]], 1))
    return np.concatenate(out)

# ------------------------------------------------------------------ integer solids
def int_solid(name):
    if name == 'T':
        V = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
        cones = list(itertools.combinations(V, 3)); u1, u2 = (1, -1, 0), (1, 1, -2); origin = (1, -1, -1)
    elif name == 'O':
        cones = [((s1, 0, 0), (0, s2, 0), (0, 0, s3)) for s1, s2, s3 in itertools.product((1, -1), repeat=3)]
        u1, u2 = (0, 1, 0), (0, 0, 1); origin = (0, 1, 0)
    else:
        cones = []
        for i, s in itertools.product(range(3), (1, -1)):
            c = [0, 0, 0]; c[i] = s
            vs = [v for v in itertools.product((1, -1), repeat=3) if v[i] == s]
            for v, w in itertools.combinations(vs, 2):
                if sum(x != y for x, y in zip(v, w)) == 1: cones.append((tuple(c), v, w))
        assert len(cones) == 24; u1, u2 = (1, -1, 0), (1, 1, -2); origin = (1, 0, 0)
    return cones, np.array(u1), np.array(u2), origin
def keys_int(name, n):
    cones, u1, u2, origin = int_solid(name); tr = triples(n); K = []
    for T in cones:
        M = np.array(T).T                                   # columns T1, T2, T3
        X = tr @ M.T                                        # 3X, integer
        p, q = X @ u1, X @ u2; k = (p != 0) | (q != 0); p, q = p[k], q[k]
        g = np.gcd(p, q); K.append(np.stack([p // g, q // g], 1))
    K = np.unique(np.concatenate(K), axis=0)
    n1, n2 = np.sqrt(u1 @ u1), np.sqrt(u2 @ u2); o = np.array(origin)
    th0 = math.atan2((o @ u2) / n2, (o @ u1) / n1)
    th = np.arctan2(K[:, 1] / n2, K[:, 0] / n1) - th0
    return len(K), th

# ------------------------------------------------------------------ icosahedron over Z[phi] (pairs a + b phi)
def zm(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def ico_cones():
    O, I1, P = (0, 0), (1, 0), (0, 1)
    def s(k, x): return x if k > 0 else (-x[0], -x[1])
    V = []
    for s1, s2 in itertools.product((1, -1), repeat=2):
        V += [(O, s(s1, I1), s(s2, P)), (s(s1, I1), s(s2, P), O), (s(s2, P), O, s(s1, I1))]
    def d2(X, Y):
        t = (0, 0)
        for a, b in zip(X, Y):
            d = (a[0] - b[0], a[1] - b[1]); e = zm(d, d); t = (t[0] + e[0], t[1] + e[1])
        return t
    F = [f for f in itertools.combinations(V, 3) if all(d2(a, b) == (4, 0) for a, b in itertools.combinations(f, 2))]
    assert len(F) == 20; return F
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
def keys_ico(n):
    tr = triples(n); K = []
    for T in ico_cones():
        # X_i = al T1_i + be T2_i + ga T3_i, as (rational part, phi part)
        X = [(tr @ np.array([T[j][i][0] for j in range(3)]), tr @ np.array([T[j][i][1] for j in range(3)])) for i in range(3)]
        # p = X . (-1, 0, phi) = -X0 + phi X2 ; q = X . (0, 1, 0) = X1 ; phi (a + b phi) = b + (a + b) phi
        p0, p1 = -X[0][0] + X[2][1], -X[0][1] + X[2][0] + X[2][1]; q0, q1 = X[1]
        qz = (q0 == 0) & (q1 == 0); onax = qz & (p0 == 0) & (p1 == 0)
        c0, c1 = q0 + q1, -q1                                           # conj(q)
        t0 = p0 * c0 + p1 * c1; t1 = p0 * c1 + p1 * c0 + p1 * c1; N = q0 * q0 + q0 * q1 - q1 * q1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        g = np.gcd(np.gcd(t0, t1), N); g = np.where(g == 0, 1, g)
        k = np.stack([np.where(qz, 0, vsgn(q0, q1)), np.where(qz, vsgn(p0, p1), t0 // g), np.where(qz, 0, t1 // g), np.where(qz, 0, N // g)], 1)
        K.append(k[~onax])
    K = np.unique(np.concatenate(K), axis=0)
    qz = K[:, 0] == 0; s = np.where(qz, 0, K[:, 0]); r = (K[:, 1] + K[:, 2] * phf) / np.where(qz, 1, K[:, 3])
    x = np.where(qz, K[:, 1], r * s) / math.sqrt(phf + 2); y = s.astype(float)
    th0 = math.atan2(phf, -1 / math.sqrt(phf + 2))
    return len(K), np.arctan2(y, x) - th0

# ------------------------------------------------------------------ dodecahedron (dodecahedron study, functions copied unchanged)
def keys_dodeca(n):
    sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0] + '/../../2027-01-01-dodecahedron-sonar/scripts')
    import dgeo
    def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
    def levels(n): return sorted(set(divs(n + 1) + divs(2 * n + 3) + (divs(n) + divs(n + 2) + divs(2 * n + 1) if n >= 1 else [])))
    def present(a, b, c, n):
        s = a + b + c; nodd = (a % 2) + (b % 2) + (c % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0)
        one = (nodd == 1) & (ev > 0); pos = (a > 0) & (b > 0) & (c > 0); s = np.where(s == 0, 1, s)
        p = ((n + 1) % s == 0) | (one & ((2 * n + 3) % s == 0))
        if n >= 1: p |= (n % s == 0) | (pos & ((n + 2) % s == 0)) | (one & ((2 * n + 1) % s == 0))
        return p
    def level_triples(d):
        g = np.arange(d + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); k = A_ + B_ <= d; A_, B_ = A_[k], B_[k]; C_ = d - A_ - B_
        k = np.gcd(np.gcd(A_, B_), C_) == 1; return A_[k], B_[k], C_[k]
    def shell_triples(n):
        P = [[], [], []]
        for d in levels(n):
            a, b, c = level_triples(d); m = present(a, b, c, n)
            for q, x in zip(P, (a, b, c)): q.append(x[m])
        return [np.concatenate(q) for q in P]
    def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
    FZ = [tuple(flat(g) for g in dgeo.ZC[ci]) for ci in range(60)]
    def class_keys(ta, tb, tc):
        K = []
        for ci in range(60):
            g1, g2, g3 = FZ[ci]
            x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
            yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
            c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
            sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
            gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
            k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
            K.append(k[~onax])
        return np.unique(np.concatenate(K), axis=0)
    Kk = class_keys(*shell_triples(n)); yz = Kk[:, 0] == 0
    omf = complex(-0.5, 3 ** 0.5 / 2)
    r = (Kk[:, 1] + Kk[:, 2] * phf) / np.where(yz, 1, Kk[:, 3])
    z = np.where(yz, Kk[:, 1].astype(float) + 0j, np.sign(Kk[:, 0]) * (r + omf))
    return len(Kk), np.angle(z)

# ------------------------------------------------------------------ Theorem 1 of the counts paper and the data files
def totients(M):
    ph = np.arange(M + 1)
    for p in range(2, M + 1):
        if ph[p] == p: ph[p::p] -= ph[p::p] // p
    return ph
PH = totients(1000)
def sphi(lo, hi, cond=lambda m: True): return int(sum(PH[m] for m in range(lo, hi + 1) if cond(m)))
def theorem1(name, n):
    Psi = sphi(2, n + 1) + sphi(n + 2, 2 * n + 3, lambda m: m % 2)
    if name == 'O': return 4 * (1 + Psi)
    if name == 'T': return 3 * (1 + Psi + sphi(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 in (0, 4)))
    if name == 'C':
        q = lambda m: sum(1 for r in range(1, m // 4 + 1) if math.gcd(r, m) == 1)
        return 6 * (1 + sphi(2, 2 * n + 3) + 2 * sum(q(m) for m in range(2 * n + 5, 4 * n + 6, 2)))
    if name == 'I': return 10 * ((9 * n * n) // 2 + 2 * n + 4 - 2 * (n % 3 == 0) + sphi(3, n + 1) + sphi(n + 2, 2 * n + 3, lambda m: m % 2))
    return None
FILES = dict(T='tetrahedron', O='octahedron', C='cube', I='icosahedron', D='dodecahedron')
def datafile(name):
    d = {}
    try:
        for line in open('%s/b-whole-shell-angles-%s.txt' % (DATA, FILES[name])):
            if line.strip() and not line.startswith('#'): n, a = line.split(); d[int(n)] = int(a)
    except OSError: pass
    return d

AX = dict(T=3, O=4, C=6, I=10, D=6)
res = {}
for name in SOL:
    N = AX[name]; KS = [k for k in range(N, 61, N)]; dat = datafile(name); rows = {}
    for n in NS:
        a, th = keys_int(name, n) if name in 'TOC' else (keys_ico(n) if name == 'I' else keys_dodeca(n))
        S = {k: complex(np.exp(1j * k * th).sum()) / a for k in KS}
        chk = dict(data=dat.get(n), theorem1=theorem1(name, n))
        ok = all(v is None or v == a for v in chk.values())
        rows[n] = dict(a=a, a_checks=chk, a_ok=ok, S_over_a={k: [S[k].real, S[k].imag] for k in KS})
        print('%s n=%d a=%d (data %s, Theorem 1 %s, agree %s)  max|Im S_k/a| %.1e' % (name, n, a, chk['data'], chk['theorem1'], ok, max(abs(S[k].imag) for k in KS)), flush=True)
    tab = []
    for k in KS:
        line = dict(k=k, c_k=ck[name][k], S={n: rows[n]['S_over_a'][k][0] for n in NS})
        for n in NS:
            if 2 * n in rows: line['richardson_%d' % (2 * n)] = 2 * rows[2 * n]['S_over_a'][k][0] - rows[n]['S_over_a'][k][0]
        tab.append(line)
        print('  k=%2d  c_k = %+.7f   S_k/a: %s   2S(2n)-S(n): %s' % (k, ck[name][k], ' '.join('%+.7f' % line['S'][n] for n in NS),
              ' '.join('%+.7f' % v for kk, v in line.items() if kk.startswith('richardson'))), flush=True)
    res[name] = dict(rows=rows, table=tab)
    json.dump(res, open(OUT, 'w'), indent=1)
print('FINAL done')
