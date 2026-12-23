# DICTO's heptahedra grown on an exact member of the Penta-die family: whole-shell angle count, exact, compared with the dodecahedron's.
# 23 Dec 2026, DICTO's avenue 3 (decided 23 Dec); with Claude (Anthropic).
# PURPOSE: the term a(n) = number of distinct angles about the corner axis of whole shell n (#126 whole shells, reading R1, as study
# 2026-12-21-heptahedra-whole-shells), for the Penta-die family member of member.py, n = 0..NMAX, and its split into the parts that
# the dodecahedron's formula notes (results/dodecahedron-formula-2312.md there) use: AX = classes holding a ray of an axis cone,
# R = rays of the middle cones (cones without the axis corner A or -A) outside the axis cones, M = those of them in the mirror planes
# through the axis, X = AX + R - M - a = the merges; the kinds of the merged classes; the multipliers of the merges; and the angles
# the member's shell has in common with the dodecahedron's shell n (same axis, same reference: the dodecahedron's).
# Body (as #126 for faces, and as DICTO's film recipe "Penta-die · body"): each face fanned from its centre (the corner mean, as the
# film's pieces) to its edges: cone T = (O; C_F, P, Q), one per edge PQ of face F (360 cones). Whole shell n: in every cone the build
# corners 2(a,b,c) + o (a+b+c = n) and the window corners 2(a,b,c) + (2,2,2) - o (a+b+c = n-1), o the ten corner offsets of the piece,
# in the basis C_F, P, Q with 3x = coordinates (whole_shells.py, unchanged). The triple set is the same in every cone.
# Axis: the 3-fold corner axis through A = (phi, 0, 1/phi), the dodecahedron's axis corner; the member has a corner on it (20 corners on
# 3-fold axes). Nodes on the axis are left out. Angle key: (sign u, v/u in lowest terms in Z[sqrt5]) with u = X.w, v = X.(A x w), w the
# dodecahedron run's reference (whole_shells.py), so the keys of the two solids are directly comparable.
# Usage: shells.py TAG NMAX [NDOD]   (TAG = member tag of ../data/member_TAG.json; NDOD = shells of the dodecahedron to compare, default NMAX)
import sys, os, json, math, time
from fractions import Fraction as Fr
from collections import Counter, defaultdict
HERE = os.path.dirname(os.path.abspath(__file__))
OLD = os.path.join(HERE, '../../2026-12-21-heptahedra-whole-shells/scripts')
cwd = os.getcwd(); os.chdir(OLD)
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)                       # exact Q(sqrt5) helpers, exact_body, OFFS, comb, key (unchanged code of the 20 Dec study)
Sf = solids()
os.chdir(cwd)
import numpy as np
TAG = sys.argv[1]; NMAX = int(sys.argv[2]); NDOD = int(sys.argv[3]) if len(sys.argv) > 3 else NMAX
t0 = time.time()
# ---------- dodecahedron (as whole_shells.py setup and angles) ----------
body_d, scale_d, Vd, kd = exact_body('dodecahedron', Sf)
Tf = [np.array(T, float) for T in Sf['dodecahedron']]
cf = np.unique(np.round(np.vstack([T[1:] for T in Tf]), 9), axis=0); Rr = max(np.linalg.norm(cf, axis=1))
vtx = [c for c in cf if abs(np.linalg.norm(c) - Rr) < 1e-9]; Af = np.array(sorted(vtx, key=lambda v: tuple(-v))[0])
A = next(X for T in body_d for X in T if np.linalg.norm(vf(X) * scale_d - Af) < 1e-7)
AA = vdot(A, A)
best = None
for T in body_d:
    for o in OFFS:
        X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
        if qsign(dd) == 0: continue
        if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
print("axis corner A (dodecahedron, integer Z[sqrt5] coordinates):", A, flush=True)
# ---------- the member ----------
M = json.load(open(os.path.join(HERE, f'../data/member_{TAG}.json')))
assert M['ok']
CR = [tuple((Fr(c[0]), Fr(c[1])) for c in y) for y in M['corners']]; FACES = M['faces']
CEN = [tuple((sum(CR[k][r][0] for k in Fc) / len(Fc), sum(CR[k][r][1] for k in Fc) / len(Fc)) for r in range(3)) for Fc in FACES]
PTS = CR + CEN                           # point ids: corners 0..109, face centres 110..181
L = 1
for y in PTS:
    for c in y: L = math.lcm(L, c[0].denominator, c[1].denominator)
