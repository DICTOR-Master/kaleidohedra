"""DICTO 16 Dec 2026 (decision 2 yes): the heptahedra of the atom cells (cells_from_corners.py) put together over a whole stacking.
Every cell is cut into its heptahedra: X = the atom (no nine-gon: four pieces, one per face of the bond tetrahedron) or X = the midpoint
of the vertical bond (nine-gon: three pieces, over the faces through the corner N opposite that bond); piece = cell ∩ cone from X over
the face. Exact (Fractions; frame (u, v sqrt3, w sqrt6), plain linear algebra on (u, v, w)). Questions:
 (1) controls: the pieces of each cell have 7 faces each and fill the cell (volumes sum), their kinds as predicted;
 (2) is the tiling of space by all these heptahedra FACE-TO-FACE (every contact of two pieces a whole face of both)?
 (3) the pieces' contact sequences (shells of the face-contact graph) for each word, and whether they separate stackings whose atom
     counts agree. Contacts memoised by (piece kinds, relative in-plane offset). With Claude (Anthropic).
Usage: cellpieces_tiling.py MAXPERIOD K  (words: all primitive c/h words up to MAXPERIOD; K shells)"""
import sys, os, itertools, time
from fractions import Fraction as Fr
from collections import Counter, defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); ARGS = sys.argv[1:]; sys.argv = [sys.argv[0], '1']
exec(open(os.path.join(HERE, 'atomcell_exact.py')).read().split('words = words_upto')[0])
MAXP, K = int(ARGS[0]), int(ARGS[1])
t0 = time.time(); pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
def pdot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def plain(n): return (n[0], 3 * n[1], 6 * n[2])                    # weighted normal -> plain normal
def solve_plain(rows):
    M = [list(r[0]) + [r[1]] for r in rows]
    for c in range(3):
        piv = next((r for r in range(c, 3) if M[r][c] != 0), None)
        if piv is None: return None
        M[c], M[piv] = M[piv], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def vertices(H):
    V = set()
    for a, b, c in itertools.combinations(H, 3):
        x = solve_plain([a, b, c])
        if x is not None and all(pdot(n, x) <= d for n, d in H): V.add(x)
    return V
def rank(V):
    V = list(V)
    if len(V) < 2: return len(V) - 1
    D = [sub(v, V[0]) for v in V[1:]]; r = 0; M = [list(d) for d in D]
    for c in range(3):
        piv = next((i for i in range(r, len(M)) if M[i][c] != 0), None)
        if piv is None: continue
        M[r], M[piv] = M[piv], M[r]
        for i in range(len(M)):
            if i != r and M[i][c] != 0:
                f = M[i][c] / M[r][c]; M[i] = [x - f * y for x, y in zip(M[i], M[r])]
        r += 1
    return r
def facets_of(H, V):
    out = {}
    for n, d in H:
        on = frozenset(x for x in V if pdot(n, x) == d)
        if len(on) >= 3 and rank(on) == 2: out[on] = (n, d)
    return out                                      # keyed by vertex set: duplicate planes merge
def vol(V, F):
    c = tuple(sum(x[k] for x in V) / len(V) for k in range(3)); tot = Fr(0)
    for on, (n, d) in F.items():
        P = list(on); p0 = P[0]
        # order the polygon round its centroid by a fan of triangles through p0 is enough for volume if we sort angularly; use the
        # divergence form with an exact triangulation: sort by the sign of cross products round the centroid (plain coordinates)
        g = tuple(sum(x[k] for x in P) / len(P) for k in range(3))
        u = sub(P[0], g); w = cross(n, u)
        def key(x):
            a, b = pdot(sub(x, g), u), pdot(sub(x, g), w)
            half = 0 if (b > 0 or (b == 0 and a > 0)) else 1
            return (half, Fr(-a, 1) / (abs(a) + abs(b)) if half == 0 else Fr(a, 1) / (abs(a) + abs(b)))
        P.sort(key=key)
        for i in range(1, len(P) - 1):
            a, b, e = sub(P[0], c), sub(P[i], c), sub(P[i + 1], c)
            tot += abs(pdot(a, cross(b, e)))
    return tot / 6                                   # plain volume (the metric factor sqrt18 is common to all)
