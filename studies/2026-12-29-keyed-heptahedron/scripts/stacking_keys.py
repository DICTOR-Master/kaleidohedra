# stacking_keys.py -- tie 8, step 2 (exact). Keys on the three STACKING sub-faces (hexQ1, triQ1, T1) of the layer-pinned piece.
# Setting (class R): the 7 in-layer sub-faces carry the pinned key (piece_contacts.py), so every layer is one rigid keyed layer S
# and a tiling is a stack of congruent keyed layers. This script decides, with no group theory assumed, which sets of relative
# placements of the next layer the stacking keys can allow:
#   closure(target): start from seed marks, demand that every placement in `target` mates, add the forced marks, until closed or
#                    a contradiction (a point that must be both bump and dent, or bump on bump);
#   allowed(key):    ALL motions of the plane (not only the 12 lattice-registered ones) under which the next layer mates,
#                    found from the marks themselves (a labelled scalene triple fixes the motion).
# Placements are named R^k (turn by 60k about a bond axis) and R^k m (the same after the layer's own mirror, i.e. the
# mirror-image keyed layer in the plain position of turn 60k). Letter of the plane: c (staggered bonds) / h (eclipsed), computed.
# usage: stacking_keys.py out.json <i|C2>   (i: the two pieces of a brick are point reflections of each other; C2: half-turns)
import sys, json, itertools, time
from geom import *
t0 = time.time(); out = {}; ok = True
C0 = V(2, 1, 1); assert s(C0) == 0                                  # a bond (hexagon) centre on the plane P: s = 0
NN = tuple(tuple(N2[i] * N2[j] for j in range(3)) for i in range(3))
CR = ((0, -N2[2], N2[1]), (N2[2], 0, -N2[0]), (-N2[1], N2[0], 0))
R60M = tuple(tuple(Fr(1, 2) * I3[i][j] + Fr(1, 2) * CR[i][j] + Fr(1, 2) * NN[i][j] / 3 for j in range(3)) for i in range(3))
assert is_orth(R60M) and det3(R60M) == 1
def about(M, c): return (M, sub(c, mv(M, c)))
R60 = about(R60M, C0); MS = ((V(1, 0, 0), V(0, 0, 1), V(0, 1, 0)), V0); assert app(MS, C0) == C0
h = ID
for k in range(6): h = comp(R60, h)
assert h == ID
NAMED = {}
g = ID
for k in range(6):
    NAMED[f'R{k}'] = g; NAMED[f'R{k}m'] = comp(g, MS); g = comp(R60, g)
VUP = V(0, -2, -2); assert s(VUP) == 4                              # lattice step to the next layer
L2 = [V(2, 2, 0), V(2, 0, 2)]
RNG = 3
def layer(iota):
    P = []
    for a, b in itertools.product(range(-RNG, RNG + 1), repeat=2):
        l = add(scal(a, L2[0]), scal(b, L2[1]))
        P.append(trans(l)); P.append(comp(trans(l), iota))
    return P
STACK = ('hexQ1', 'triQ1', 'T1')
def polys(pieces):
    res = []
    for p in pieces:
        for nme in STACK:
            vs = img(p, SUB[nme])
            if all(s(v) == 0 for v in vs): res.append((p, nme, vs, tuple(float(x) for x in centroid(vs))))
    return res
def find(pl, y):
    yf = (float(y[0]), float(y[1]), float(y[2]))        # float prefilter only; the decision is the exact in_poly
    hit = [(p, nme) for p, nme, vs, cc in pl if (yf[0]-cc[0])**2 + (yf[1]-cc[1])**2 + (yf[2]-cc[2])**2 <= 3.5 and in_poly(y, vs, N2)]
    return hit[0] if len(hit) == 1 else None
_SET = {}
def setup(iota):
    if id(iota) not in _SET:
        low = layer(iota); lowP = polys(low); up0 = [comp(trans(VUP), p) for p in low]
        _SET[id(iota)] = (low, lowP, up0)
    return _SET[id(iota)]