PI = [tuple((int(c[0] * L), int(c[1] * L)) for c in y) for y in PTS]
cones_p = []                             # (ids, points) with ids = (centre id, P id, Q id)
for fi, Fc in enumerate(FACES):
    for a_, b_ in zip(Fc, Fc[1:] + Fc[:1]): cones_p.append(((110 + fi, a_, b_), [PI[110 + fi], PI[a_], PI[b_]]))
assert len(cones_p) == 360
def par_pos(X, Y): return vcross(X, Y) == ((0, 0), (0, 0), (0, 0)) and qsign(vdot(X, Y)) > 0
Aid = [i for i, y in enumerate(PI) if par_pos(y, A)]; mAid = [i for i, y in enumerate(PI) if par_pos(y, tuple(neg(c) for c in A))]
assert len(Aid) == 1 and len(mAid) == 1 and Aid[0] < 110, (Aid, mAid)
Aid, mAid = Aid[0], mAid[0]
print(f"member {TAG}: corner {Aid} lies on the axis through A (and corner {mAid} on -A); scale L = {L}", flush=True)
# dodecahedron point ids
dpts = []
def did(X):
    if X not in dpts: dpts.append(X)
    return dpts.index(X)
cones_d = [(tuple(did(X) for X in T), T) for T in body_d]
dA = did(A); dmA = did(tuple(neg(c) for c in A))
def prep(cones, a_id, ma_id):
    out = []
    for ids, T in cones:
        uv = [(vdot(X, w), vdot(X, mv)) for X in T]
        out.append((ids, uv, a_id in ids or ma_id in ids))
    return out
CP, CD = prep(cones_p, Aid, mAid), prep(cones_d, dA, dmA)
# neighbours of A (corners sharing an edge with A): their keys and their opposites' keys = the 6 mirror-plane directions
def mirror_keys(cones, pts_int, a_id):
    nb = set()
    for ids, T in cones:
        if a_id in ids[1:]:
            for j in ids[1:]:
                if j != a_id: nb.add(j)
    ks = set()
    for j in nb:
        X = pts_int[j]
        for s_ in (1, -1):
            Y = tuple(qsc(s_, c) for c in X); ks.add(key(vdot(Y, w), vdot(Y, mv)))
    return ks, nb
