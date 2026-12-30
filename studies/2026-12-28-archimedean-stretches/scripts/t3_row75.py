"""T3 tie, row 75 (30 Dec 2026; with Claude (Anthropic)): the truncated octahedron with three caps, C3v (caps.json row 75).
S = TO + Delta, TO = conv(permutations of (0, +-1, +-2)) (edge e = sqrt2), Delta = triangle (-2/3,1/3,1/3), (1/3,1/3,-2/3), (1/3,-2/3,1/3).
Everything that decides is exact (Fractions); floating point (scipy LP) only proposes interior points, which are then checked exactly.
Argument (README "T3 TIE: ROW 75"):
  (L3) Lemma 3 (angle_lemma.py): every edge of a tiling by S is 109.47 + 125.26 + 125.26, three tiles.
  (F)  Hence no tile edge runs inside another tile's face (180 + a dihedral angle leaves less than 109.47): the tiling is face to face.
  (C)  Across each face f of S lies a copy X = gS + t whose congruent face lies on f; all such g are enumerated exactly; filters:
       (E) along each edge of f the two dihedral angles are not both 109.47 (L3); (O) X has no interior point in common with S.
  (R)  Across each T face and each N face exactly one candidate survives: RULES (isometry invariant, so they hold at every tile).
  (P)  Applying the rules outward from S gives a forced patch (82 tiles within two diameters), checked free of overlaps.
  (X)  Every candidate across each P, R, Q face of S has an exact interior point in common with a forced tile: no tiling exists.
Controls: the truncated octahedron itself, and TO + segment (1,-1,0) (a zonotope on the same 6 directions, a parallelohedron),
both tilers: the same pipeline must exclude nothing and keep the lattice neighbour across every face.
Usage: python t3_row75.py RESULTS
"""
import sys, os, json, itertools
from fractions import Fraction as Fr
OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
log = open(os.path.join(OUT, 't3_row75.log'), 'w'); FAILS = []
def say(s): print(s); log.write(s + '\n'); log.flush()
def chk(name, ok, extra=''):
    say(('PASS ' if ok else 'FAIL ') + name + (('  ' + str(extra)) if extra != '' else ''))
    if not ok: FAILS.append(name)
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def mul(c, a): return tuple(c * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def det3(a, b, c): return dot(a, cross(b, c))

NORMALS = {}
for s in itertools.product((1, -1), repeat=3):
    k = sum(1 for x in s if x < 0)
    NORMALS[s] = 'T+' if k == 0 else 'T-' if k == 3 else 'P' if k == 1 else 'N'
for i in range(3):
    for sg in (1, -1):
        v = [0, 0, 0]; v[i] = sg; NORMALS[tuple(v)] = 'R' if sg > 0 else 'Q'
TO = sorted({p for q in itertools.permutations((0, 1, 2)) for p in itertools.product(*[(v, -v) if v else (0,) for v in q])})
D0 = [(Fr(-2, 3), Fr(1, 3), Fr(1, 3)), (Fr(1, 3), Fr(1, 3), Fr(-2, 3)), (Fr(1, 3), Fr(-2, 3), Fr(1, 3))]

def build(lam):
    D = [mul(lam, a) for a in D0]
    pts = [add(tuple(map(Fr, p)), a) for p in TO for a in D]
    h = {n: max(dot(n, p) for p in pts) for n in NORMALS}
    return D, pts, h
def vertices(h, normals=None):
    normals = normals or list(h)
    V = []
    for a, b, c in itertools.combinations(normals, 3):
        d = det3(a, b, c)
        if d == 0: continue
        c23, c31, c12 = cross(b, c), cross(c, a), cross(a, b)
        x = tuple((h[a] * c23[i] + h[b] * c31[i] + h[c] * c12[i]) / d for i in range(3))
        if all(dot(n, x) <= h[n] for n in normals) and x not in V: V.append(x)
    return V
def faces(h, V):
    F = {}
    for n in h:
        S = [x for x in V if dot(n, x) == h[n]]
        if len(S) >= 3: F[n] = S
    return F
def order(n, S):
    c = mul(Fr(1, len(S)), tuple(sum(x[i] for x in S) for i in range(3)))
    u = sub(S[0], c); w = cross(n, u)
    def key(x):   # exact angular order: half-plane, then cotangent-like ratio
        a, b = dot(sub(x, c), u), dot(sub(x, c), w)
        half = 0 if (b > 0 or (b == 0 and a > 0)) else 1
        return (half, -a / (abs(a) + abs(b)) if half == 0 else a / (abs(a) + abs(b)))
    return sorted(S, key=key), c
def volume(h):
    V = vertices(h); F = faces(h, V); g = mul(Fr(1, len(V)), tuple(sum(x[i] for x in V) for i in range(3))); vol = Fr(0)
    for n, S in F.items():
        o, _ = order(n, S)
        for j in range(1, len(o) - 1): vol += abs(det3(sub(o[0], g), sub(o[j], g), sub(o[j + 1], g)))
    return vol / 6, V, F
def sides2(n, S):
    o, _ = order(n, S); return [dot(sub(o[(j + 1) % len(o)], o[j]), sub(o[(j + 1) % len(o)], o[j])) for j in range(len(o))]
def overlap(h1, h2):
    """do {n.x <= h1(n)} and {n.x <= h2(n)} (same 14 normals) share interior points? exact: vertices of the intersection span 3D"""
    h = {n: min(h1[n], h2[n]) for n in NORMALS}
    V = vertices(h)
    if len(V) < 4: return False
    for a, b, c, d in itertools.combinations(V, 4):
        if det3(sub(b, a), sub(c, a), sub(d, a)) != 0: return True
    return False
def shifted(h, t): return {n: h[n] + dot(n, t) for n in h}
def reflected(h, t): return {n: h[tuple(-x for x in n)] + dot(n, t) for n in h}   # -S + t

def analyse(lam):
    D, pts, h = build(lam)
    vol, V, F = volume(h)
    cen = {n: mul(Fr(1, len(S)), tuple(sum(x[i] for x in S) for i in range(3))) for n, S in F.items()}
    return dict(h=h, vol=vol, V=V, F=F, cen=cen, pts=pts, D=D)
# ---------- S itself ----------
A = analyse(Fr(1))
h, V, F, cen = A['h'], A['V'], A['F'], A['cen']
say("S = TO + Delta (row 75), H-representation with the 14 normals of the truncated octahedron:")
for typ in ['T+', 'T-', 'P', 'N', 'R', 'Q']:
    say(f"  {typ}: " + ", ".join(f"{n}: h = {h[n]}" for n in NORMALS if NORMALS[n] == typ))
ext = [p for p in A['pts'] if p in V]
chk("S: the 24 corners of the H-representation are exactly the extreme points of TO + Delta (hull of the 72 sums)",
    len(V) == 24 and all(all(dot(n, p) <= h[n] for n in NORMALS) for p in A['pts']) and len(set(ext)) == 24)
E = [(a, b) for a, b in itertools.combinations(V, 2) if sum(1 for S in F.values() if a in S and b in S) == 2]
chk("S: V/E/F = 24/36/14 (combinatorially the truncated octahedron)", (len(V), len(E), len(F)) == (24, 36, 14))
caps = json.load(open(os.path.join(OUT, 'caps.json')))
cf = caps[75]['corners_float']
import math
def dists(P): return sorted(round(math.dist(p, q), 6) for p, q in itertools.combinations(P, 2))
sc = math.sqrt(2) / min(math.dist(p, q) for p, q in itertools.combinations(cf, 2))
chk("S: congruent to caps.json row 75 up to scale (all 276 corner distances agree to 1e-6)",
    dists([[float(x) for x in p] for p in V]) == dists([[x * sc for x in p] for p in cf]))
# dihedral angles: cos^2 of interior angle between adjacent faces
ang = {}
for a, b in E:
    n1, n2 = [n for n, S in F.items() if a in S and b in S]
    c2 = Fr(dot(n1, n2) ** 2, dot(n1, n1) * dot(n2, n2)); sg = -1 if dot(n1, n2) > 0 else 1
    L2 = dot(sub(a, b), sub(a, b)); key = (NORMALS[n1] + '/' + NORMALS[n2] if NORMALS[n1] <= NORMALS[n2] else NORMALS[n2] + '/' + NORMALS[n1])
    ang.setdefault((c2, sg), []).append((key, L2))
say("  dihedral angles: " + "; ".join(f"cos^2 {c2} sign {sg}: {len(v)} edges" for (c2, sg), v in ang.items()))
chk("S: dihedral angles only 109.47 (cos -1/3: hexagon/hexagon, 12 edges) and 125.26 (cos -1/sqrt3: hexagon/square, 24 edges)",
    sorted((k, len(v)) for k, v in ang.items()) == sorted([((Fr(1, 9), -1), 12), ((Fr(1, 3), -1), 24)]))
long_ = sorted({k for v in ang.values() for k, L2 in v if L2 == 8})
say(f"  edges of length 2e (|edge|^2 = 8): {sorted(k for v in ang.values() for k, L2 in v if L2 == 8)}")
chk("S: the 9 long edges are exactly 3 x T+/R, 3 x N/T-, 3 x N/R", sorted(k for v in ang.values() for k, L2 in v if L2 == 8) == ['N/R'] * 3 + ['N/T-'] * 3 + ['R/T+'] * 3)
# faces
for typ, want in [('T+', [8, 2, 8, 2, 8, 2]), ('T-', [8, 2, 8, 2, 8, 2]), ('P', [2] * 6), ('N', None), ('R', None), ('Q', [2] * 4)]:
    for n in NORMALS:
        if NORMALS[n] != typ: continue
        s = sides2(n, F[n])
        say(f"  face {typ} {n}: {len(F[n])} sides, |side|^2 = {s}")
cs = all(sorted(mul(-1, sub(x, cen[n])) for x in F[n]) == sorted(sub(x, cen[n]) for x in F[n]) for n in F if NORMALS[n] in 'PNRQ')
chk("S: every P, N, R, Q face is centrally symmetric (about its centre)", cs)
w = (Fr(2), Fr(2), Fr(2))
chk("S: the T- face is the T+ face moved by -w, w = (2,2,2)  (so S - w across T-)", sorted(add(x, mul(-1, w)) for x in F[(1, 1, 1)]) == sorted(F[(-1, -1, -1)]))
# (T): linear isometries fixing (1,1,1) that map the T+ hexagon (about its centre) to itself = symmetries of S
O48 = []
for perm in itertools.permutations(range(3)):
    for sg in itertools.product((1, -1), repeat=3):
        O48.append(lambda x, p=perm, s=sg: tuple(s[i] * x[p[i]] for i in range(3)))
symS = [g for g in O48 if sorted(g(x) for x in V) == sorted(V)]
cT = cen[(1, 1, 1)]; hexT = sorted(sub(x, cT) for x in F[(1, 1, 1)])
fixT = [g for g in O48 if g((1, 1, 1)) == (1, 1, 1) and sorted(g(x) for x in hexT) == hexT]
chk(f"(T): S has symmetry group of order {len(symS)} (C3v); the in-plane symmetries of the 2,1,2,1,2,1 hexagon keeping its normal: "
    f"{len(fixT)}, all symmetries of S", len(symS) == 6 and len(fixT) == 6 and all(any(all(g(x) == k(x) for x in V) for k in symS) for g in fixT))
say("  (the 2,1,2,1,2,1 hexagon has exactly 6 symmetries (D3, sides alternate 2e, e), so the full isometry group of its plane"
    " keeping it and its normal is these 6, all in O_h; any tile across T- is S + t with T+ + t = T-, t = -w)")
# (N): the pair (N face, R face) meeting in a 2e edge, and the maps n_N -> -n_N, e_R -> -e_R
pairsNR = [(a, b) for a in NORMALS if NORMALS[a] == 'N' for b in NORMALS if NORMALS[b] == 'R' and len([x for x in F[a] if x in F[b]]) == 2
           and dot(sub(*[x for x in F[a] if x in F[b]]), sub(*[x for x in F[a] if x in F[b]])) == 8]
say(f"  N/R pairs with a 2e edge: {pairsNR}")
# orthogonal maps L with L(n) = -n and L(r) = -r for (n, r) = pairsNR[0]: exactly two (they differ by the reflection in span(n, r));
n0, r0 = pairsNR[0]
def orth_maps(n, r):
    """all orthogonal L (as functions) with L n = -n, L r = -r: -I and -I composed with the reflection in the plane span(n, r)"""
    m = cross(n, r); mm = dot(m, m)
    refl = lambda x: sub(x, mul(Fr(2 * dot(x, m), mm), m))
    return [lambda x: mul(-1, x), lambda x, rf=refl: mul(-1, rf(x))]
Ls = orth_maps(n0, r0)
chk("(N): both maps with n_N -> -n_N, e_R -> -e_R send S to -S (one is -I, the other -I times a mirror of S)",
    all(sorted(L(x) for x in V) == sorted(mul(-1, x) for x in V) for L in Ls))
say("  (any tile across an N face has its N face there and, at the face's 2e side shared with a T- face, its R face in the plane of"
    " the translate's R face, normal -e_R; so its linear part is one of these, up to the C3v of S, which permutes the N/R pairs)")

# ---------- neighbours across each face: exact enumeration ----------
# A tile across face f of a tile P = (face-to-face, (F)) a copy X = g P + t whose face f' congruent to f lies on f with opposite
# normal. For each f and each congruent f', all isometries g (proper or improper) taking f' onto f with g n' = -n are found exactly
# (rational matrices: every such g here maps the 14 normals into the rational span). Filters, all exact:
#  (E) at every edge of f the two dihedral angles are not both 109.47 (Lemma 3: the edge must be 109.47 + 125.26 + 125.26);
#  (O) X shares no interior point with tiles already known to be present (overlap proved by an exact rational interior point).
# A face whose candidate list, filtered against P alone, has one member gives a RULE; rules hold for every tile (isometry invariant).
import numpy as np
from scipy.optimize import linprog
def matinv3(M):
    a = [[M[i][j] for j in range(3)] for i in range(3)]; d = det3(*a)
    cof = [[(a[(j + 1) % 3][(i + 1) % 3] * a[(j + 2) % 3][(i + 2) % 3] - a[(j + 1) % 3][(i + 2) % 3] * a[(j + 2) % 3][(i + 1) % 3]) / d
            for j in range(3)] for i in range(3)]
    return cof
def mm(A, B): return [[sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def mv(A, x): return tuple(sum(A[i][k] * x[k] for k in range(3)) for i in range(3))
def cols(*v): return [[v[j][i] for j in range(3)] for i in range(3)]
I3 = [[Fr(int(i == j)) for j in range(3)] for i in range(3)]
class Tile:
    def __init__(self, A, b, hS):
        self.A, self.b = A, b
        self.H = [(mv(A, n), hS[n] + dot(mv(A, n), b)) for n in NORMALS]      # outward normal, offset
        self.key = tuple(sorted(add(mv(A, x), b) for x in V))
def lp_overlap(T1, T2):
    rows = T1.H + T2.H
    Aub = np.array([[float(c) for c in n] + [float(math.sqrt(dot(n, n)))] for n, _ in rows]); bub = np.array([float(h) for _, h in rows])
    r = linprog([0, 0, 0, -1], A_ub=Aub, b_ub=bub, bounds=[(None, None)] * 3 + [(None, 10)], method='highs')
    if r.status != 0 or r.x[3] < 1e-7: return False, (r.x[3] if r.status == 0 else None)
    x = tuple(Fr(float(c)).limit_denominator(10 ** 6) for c in r.x[:3])
    if all(dot(n, x) < h for n, h in rows): return True, x                    # exact certificate
    return None, r.x[3]
def face_maps(fn, fpn):
    """all isometries g with g(face fpn of S, about its centre) = face fn of S about its centre and g(n') = -n"""
    Sf, Sp = F[fn], F[fpn]
    if sorted(sides2(fn, Sf)) != sorted(sides2(fpn, Sp)) or dot(fn, fn) != dot(fpn, fpn): return []
    of, _ = order(fn, Sf); op, _ = order(fpn, Sp)
    u = [sub(x, cen[fpn]) for x in op]; v = [sub(x, cen[fn]) for x in of]; k = len(u); out = []
    src = matinv3(cols(fpn, u[0], u[1]))
    for s in range(k):
        for d in (1, -1):
            g = mm(cols(mul(-1, fn), v[s], v[(s + d) % k]), src)
            if mm([list(r) for r in zip(*g)], g) != I3: continue
            if sorted(mv(g, x) for x in u) != sorted(v): continue
            out.append(g)
    return out
def candidates(fn):
    """context-free candidates across face fn of S: list of (A, b, f', g)"""
    out = []
    for fpn in F:
        for g in face_maps(fn, fpn):
            t = sub(cen[fn], mv(g, cen[fpn]))
            okE = True
            for a, b in E:
                if a in F[fn] and b in F[fn]:
                    # preimages in X
                    pa = [x for x in V if add(mv(g, x), t) == a][0]; pb = [x for x in V if add(mv(g, x), t) == b][0]
                    if dih[frozenset((a, b))] == Fr(1, 9) and dih[frozenset((pa, pb))] == Fr(1, 9): okE = False
            if not okE: continue
            out.append((g, t, fpn))
    return out
# ---------- forced patch: apply the rules from S outward ----------
def patch(radius2):
    tiles = {S0.key: S0}; todo = [S0]
    while todo:
        P = todo.pop()
        for fn, (g, t, fpn) in rules.items():
            A = mm(P.A, g); b = add(mv(P.A, t), P.b)
            X = Tile(A, b, h); c = mul(Fr(1, 24), tuple(sum(x[i] for x in X.key) for i in range(3)))
            if dot(c, c) > radius2 or X.key in tiles: continue
            tiles[X.key] = X; todo.append(X)
    return list(tiles.values())
def setup(summand):
    """make S = TO + conv(summand) the current solid (globals used by the helpers above)"""
    global h, V, F, cen, E, dih
    pts = [add(tuple(map(Fr, p)), a) for p in TO for a in summand]
    h = {n: max(dot(n, p) for p in pts) for n in NORMALS}
    V = vertices(h); F = faces(h, V)
    cen = {n: mul(Fr(1, len(S_)), tuple(sum(x[i] for x in S_) for i in range(3))) for n, S_ in F.items()}
    E = [(a, b) for a, b in itertools.combinations(V, 2) if sum(1 for S_ in F.values() if a in S_ and b in S_) == 2]
    dih = {}
    for a, b in E:
        n1, n2 = [n for n, S_ in F.items() if a in S_ and b in S_]
        dih[frozenset((a, b))] = Fr(dot(n1, n2) ** 2, dot(n1, n1) * dot(n2, n2))      # 1/9: 109.47, 1/3: 125.26
    return \
        (len(V), len(E), len(F)) == (24, 36, 14) and set(dih.values()) <= {Fr(1, 9), Fr(1, 3)}
def pipeline(tag, show=True):
    global S0, rules
    S0 = Tile(I3, (Fr(0),) * 3, h)
    rules = {}; cand = {}
    for fn in F:
        cs = candidates(fn); keep = []; ex = 0
        for g, t, fpn in cs:
            ov, cert = lp_overlap(S0, Tile(g, t, h))
            if ov is None: say(f"  WARN LP/exact disagreement at face {fn}"); keep.append((g, t, fpn)); continue
            if ov: ex += 1
            else: keep.append((g, t, fpn))
        uniq = {Tile(g, t, h).key: (g, t, fpn) for g, t, fpn in keep}
        cand[fn] = list(uniq.values())
        say(f"  {tag} face {NORMALS[fn]} {fn}: face maps after (E) {len(cs)}, overlapping S (exact) {ex}, distinct candidate tiles {len(uniq)}")
        if len(uniq) == 1: rules[fn] = list(uniq.values())[0]
    say(f"  {tag}: rules (unique neighbour) for faces: " + (", ".join(f"{NORMALS[f]}{f}" for f in rules) or "none"))
    diam2 = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(V, 2))
    P1 = patch(4 * diam2)
    bad = sum(1 for X, Y in itertools.combinations(P1, 2) if lp_overlap(X, Y)[0])
    say(f"  {tag}: forced patch (rules applied, tile centres within 2 diameters of S): {len(P1)} tiles; overlapping pairs: {bad}")
    alive = {}
    for fn in F:
        if fn in rules: continue
        keep = []
        for g, t, fpn in cand[fn]:
            X = Tile(g, t, h); hit = None
            for Y in P1:
                if Y.key == S0.key: continue
                ov, cert = lp_overlap(X, Y)
                if ov: hit = cert; break
            if hit is None: keep.append((g, t, fpn))
            elif show: say(f"    face {NORMALS[fn]}{fn}: candidate with X's face {NORMALS[fpn]}{fpn} on it shares the interior point "
                           f"{tuple(str(c) for c in hit)} with a forced tile")
        alive[fn] = keep
        say(f"  {tag} face {NORMALS[fn]} {fn}: candidates {len(cand[fn])}, left after the forced patch {len(keep)}")
    return rules, cand, alive, bad
# ---------- controls: two tilers with the same normal fan ----------
for summand, tag in [([(Fr(0),) * 3], "CONTROL truncated octahedron"), ([(Fr(0),) * 3, (Fr(1), Fr(-1), Fr(0))], "CONTROL TO + segment (1,-1,0)")]:
    okS = setup(summand)
    chk(f"{tag}: combinatorially the truncated octahedron, dihedral angles 109.47 and 125.26 only (so (L3), (F) apply)", okS)
    rl, cd, al, bad = pipeline(tag, show=False)
    c0 = mul(Fr(1, 24), tuple(sum(x[i] for x in V) for i in range(3)))
    lat_ok = True
    for fn in F:
        t = mul(2, sub(cen[fn], c0)); key = tuple(sorted(add(x, t) for x in V))
        pool = [rl[fn]] if fn in rl else al[fn]
        if not any(Tile(g, tt, h).key == key for g, tt, fpn in pool): lat_ok = False
    chk(f"{tag} (must tile): nothing excluded, no forced overlap, and the lattice neighbour S + 2(c_f - c_S) survives across every face",
        bad == 0 and all(al[f] for f in al) and lat_ok, f"rules {len(rl)}")
# ---------- row 75 ----------
okS = setup(D0)
chk("row 75: combinatorially the truncated octahedron, dihedral angles 109.47 and 125.26 only", okS)
rl, cd, al, bad = pipeline("row 75")
chk("row 75 RULES: the tile across each T face and each N face is unique", all(fn in rl for fn in F if NORMALS[fn] in ('T+', 'T-', 'N')))
chk("row 75: the forced patch has no overlapping pair (the rules are consistent with each other)", bad == 0)
dead = [fn for fn in al if not al[fn]]
chk(f"row 75 EXCLUDED: across the faces {[NORMALS[f] + str(f) for f in dead]} of S every candidate tile shares an exact interior point"
    " with a forced tile; one such face suffices: S does not tile space", len(dead) > 0, f"{len(dead)} of {len(al)} open faces dead")
say("FINAL " + ("ok" if not FAILS else "FAIL " + str(FAILS)))