_UP = {}
def up_named(iota, nm):
    if (id(iota), nm) not in _UP:
        up = [comp(NAMED[nm], p) for p in setup(iota)[2]]; _UP[(id(iota), nm)] = (up, polys(up))
    return _UP[(id(iota), nm)]
_FULL = {}
def full_named(iota, k):
    if (id(iota), k) not in _FULL: _FULL[(id(iota), k)] = {img(p, HVERT) for p in up_named(iota, f'R{k}')[0]}
    return _FULL[(id(iota), k)]
_PC = {}
def plane_type(iota, g):
    """letter of the plane when the next layer is placed by g: c if a core triangle (T1) below meets a tetrahedron face (triQ1) above"""
    low, lowP, up0 = setup(iota); upP = polys([comp(g, p) for p in up0])
    vs = img(iota, SUB['T1']); assert all(s(v) == 0 for v in vs)
    m = [nme for p, nme, w, cc in upP if w == vs]
    assert len(m) == 1 and m[0] in ('triQ1', 'T1'), m
    return 'c' if m[0] == 'triQ1' else 'h'
def plain_class(iota, g):
    """k with: plain layer placed by g = plain layer turned by 60k"""
    key = (id(iota), g)
    if key in _PC: return _PC[key]
    low, lowP, up0 = setup(iota); res = []
    mid = len(up0) // 2
    base = {img(comp(g, p), HVERT) for p in up0[mid - 1: mid + 1]}
    for k in range(6):
        if base <= full_named(iota, k): res.append(k)
    assert len(res) == 1, res
    _PC[key] = res[0]; return res[0]
class Contra(Exception): pass
def closure(iota, target, seeds):
    low, lowP, up0 = setup(iota)
    marks = {}; triples = []
    def put(lab, q, pts):
        if pts[0] in marks:
            if marks[pts[0]] != (lab, 0, q): raise Contra()
            return False
        for k, p in enumerate(pts):
            if p in marks: raise Contra()
            marks[p] = (lab, k, q)
        triples.append((lab, q, pts)); return True
    for lab in seeds: put(lab, 1, seed_triple(lab))
    ups = {nm: up_named(iota, nm)[1] for nm in target}
    changed = True
    while changed:
        changed = False
        for nm in target:
            upP = ups[nm]; g = NAMED[nm]
            for lab, q, pts in list(triples):
                for base in (ID, iota):                              # lower layer: the two pieces of a cell
                    ys = tuple(app(base, p) for p in pts)
                    if s(ys[0]) != 0: continue
                    hit = find(upP, ys[0]); assert hit is not None
                    changed |= put(lab, -q, tuple(app(inv(hit[0]), y) for y in ys))
                for base in (comp(g, trans(VUP)), comp(g, comp(trans(VUP), iota))):   # upper layer
                    ys = tuple(app(base, p) for p in pts)
                    if s(ys[0]) != 0: continue
                    hit = find(lowP, ys[0]); assert hit is not None
                    changed |= put(lab, -q, tuple(app(inv(hit[0]), y) for y in ys))
    return triples
def mates(iota, triples, g, lowset):
    """does the next layer, placed by the motion g, mate with the layer below? raw test on the marks, both directions"""
    low, lowP, up0 = setup(iota)
    nmd = [k for k, gk in NAMED.items() if gk == g]
    if nmd: up, upP = up_named(iota, nmd[0])
    else: up = [comp(g, p) for p in up0]; upP = polys(up)
    mk = {t[2][0]: (t[0], t[1], t[2]) for t in triples}
    def chk(src, dstP):
        for base in src:
            for lab, q, pts in triples:
                ys = tuple(app(base, p) for p in pts)
                if s(ys[0]) != 0: continue
                hit = find(dstP, ys[0])
                if hit is None: return False
                xs = tuple(app(inv(hit[0]), y) for y in ys)
                if xs[0] not in mk or mk[xs[0]][:2] != (lab, -q) or mk[xs[0]][2] != xs: return False
        return True
    def inL2(d):
        b = d[2] / 2; a = d[1] / 2
        return s(d) == 0 and a.denominator == 1 and b.denominator == 1 and add(scal(a, L2[0]), scal(b, L2[1])) == d
    if all(inL2(mv(g[0], l)) for l in L2) and not lowset:            # g keeps the layer lattice: one cell of each layer decides
        return chk([ID, iota], upP) and chk([comp(g, trans(VUP)), comp(g, comp(trans(VUP), iota))], lowP)
    near = lambda p: all(abs(x - c) <= 3 for x, c in zip(app(p, V(1, 1, 1)), C0))
    return chk([p for p in low if near(p)], upP) and chk([p for p in up if near(p)], lowP)