def cell_pieces(a, nb):
    V, Fw, Hw = cell(a, nb)
    Hc = [(plain(n), b + dot(n, a)) for n, b in Hw]  # weighted n.(x-a) <= b  ->  plain
    nine = any(len(on) == 9 for on in Fw.values())
    bonds = [q for q in nb if dot(sub(q, a), sub(q, a)) == Fr(3, 8)]; assert len(bonds) == 4
    vb = [q for q in bonds if q[0] == a[0] and q[1] == a[1]]; assert len(vb) == 1; vb = vb[0]
    planes = [(plain(sub(q, a)), dot(sub(q, a), sub(q, a)) / 2 + dot(sub(q, a), a)) for q in bonds]
    corner = [solve_plain([planes[k] for k in range(4) if k != j]) for j in range(4)]     # corner j: opposite bond j
    jN = bonds.index(vb); N = corner[jN]
    X = tuple((a[k] + vb[k]) / 2 for k in range(3)) if nine else a
    faces = [[corner[k] for k in range(4) if k != j] for j in range(4)]
    if nine: faces = [f for j, f in enumerate(faces) if j != jN]
    out = []
    for Fc in faces:
        Hw_ = []
        for Y, Z in itertools.combinations(Fc, 2):
            W = next(p for p in Fc if p != Y and p != Z)
            n = cross(sub(Y, X), sub(Z, X)); d = pdot(n, X)
            if pdot(n, W) > d: n, d = tuple(-x for x in n), -d
            Hw_.append((n, d))
        H = Hc + Hw_; PV = vertices(H); PF = facets_of(H, PV)
        out.append((frozenset(PV), [(n, d) for on, (n, d) in PF.items()], len(PF), vol(PV, PF)))
    VC = vertices(Hc); cv = vol(VC, facets_of(Hc, VC))
    return out, cv, nine, len(Fw)
def build_word(w):
    nl = 2 * len(w) + 4 * K + 10; seq, p = layers(w, nl)
    def pos(k, i, j, up):
        x0, y0 = SITE[p[k]]; return (x0 + i + Fr(j, 2), y0 + Fr(j, 2), Fr(k, 3) + (Fr(1, 4) if up else 0))
    return seq, p, pos, nl
