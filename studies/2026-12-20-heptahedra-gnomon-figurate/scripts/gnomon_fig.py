# Heptahedra gnomon figurate numbers, EXACT (20 Dec 2026). DICTO's idea, his words: "surely 3d heptahedral gnomons could give
# figures"; he chose figurate numbers. With Claude (Anthropic).
# PURPOSE: treat shell n of the DICTO Heptahedra construction as the gnomon of the growing solid and count, exactly, per gnomon and
# for the growing figure (core + shells 1..n): pieces, corners, edges, faces (inner / outer), Euler characteristic, boundary corners.
# GEOMETRY (hgeom.py, exact integer / Q(sqrt5) vectors, unchanged from the angle-sequence study): one cone (O; T1, T2, T3) per body
# piece. In cone coordinates (unit = 1/3 of T1, T2, T3) the piece (a, b, c) is the half box p + {0 <= x, y, z <= 2, x + y + z <= 3},
# p = 2(a, b, c); shell n = the pieces with a + b + c = n. A point with coordinates (x, y, z) >= 0 in a cone is identified by the
# rays that carry its nonzero coordinates (the cones form a fan, so this representation is unique); CHECK X compares this identity
# with the exact coordinates (hgeom.comb) for shells <= NX: same key <=> same exact point.
# COUNTS
#  gnomon (shell n alone, its own corners / edges / faces): Vs, Es, Fs; a face is INNER if two pieces of the shell have it, OUTER
#    if one has it. The shell is a cell complex as it stands (asserted: no corner inside an edge, no edge inside a face), so
#    chi_s = Vs - Es + Fs - Cs is its Euler characteristic.
#  growing figure (shells 0..n), LITERAL: distinct piece corners V, piece edges E, piece faces F (as point sets).
#  growing figure, CELL COMPLEX (convention for the Euler characteristic): a long edge is cut where a corner of the figure lies
#    inside it; a pentagon is cut along an edge of the figure that crosses it (the triangle of the piece below). Cuts are found by
#    testing the figure itself, not by a rule. Edges ER, faces FR, inner faces (in two pieces), outer faces (in one piece = on the
#    boundary of the figure), chi = V - ER + FR - C. Boundary corners = corners of outer faces.
#  CONTROL chi_fine: an independent decomposition of the figure into the cells of the planes x, y, z, x + y + z = integer of each
#    cone (12 tetrahedra / octahedra per piece), shells <= NF: chi_fine = V - E + F - C of that complex must equal chi.
# Usage: python3 gnomon_fig.py SOLID NMAX NX NF  -> gnomon_fig_SOLID.json ; prints PROGRESS lines; last line "FINAL ok" only if all
# checks hold.
import sys, json, time, itertools
import hgeom
nm, NMAX, NX, NF = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
cones, verts, A = hgeom.solid(nm)
rid = {}
CR = [tuple(rid.setdefault(T, len(rid)) for T in cone) for cone in cones]
N, R = len(CR), len(rid)
wallc = {}
for r in CR:
    for pr in itertools.combinations(sorted(r), 2): wallc[pr] = wallc.get(pr, 0) + 1
W = len(wallc)
ok = True
fan_ok = all(v == 2 for v in wallc.values()) and R - W + N == 2 and all(hgeom.qsign(hgeom.det3(*c)) != 0 for c in cones)
ok &= fan_ok
def pkey(r, c):
    it = sorted((r[i], c[i]) for i in range(3) if c[i])
    k = 0
    for a, b in it: k = k * 16384 + (a + 1) * 256 + b
    return k