def allowed(iota, triples):
    """every motion of the plane under which the next layer mates: candidates from one reference bump of the lower layer"""
    low, lowP, up0 = setup(iota); res = {}; extra = 0
    refs = [(lab, q, tuple(app(base, p) for p in pts)) for lab, q, pts in triples for base in (ID, iota) if s(app(base, pts[0])) == 0]
    lab0, q0, y = refs[0]
    for lab, q, pts in triples:
        if lab != lab0 or q != -q0: continue
        for base in (trans(VUP), comp(trans(VUP), iota)):
            p = tuple(app(base, x) for x in pts)
            if s(p[0]) != 0: continue
            Am = cols(sub(p[1], p[0]), sub(p[2], p[0]), N2); Bm = cols(sub(y[1], y[0]), sub(y[2], y[0]), N2)
            M = mm(Bm, minv(Am))
            if not is_orth(M): continue
            g = (M, sub(y[0], mv(M, p[0])))
            if not mates(iota, triples, g, None): continue
            nm = None
            for k, gk in NAMED.items():
                d = comp(inv(g), gk)
                if d[0] == I3 and s(d[1]) == 0:
                    a = (d[1][0] - d[1][2] + d[1][1]) / 4               # solve d = a(2,2,0) + b(2,0,2)
                    b = d[1][2] / 2; a = d[1][1] / 2
                    if a.denominator == 1 and b.denominator == 1 and add(scal(a, L2[0]), scal(b, L2[1])) == d[1]: nm = k
            if nm is None: extra += 1
            else: res[nm] = g
    return sorted(res), extra
names = sorted(NAMED)
design = sys.argv[2]; iota = {'i': IOTA_I, 'C2': IOTA_C2}[design]
log = open(sys.argv[1].replace('.json', '.log'), 'w')
def say(*a):
    print(*a, flush=True); print(*a, file=log, flush=True)
ty = {nm: plane_type(iota, NAMED[nm]) for nm in names}; pc = {nm: plain_class(iota, NAMED[nm]) for nm in names}
assert all(ty[nm] == 'ch'[int(nm[1]) % 2] for nm in names) and all(pc[nm] == int(nm[1]) for nm in names)
say(f'[{design}] letters: placement R^k and R^k m is h for odd k, c for even k (computed for all 12); plain class of R^k and R^k m = k (computed)')
SEED1 = ['hexQ1']                                   # the enumeration uses one seed; the keys reported are rebuilt with all three below
single = {}
for nm in names:
    try: K = closure(iota, [nm], SEED1); A_, ex = allowed(iota, K); single[nm] = (A_, ex, len(K))
    except Contra: single[nm] = None
    say(f'[{design}] demand {nm:4s} ({ty[nm]}): ' + ('CONTRADICTION (no key)' if single[nm] is None else f'allowed set {single[nm][0]} other motions {single[nm][1]} marks {single[nm][2]}'))
# all achievable allowed sets: grow from the single ones, adding one more demanded placement at a time
fam = {}; todo = []; tried = set()
for nm in names:
    if single[nm] is not None and tuple(single[nm][0]) not in fam: fam[tuple(single[nm][0])] = ([nm], single[nm][2]); todo.append(tuple(single[nm][0]))