MKp, NBp = mirror_keys(cones_p, PI, Aid); MKd, NBd = mirror_keys(cones_d, dpts, dA)
print(f"neighbours of the axis corner: member {len(NBp)}, dodecahedron {len(NBd)}; mirror keys {len(MKp)}, {len(MKd)}; equal: {MKp == MKd}", flush=True)
# ---------- whole-shell triples (cone independent) ----------
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def prim_triples(n):
    S = set()
    for a, b, c in comps(n):
        for o in OFFS: S.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
    if n >= 1:
        for a, b, c in comps(n - 1):
            for o in OFFS: S.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
    P = set()
    for t in S:
        g = math.gcd(math.gcd(t[0], t[1]), t[2])
        if g: P.add((t[0] // g, t[1] // g, t[2] // g))
    return P
def kind(t): z = sum(1 for x in t if x == 0); return 'I' if z == 0 else ('W' if z == 1 else 'V')
def i3(n): return (9 * n * n - 3 * n + 2) // 2 if n >= 1 else 0
def i2(n): return 6 * n + 1 - 2 * (n % 3 == 0) if n >= 1 else 0
def mult_label(u1, u2):   # class of u1/u2 in K* modulo positive rationals
    q = qmul(u1, (u2[0], -u2[1]))      # u1 conj(u2) = (u1/u2) N(u2)
    if q[1] == 0: return 'Q'
    r = Fr(q[0], q[1]); return f"{r}{'+' if q[1] > 0 else '-'}"
def shell(cones, n, mk, detail):
    P = prim_triples(n)
    cls = {}
    for ids, uv, ax in cones:
        (u1, v1), (u2, v2), (u3, v3) = uv
        for t in P:
            a, b, c = t
            u = (a * u1[0] + b * u2[0] + c * u3[0], a * u1[1] + b * u2[1] + c * u3[1])
            v = (a * v1[0] + b * v2[0] + c * v3[0], a * v1[1] + b * v2[1] + c * v3[1])
            if u == (0, 0) and v == (0, 0): continue
            k = key(u, v)   # a ray met in an axis cone is an axis ray, even if also met in a middle cone (shared wall)
            e = cls.get(k)
            if e is None: e = cls[k] = [False, {}]
            if ax: e[0] = True
            if detail:
                rid = tuple(sorted((i, x) for i, x in zip(ids, t) if x))
                z = e[1].get(rid)
                if z is None or (ax and not z[0]): e[1][rid] = (ax, kind(t), u if u != (0, 0) else v, ids, t)
    if not detail: return dict(a=len(cls)), set(cls)
    AX = sum(1 for e in cls.values() if e[0])
    mids = {rid: z for e in cls.values() for rid, z in e[1].items() if not z[0]}
    R = len(mids); Rk = Counter(z[1] for z in mids.values())
    Mr = sum(1 for k, e in cls.items() if k in mk for rid, z in e[1].items() if not z[0])
    Xc = AX + R - Mr - len(cls)
    kinds = Counter(); mults = Counter(); pairs = Counter(); Xsum = 0; merged = []
    for k, e in cls.items():
        if k in mk: continue
        mem = [z for z in e[1].values() if not z[0]]
        c_ = len(mem) + (1 if e[0] else 0) - 1
        if c_ <= 0: continue
        Xsum += c_
        kinds[''.join(sorted(z[1] for z in mem)) + ('+X' if e[0] else '')] += c_
        merged.append(dict(axis=e[0], rays=[dict(cone=list(z[3]), t=list(z[4]), kind=z[1]) for z in mem]))
        if len(mem) >= 2:
            b0 = mem[0]
            for z in mem[1:]:
                mults[mult_label(z[2], b0[2]) if (z[2][0] != 0 or z[2][1] != 0) else '?'] += 1
    return dict(a=len(cls), AX=AX, R=R, R_kinds=dict(Rk), M=Mr, X=Xc, X_by_classes=Xsum, kinds=dict(kinds), mults=dict(mults.most_common(25)),
                merged_classes=merged if len(merged) <= 200 else None), set(cls)
res = dict(member=TAG, mu=M['mu'], rho=M['rho'], s=M['s'], depth=M['depth'], shells=[])
okall = True
for n in range(NMAX + 1):
    rp, Kp = shell(CP, n, MKp, True)
    row = dict(n=n, member=rp)
    if n <= NDOD:
        rd, Kd = shell(CD, n, MKd, True)
        row['dodecahedron'] = rd; row['common'] = len(Kp & Kd)
        row['dod_R_closed'] = (48 * i3(n) + 66 * i2(n) + 18) if n >= 1 else None
    row['member_R_closed'] = (348 * i3(n) + 516 * i2(n) + 168) if n >= 1 else None
    okall &= rp['X'] == rp['X_by_classes']
    res['shells'].append(row)
    print(f"PROGRESS {(n + 1) / (NMAX + 1):.3f} n={n} member a={rp['a']} AX={rp['AX']} R={rp['R']} (closed {row['member_R_closed']}) M={rp['M']} X={rp['X']}"
          + (f" | dod a={rd['a']} AX={rd['AX']} R={rd['R']} M={rd['M']} X={rd['X']} | common {row['common']}" if n <= NDOD else '') + f" t {time.time() - t0:.0f}s", flush=True)
    json.dump(res, open(os.path.join(HERE, f'../results/shells_{TAG}.json'), 'w'), indent=0)
# regression: the dodecahedron terms must equal the 21 Dec study's whole_R1
ref = json.load(open(os.path.join(OLD, '../results/whole_shells_R1.json')))['dodecahedron']['whole_R1']
reg = all(r['dodecahedron']['a'] == ref[r['n']] for r in res['shells'] if 'dodecahedron' in r)
print("regression: dodecahedron terms equal the 21 Dec study:", reg)
okall &= reg
print("FINAL ok" if okall else "FINAL FAIL")