def supp(k):                       # set of ray ids of a point key
    s = set()
    while k: s.add((k % 16384) // 256); k //= 16384
    return s
E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
def add(p, q, s=1): return (p[0] + s * q[0], p[1] + s * q[1], p[2] + s * q[2])
# piece corners: index 0 apex; 1 + i: 2e_i; C2[i][j]: 2e_i + e_j
OFF = [(0, 0, 0)] + [add((0, 0, 0), e, 2) for e in E3]; C2 = {}
for i in range(3):
    for j in range(3):
        if i != j: C2[(i, j)] = len(OFF); OFF.append(add(add((0, 0, 0), E3[i], 2), E3[j]))
LONG = [(0, 1 + i, i) for i in range(3)]                                   # (corner, corner, axis)
EDG = []                                                                   # the 12 short edges
for i in range(3):
    j, k = [x for x in range(3) if x != i]
    EDG += [(1 + i, C2[(i, j)]), (1 + i, C2[(i, k)]), (C2[(i, j)], C2[(i, k)])]
for i, j in ((0, 1), (0, 2), (1, 2)): EDG.append((C2[(i, j)], C2[(j, i)]))
TRI = [(1 + i,) + tuple(C2[(i, j)] for j in range(3) if j != i) for i in range(3)]
HEX = (C2[(0, 1)], C2[(1, 0)], C2[(1, 2)], C2[(2, 1)], C2[(2, 0)], C2[(0, 2)])
PEN = []                                                                   # pentagon in the plane x_k = p_k: corners, axes (i, j)
for k in range(3):
    i, j = [x for x in range(3) if x != k]
    PEN.append(((0, 1 + i, C2[(i, j)], C2[(j, i)], 1 + j), i, j))
assert len(OFF) == 10 and len(EDG) == 12
def ekey(a, b): return (a << 24) | b if a < b else (b << 24) | a
def fkey(vs):
    k = 0
    for v in sorted(vs): k = (k << 24) | (v + 1)
    return k
PID = {}; PKEY = []                 # point key -> id (growing figure corners), id -> key
exact = {}; exact_inv = {}; x_ok = True
EL = set(); FL = {}                 # literal edges, faces (count of pieces)
ER = set(); FR = {}; FRV = {}       # cell complex edges; faces: key -> number of pieces, key -> corners
bc = []                             # per corner: number of outer faces at it
pend_long = {}                      # mid key -> list of (id0, id1)
pend_pen = {}                       # (midkey_i, midkey_j) -> list of (pentagon face key, apex id, corner ids)
def fr_add(vs, mult=1):
    k = fkey(vs)
    for _ in range(mult):
        c = FR.get(k, 0); FR[k] = c + 1
        if c == 0:
            FRV[k] = vs
            for v in vs: bc[v] += 1
        elif c == 1:
            for v in vs: bc[v] -= 1
    return k
def fr_del(k):
    c = FR.pop(k); vs = FRV.pop(k)
    if c == 1:
        for v in vs: bc[v] -= 1
    return c
fine = dict(V=set(), E=set(), F=set(), C=0)
OCT_OPP = {(0, 5), (1, 4), (2, 3)}
def fine_piece(r, p):
    P = {}
    def g(q):
        if q not in P: P[q] = pkey(r, q)
        return P[q]
    for c in itertools.product((0, 1), repeat=3):
        s = sum(c)
        if s == 3: continue
        q = add(p, c); cells = []
        t1 = [q] + [add(q, e) for e in E3]
        oc = [add(q, e) for e in E3] + [add(q, (1, 1, 0)), add(q, (1, 0, 1)), add(q, (0, 1, 1))]   # opposite pairs (0,5), (1,4), (2,3)
        t2 = [add(q, (1, 1, 0)), add(q, (1, 0, 1)), add(q, (0, 1, 1)), add(q, (1, 1, 1))]
        if s == 0: cells = [(t1, 0), (oc, 1), (t2, 0)]
        elif s == 1: cells = [(t1, 0), (oc, 1)]
        else: cells = [(t1, 0)]
        for vs, isoct in cells:
            ks = [g(v) for v in vs]; fine['C'] += 1
            fine['V'].update(ks)
            for a, b in itertools.combinations(range(len(ks)), 2):
                if isoct and (a, b) in OCT_OPP: continue
                fine['E'].add((min(ks[a], ks[b]), max(ks[a], ks[b])))
            for tr in itertools.combinations(range(len(ks)), 3):
                if isoct and any(pr in OCT_OPP for pr in itertools.combinations(tr, 2)): continue
                fine['F'].add(tuple(sorted(ks[x] for x in tr)))
rows = []; t0 = time.time(); cx_ok = True; C = 0
for n in range(NMAX + 1):
    Vs = set(); Es = set(); Fs = {}; Cs = 0; mids_s = []; chords_s = []
    new_ids = []
    for ci, r in enumerate(CR):
        for a in range(n + 1):
            for b in range(n + 1 - a):
                p = (2 * a, 2 * b, 2 * (n - a - b)); Cs += 1
                ids = []
                for o in OFF:
                    q = add(p, o); k = pkey(r, q); v = PID.get(k)
                    if v is None:
                        v = len(PKEY); PID[k] = v; PKEY.append(k); bc.append(0); new_ids.append(v)
                    if n <= NX:
                        X = hgeom.comb(cones[ci], q)
                        if exact.setdefault(k, X) != X or exact_inv.setdefault(X, k) != k: x_ok = False
                    ids.append(v)
                Vs.update(ids)
                mk = [pkey(r, add(p, e)) for e in E3]
                # edges
                for x, y in EDG:
                    k = ekey(ids[x], ids[y]); Es.add(k); EL.add(k); ER.add(k)
                for x, y, ax in LONG:
                    k = ekey(ids[x], ids[y]); Es.add(k); mids_s.append(mk[ax])
                    if k not in EL:
                        EL.add(k); ER.add(k); pend_long.setdefault(mk[ax], []).append((ids[x], ids[y]))
                # faces
                for f in TRI + [HEX]:
                    vs = tuple(ids[x] for x in f); k = fkey(vs); Fs[k] = Fs.get(k, 0) + 1; FL[k] = FL.get(k, 0) + 1; fr_add(vs)
                for f, i, j in PEN:
                    vs = tuple(ids[x] for x in f); k = fkey(vs); Fs[k] = Fs.get(k, 0) + 1; FL[k] = FL.get(k, 0) + 1
                    ch = (mk[i], mk[j]) if mk[i] < mk[j] else (mk[j], mk[i]); chords_s.append(ch)
                    if k in FR: fr_add(vs)
                    elif ch in pend_pen and pend_pen[ch][0] == 'split':        # this pentagon was cut before: add its two parts
                        _, tri, hx = pend_pen[ch]; fr_add(tri); fr_add(hx)
                    else:
                        fr_add(vs); pend_pen[ch] = ('whole', k, vs, (mk[i], mk[j]))
                if n <= NF: fine_piece(r, p)
    C += Cs
    # cuts of the growing figure, found by test
    for m in [m for m in pend_long if m in PID]:
        mv = PID[m]
        for x, y in pend_long.pop(m):
            ER.discard(ekey(x, y)); ER.add(ekey(x, mv)); ER.add(ekey(mv, y))
    for ch, val in list(pend_pen.items()):
        if val[0] != 'whole': continue
        _, k, vs, (m1, m2) = val
        if m1 in PID and m2 in PID and ekey(PID[m1], PID[m2]) in ER:
            v1, v2 = PID[m1], PID[m2]; c = fr_del(k)
            tri = (vs[0], v1, v2); hx = (v1, vs[1], vs[2], vs[3], vs[4], v2)
            fr_add(tri, c); fr_add(hx, c); pend_pen[ch] = ('split', tri, hx)
        elif FR[k] == 1 and (m1 in PID or m2 in PID): cx_ok = False           # an outer whole pentagon with a corner on its rim
    # the cell complex is proper: no remaining long edge has a corner inside (done above); the shell alone: no corner of the
    # shell inside one of its long edges, no chord of a pentagon is an edge of the shell
    shell_keys = {PKEY[v] for v in Vs}
    shell_ok = not any(m in shell_keys for m in mids_s) and not any(a in shell_keys and b in shell_keys and ekey(PID[a], PID[b]) in Es for a, b in chords_s)
    cx_ok &= shell_ok
    # strata of the shell's own corners / edges / faces: number of rays carrying them (3 cone interior, 2 wall, 1 ray, 0 centre)
    sv = [0] * 4; se = [0] * 4; sf = [0] * 4
    for v in Vs: sv[len(supp(PKEY[v]))] += 1
    for k in Es: se[len(supp(PKEY[k >> 24]) | supp(PKEY[k & 0xFFFFFF]))] += 1
    for k in Fs:
        s = set(); kk = k
        while kk: s |= supp(PKEY[(kk & 0xFFFFFF) - 1]); kk >>= 24
        sf[len(s)] += 1
    Fs_in = sum(1 for c in Fs.values() if c == 2); Fs_out = sum(1 for c in Fs.values() if c == 1)
    assert Fs_in + Fs_out == len(Fs)
    FR_in = sum(1 for c in FR.values() if c == 2); FR_out = sum(1 for c in FR.values() if c == 1)
    assert FR_in + FR_out == len(FR)
    row = dict(n=n, Cs=Cs, Vs=len(Vs), Es=len(Es), Fs=len(Fs), Fs_in=Fs_in, Fs_out=Fs_out, chi_s=len(Vs) - len(Es) + len(Fs) - Cs,
               Vs_new=len(new_ids), strata_V=sv, strata_E=se, strata_F=sf,
               C=C, V=len(PID), E=len(EL), F=len(FL), F_shared=sum(1 for c in FL.values() if c == 2),
               ER=len(ER), FR=len(FR), FR_in=FR_in, FR_out=FR_out, chi=len(PID) - len(ER) + len(FR) - C,
               B=sum(1 for x in bc if x > 0))
    if n <= NF:
        row['chi_fine'] = len(fine['V']) - len(fine['E']) + len(fine['F']) - fine['C']
        row['fine'] = [len(fine['V']), len(fine['E']), len(fine['F']), fine['C']]
        ok &= row['chi_fine'] == row['chi']
    rows.append(row)
    print(f"PROGRESS {(n + 1) ** 4 / (NMAX + 1) ** 4:.3f} {nm} shell {n}: gnomon C {Cs} V {len(Vs)} E {len(Es)} F {len(Fs)} (in {Fs_in}) chi {row['chi_s']} | "
          f"figure C {C} V {row['V']} E {row['E']}/{row['ER']} F {row['F']}/{row['FR']} in {FR_in} out {FR_out} chi {row['chi']}"
          f"{' fine ' + str(row['chi_fine']) if n <= NF else ''} B {row['B']} t {time.time() - t0:.0f}s", flush=True)
ok &= x_ok and cx_ok
json.dump(dict(solid=nm, N=N, W=W, R=R, NMAX=NMAX, NX=NX, NF=NF, checks=dict(fan=bool(fan_ok), exact_identity=bool(x_ok), cell_complex=bool(cx_ok),
               chi_fine=all(r['chi_fine'] == r['chi'] for r in rows if 'chi_fine' in r)), rows=rows), open(f'gnomon_fig_{nm}.json', 'w'))
print(f"{nm}: N {N} W {W} R {R}; checks fan {fan_ok} exact identity {x_ok} cell complex {cx_ok} chi_fine {all(r['chi_fine'] == r['chi'] for r in rows if 'chi_fine' in r)}")
print("FINAL ok" if ok else "FINAL FAIL")