ncl = 0; contra = 0
while todo:
    S = todo.pop(); gens = fam[S][0]
    for nm in names:
        if nm in S or single[nm] is None or frozenset(S + (nm,)) in tried: continue
        tried.add(frozenset(S + (nm,))); ncl += 1
        try: K = closure(iota, gens + [nm], SEED1)
        except Contra: contra += 1; continue
        A_, ex = allowed(iota, K); assert ex == 0 and set(S) < set(A_)
        if tuple(A_) not in fam: fam[tuple(A_)] = (gens + [nm], len(K)); todo.append(tuple(A_))
say(f'[{design}] closures run {ncl}, contradictions {contra}, achievable allowed sets {len(fam)} ({time.time() - t0:.0f}s)')
rows = []
w127 = lambda sg: {tuple((l, (sg * sum(1 for x in w[: i + 1] if x == 'h')) % 6) for i, l in enumerate(w)) for w in itertools.product('ch', repeat=3)}
for A_, (tgt, nk) in sorted(fam.items(), key=lambda r: (len(r[0]), r[0])):
    letters = ''.join(sorted({ty[a] for a in A_}))
    def word_plain(seq):            # plain tiling of 3 planes: (letter, plain turn of the layer above), to compare with #127's family
        G = ID; outp = []
        for a in seq:
            G = comp(G, NAMED[a]); outp.append((ty[a], plain_class(iota, G)))
        return tuple(outp)
    got = {word_plain(seq) for seq in itertools.product(A_, repeat=3)}
    is127 = got == w127(1) or got == w127(-1)
    rows.append(dict(allowed=list(A_), size=len(A_), letters=letters, one_tiling_per_word=len(A_) == len(letters), plain_family_equals_127=is127,
                     contains_127=(w127(1) <= got or w127(-1) <= got), demanded=list(tgt), marks_from_one_seed=nk))
    say(f'[{design}] ACHIEVABLE {list(A_)}: letters {letters}; one tiling per word {len(A_) == len(letters)}; plain family = #127 {is127}; contains #127 {rows[-1]["contains_127"]} (demand {list(tgt)}, {nk} marks per seed)')
out = dict(design=design, single={k: (None if v is None else dict(allowed=v[0], marks=v[2])) for k, v in single.items()}, achievable=rows)
# the keys reported, rebuilt with a seed on each of the three stacking sub-faces, and the controls
SEED3 = list(STACK); rep = {}
pick = [r for r in rows if r['size'] == 1] + [r for r in rows if r['size'] == 2 and r['letters'] == 'ch']
for r in pick:
    K = closure(iota, r['demanded'], SEED3); A_, ex = allowed(iota, K)
    good = A_ == r['allowed'] and ex == 0; ok &= good
    per = {nme: sum(1 for t in K if in_poly(t[2][0], SUB[nme], normal(SUB[nme]))) for nme in STACK}
    rep[','.join(r['allowed'])] = dict(marks=len(K), per_subface=per, allowed_recomputed=A_, other_motions=ex,
                                       key=[(t[0], t[1], [[str(x) for x in p] for p in t[2]]) for t in K])
    say(f'[{design}] key for {r["allowed"]} with three seeds: {len(K)} marks {per}; allowed set recomputed over all plane motions {A_}, others {ex}: {"ok" if good else "FAIL"}')
out['keys'] = rep
first = pick[0]['demanded']; K1 = closure(iota, first, SEED3); g1 = NAMED[first[0]]
slide = comp(trans(V(Fr(1, 7), Fr(1, 7), 0)), g1); pos = mates(iota, K1, g1, None); neg = mates(iota, K1, slide, True)
other = [nm for nm in names if nm not in pick[0]['allowed']][0]; neg2 = mates(iota, K1, NAMED[other], None); blank = mates(iota, [], slide, True)
say(f'[{design}] controls on the key for {first}: its own placement mates {pos} (must be True); the same slid by (1/7,1/7,0) {neg} (False); placement {other} {neg2} (False); no stacking marks at all, slid layer {blank} (True: the plain plane is free)')
ok &= pos and not neg and not neg2 and blank
json.dump(out, open(sys.argv[1], 'w'), indent=1)
say(f'{time.time() - t0:.0f}s'); say('FINAL ok' if ok else 'FINAL FAIL')