def run(w):
    seq, p, pos, nl = build_word(w)
    lo, hi = 3, nl - 4
    kinds = {}
    for k in range(lo, hi):
        for up in (False, True):
            a = pos(k, 0, 0, up)
            nb = [pos(kk, i, j, uu) for kk in range(k - 3, k + 4) for i in range(-3, 4) for j in range(-3, 4) for uu in (False, True)]
            nb = [q for q in nb if q != a and dot(sub(q, a), sub(q, a)) <= Fr(9, 4)]
            pcs, cv, nine, nf = cell_pieces(a, nb)
            ok = sum(x[3] for x in pcs) == cv and all(x[2] == 7 for x in pcs)
            kinds[(k, up)] = [(frozenset(sub(v, a) for v in PV), [(n, d - pdot(n, a)) for n, d in H]) for PV, H, _, _ in pcs]
            if not ok: pr(f'  CONTROL FAIL {w} layer {k} up {up}: faces {[x[2] for x in pcs]}, volumes sum {sum(x[3] for x in pcs)} vs {cv}')
            kinds[(k, up, 'ok')] = ok
    memo = {}
    def contact(kp, ip, kq, iq, off):           # piece ip of atom kind kp at 0, piece iq of atom kind kq at offset off
        key = (kp, ip, kq, iq, off)
        if key in memo: return memo[key]
        Vp, Hp = kinds[kp][ip]; Vq, Hq = kinds[kq][iq]
        Hq2 = [(n, d + pdot(n, off)) for n, d in Hq]
        V = vertices(Hp + Hq2); r = rank(V) if V else -1
        res = None
        if r == 3: res = 'OVERLAP'
        elif r == 2:
            Fp = frozenset(V) in [frozenset(x for x in Vp if pdot(n, x) == d) for n, d in Hp]
            Fq = frozenset(sub(x, off) for x in V) in [frozenset(x for x in Vq if pdot(n, x) == d) for n, d in Hq]
            res = 'whole' if (Fp and Fq) else 'part'
        memo[key] = res; return res
    def apos(node):                              # node = (k, i, j, up, piece)
        return pos(node[0], node[1], node[2], node[3])
    NM = {}
    def nbrs(node):
        k, i, j, up, ip = node
        if (k, up, ip) not in NM: NM[(k, up, ip)] = nbrs0((k, 0, 0, up, ip))
        return [((m[0], m[1] + i, m[2] + j, m[3], m[4]), r) for m, r in NM[(k, up, ip)]]
    def nbrs0(node):
        k, i, j, up, ip = node; a = apos(node); out = []
        for kk in range(max(lo, k - 2), min(hi, k + 3)):
            for di in range(-2, 3):
                for dj in range(-2, 3):
                    for uu in (False, True):
                        b = pos(kk, i + di, j + dj, uu)
                        if dot(sub(b, a), sub(b, a)) > Fr(4): continue
                        for iq in range(len(kinds[(kk, uu)])):
                            if (kk, i + di, j + dj, uu, iq) == node: continue
                            r = contact((k, up), ip, (kk, uu), iq, sub(b, a))
                            if r: out.append(((kk, i + di, j + dj, uu, iq), r))
        return out
    mid = (lo + hi) // 2; res = {}; parts = Counter()
    for k in range(mid, mid + len(w)):
        for up in (False, True):
            for ip in range(len(kinds[(k, up)])):
                start = (k, 0, 0, up, ip); seen = {start}; front = [start]; shells = [1]
                for _ in range(K):
                    nxt = []
                    for nd in front:
                        for m, r in nbrs(nd):
                            parts[r] += 1
                            if m[0] < lo + 1 or m[0] > hi - 2: raise SystemExit(f'region too small for {w}')
                            if m not in seen: seen.add(m); nxt.append(m)
                    front = nxt; shells.append(len(nxt))
                res[(k - mid, up, ip)] = shells
    return res, parts, all(v for kk, v in kinds.items() if len(kk) == 3)
def words(P):
    out = []
    for n in range(1, P + 1):
        for w in itertools.product('ch', repeat=n):
            w = ''.join(w)
            if n > 1 and any(n % d == 0 and w == w[:d] * (n // d) for d in range(1, n)): continue
            if min(w[k:] + w[:k] for k in range(n)) != w: continue
            out.append(w)
    return out
allok, overlap, part = True, 0, 0; seqs = {}
from multiprocessing import Pool
WS = words(MAXP)
import multiprocessing as _mp
with _mp.get_context('fork').Pool(min(16, len(WS))) as pool: RES = pool.map(run, WS)
for w, (res, parts, ok) in zip(WS, RES):
    allok &= ok; overlap += parts['OVERLAP']; part += parts['part']
    pr(f'{w}: controls {ok}; contacts whole {parts["whole"]}, part {parts["part"]}, overlap {parts["OVERLAP"]}')
    for key, sh in sorted(res.items()):
        print(f'   {w} layer {key[0]} {"upper" if key[1] else "lower"} piece {key[2]}: {sh}', flush=True); seqs.setdefault(tuple(sh), set()).add(w)
shared = {s: ws for s, ws in seqs.items() if len(ws) > 1}
print(f'distinct piece contact sequences: {len(seqs)}; shared by different words: {len(shared)}')
for s, ws in sorted(shared.items()): print('   shared', s, sorted(ws))
print(f'face-to-face: {"YES" if part == 0 else "NO"} (part contacts {part}); overlaps {overlap} (must be 0)')
print('FINAL ok (controls pass, no overlap; read by hand)' if allok and overlap == 0 else 'FINAL FAIL')
