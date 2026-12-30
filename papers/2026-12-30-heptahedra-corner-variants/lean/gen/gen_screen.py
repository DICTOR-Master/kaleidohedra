"""Generate the certificates of the search of Section 5 for CornerVariants/Screen.lean, exact in Q(sqrt5).

Usage: python3 gen_screen.py <outdir>   (writes CornerVariants/Scr*.lean and ScreenCount*.lean into <outdir>)
The cones: the five solids of gen_sets.py, the apex at the centre, at corner 0, at the edge midpoint and at the centre of
face 0 (the points of the tables), every face whose plane does not contain the apex, the triangle faces kept, the square
and pentagon faces split by #126's split and by the fan from each corner. Classes up to similarity with the apex kept
apart are found here from the six squared edge lengths divided by their sum, least over the six orders of the base, and
the sign of the determinant (as in ../../scripts/exact_screens.py); Lean checks every certificate: for every cone an even
order of the base and a scale with the squared edges proportional to those of its class representative (psim_of_pairs),
for mirror images an order with an improper map (ssim_of_pairs), and for the representatives the exact values of the
invariants jinv and kinv, strictly increasing. With Claude (Anthropic).
"""
import sys, os
from fractions import Fraction as Fr
from gen_sets import Q5, lean, build, NAMES, dot, sub, det

PERM = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
PSIGN = [1, -1, -1, 1, 1, -1]
SOL = ["T", "C", "O", "D", "I"]
LO, HI = Fr(22360679774, 10 ** 10), Fr(22360679775, 10 ** 10)
CHUNK = int(os.environ.get("SCR_CHUNK", "60"))


def sqn(u): return dot(u, u)
def key(x): return (x.a, x.b)


def provable_pos(x):
    """x > 0 follows from LO < sqrt5 < HI by one linear step."""
    a, b = x.a, x.b
    if b == 0: return a > 0
    return a + b * (LO if b > 0 else HI) > 0


def solid_cones(name):
    S = build(name)
    F, K, nV, nP, Pt, fv, Z, N = S["F"], S["K"], S["nV"], S["nP"], S["Pt"], S["fv"], S["Z"], S["N"]
    ia = [0, 0, nP - 1, nV]
    zero = [Q5(0)] * 3
    sps = [None] if K == 3 else [("l", j) for j in range(K)] + [("r", j, i) for j in range(K) for i in range(K - 2)]

    def tri(f, sp):
        if K == 3: return [fv[f][0], fv[f][1], fv[f][2]]
        if sp[0] == "l": return [nV + f, fv[f][sp[1]], fv[f][(sp[1] + 1) % K]]
        j, i = sp[1], sp[2]
        return [fv[f][j], fv[f][(j + i + 1) % K], fv[f][(j + i + 2) % K]]

    cones = []
    for a in range(4):
        A = zero if a == 0 else Pt[ia[a]]
        for f in range(F):
            if a != 0 and Z[f][ia[a]]: continue
            for sp in sps:
                P = tri(f, sp)
                X = [Pt[p] for p in P]
                av = [sqn(sub(X[i], A)) for i in range(3)]
                bv = [sqn(sub(X[(i + 1) % 3], X[(i + 2) % 3])) for i in range(3)]
                d = det(sub(X[0], A), sub(X[1], A), sub(X[2], A))
                assert d.sign() > 0, (name, a, f, sp)
                s = sum(av, Q5(0)) + sum(bv, Q5(0))
                seqs = []
                for t in range(6):
                    p = PERM[t]
                    seqs.append((tuple(key(av[p[i]] / s) for i in range(3)) + tuple(key(bv[p[i]] / s) for i in range(3)),
                                 PSIGN[t]))
                k0 = min(x for x, _ in seqs)
                signs = {sg for x, sg in seqs if x == k0}
                orient = 0 if len(signs) == 2 else signs.pop()
                cones.append(dict(solid=name, a=a, f=f, sp=sp, P=P, A=A, ap=(None if a == 0 else ia[a]), av=av, bv=bv,
                                  det=d, S=s, tkey=k0, akey=(k0, orient)))
    # orientation of every (face, triangle)
    ori = {}
    for f in range(F):
        for sp in sps:
            P = tri(f, sp)
            u, v = sub(Pt[P[1]], Pt[P[0]]), sub(Pt[P[2]], Pt[P[0]])
            c = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
            t0 = [t for t in range(3) if not N[f][t].iszero()][0]
            kap = c[t0] / N[f][t0]
            assert all(c[t] == kap * N[f][t] for t in range(3)) and kap.sign() > 0
            ori[(f, sp)] = kap
    return S, ia, sps, cones, ori


def ixs(name, c):
    """The Lean index of a cone (without the proof)."""
    if c["sp"] is None: return f"({c['a']}, {c['f']})"
    sp = c["sp"]
    s = f"Sum.inl {sp[1]}" if sp[0] == "l" else f"Sum.inr ({sp[1]}, {sp[2]})"
    return f"({c['a']}, {c['f']}, {s})"


def tag(c):
    sp = c["sp"]
    if sp is None: return f"{c['a']}_{c['f']}"
    return f"{c['a']}_{c['f']}_" + (f"l{sp[1]}" if sp[0] == "l" else f"r{sp[1]}_{sp[2]}")


def find_cert(c, r, proper):
    """An order s and scale k with r's squared edges = k * c's, in the order s."""
    k = r["S"] / c["S"]
    for s in range(6):
        if proper and PSIGN[s] != 1: continue
        p = PERM[s]
        if all(r["av"][p[i]] == k * c["av"][i] and r["bv"][p[i]] == k * c["bv"][i] for i in range(3)):
            return s, k
    return None


def main():
    out = sys.argv[1]
    os.makedirs(os.path.join(out, "CornerVariants"), exist_ok=True)
    data = {nm: solid_cones(nm) for nm in SOL}
    allc = [c for nm in SOL for c in data[nm][3]]
    akeys, tkeys = {}, {}
    for c in allc:
        akeys.setdefault(c["akey"], []).append(c)
        tkeys.setdefault(c["tkey"], []).append(c)
    nA, nT = len(akeys), len(tkeys)
    shA = [k for k, v in akeys.items() if len({c["solid"] for c in v}) > 1]
    shT = [k for k, v in tkeys.items() if len({c["solid"] for c in v}) > 1]
    sys.stderr.write(f"cones {len(allc)}; classes apart {nA}, together {nT}; shared apart {len(shA)}, together {len(shT)}\n")
    assert (nA, nT, len(shA), len(shT)) == (223, 142, 1, 1)
    assert {c["solid"] for c in akeys[shA[0]]} == {"T", "O"}
    # local representatives
    loc = {}
    for nm in SOL:
        cs = data[nm][3]
        lrA, lrT = [], []
        for c in cs:
            if all(r["akey"] != c["akey"] for r in lrA): lrA.append(c)
        for r in lrA:
            if all(t["tkey"] != r["tkey"] for t in lrT): lrT.append(r)
        loc[nm] = (lrA, lrT)
        sys.stderr.write(f"{nm}: {len(cs)} cones, {len(lrA)} classes apart, {len(lrT)} together\n")
    # global representatives: the local ones, the shared class from T only
    regA = shA[0]
    gA = [r for nm in SOL for r in loc[nm][0] if not (nm == "O" and r["akey"] == regA)]
    gT = [r for nm in SOL for r in loc[nm][1] if not (nm == "O" and r["tkey"] == regA[0])]
    assert len(gA) == 223 and len(gT) == 142

    # invariants: find parameters
    def zs(c, t): return [(c["av"][i] + Q5(t) * c["bv"][i]) / c["S"] for i in range(3)]

    def J(c, P):
        t, w1, w2, w3, _ = P
        return sum((Q5(w1) * z + Q5(w2) * z * z + Q5(w3) * z * z * z for z in zs(c, t)), Q5(0))

    def Kv(c, P):
        z = zs(c, P[0])
        return J(c, P) + Q5(P[4]) * ((z[0] - z[1]) * (z[1] - z[2]) * (z[2] - z[0]))

    def ok(vals):
        vs = sorted(vals, key=lambda x: (x.f(), x.a, x.b))
        if len(set(vs)) != len(vs): return None
        if not all(provable_pos(vs[i + 1] - vs[i]) for i in range(len(vs) - 1)): return None
        return True

    P = None
    for t in (3, 2, 5, 7, 11, 13):
        for w in ((1, 1, 1), (1, 2, 3), (1, 3, 7), (2, 5, 11), (1, -2, 5), (3, 1, -4)):
            for dl in (Fr(1, 100), Fr(1, 7), Fr(1, 1000), Fr(3, 10)):
                cand = (t, w[0], w[1], w[2], dl)
                if ok([J(c, cand) for c in gT]) and ok([Kv(c, cand) for c in gA]):
                    P = cand; break
            if P: break
        if P: break
    assert P, "no separating parameters"
    sys.stderr.write(f"parameters t={P[0]} w={P[1:4]} delta={P[4]}\n")
    pt, pw1, pw2, pw3, pdl = P

    def num(x):
        x = Fr(x)
        if x.denominator == 1: return f"({x.numerator})" if x < 0 else str(x.numerator)
        return f"({x.numerator} / {x.denominator})"
    JS = f"jinv {num(pt)} {num(pw1)} {num(pw2)} {num(pw3)}"
    KS = f"kinv {num(pt)} {num(pw1)} {num(pw2)} {num(pw3)} {num(pdl)}"
    ZT = num(pt)
    gA.sort(key=lambda c: Kv(c, P).f())
    gT.sort(key=lambda c: J(c, P).f())
    for i in range(222): assert provable_pos(Kv(gA[i + 1], P) - Kv(gA[i], P))
    for i in range(141): assert provable_pos(J(gT[i + 1], P) - J(gT[i], P))

    files = []

    def write(fn, text):
        with open(os.path.join(out, "CornerVariants", fn + ".lean"), "w") as fh: fh.write(text)
        files.append(fn)

    head = lambda title, body: f"/-!\n# {title}\n\n{body}\n\nWith Claude (Anthropic).\n-/\n"
    simps = {}
    for nm in SOL:
        S, ia, sps, cones, ori = data[nm]
        F, K, nP = S["F"], S["K"], S["nP"]
        fan = K > 3
        lrA, lrT = loc[nm]
        ix = "SIx"
        simps[nm] = (f"scone, fcone, apx, splTri, fv, cf, ia, av, bv, perm3, lrA, scr_simp" if fan else
                     f"scone, tcone, apx, fv, ia, av, bv, perm3, lrA, scr_simp")
        SIMP = simps[nm]
        # ---------- data module
        o = []
        w = o.append
        w(f"import CornerVariants.Screen\nimport CornerVariants.Solid{nm}\n")
        w(head(f"Section 5, the {NAMES[nm]}: its cones, squared edges and orientations (generated by `gen/gen_screen.py`)",
               f"{len(cones)} cones: the apex at the centre, corner `Pt 0`, edge midpoint `Pt {nP - 1}`, face centre "
               f"`Pt {S['nV']}`, every face not containing it" + (", #126's split and the fans from each corner"
                                                                   if fan else "") + f"; {len(lrA)} classes up to "
               f"similarity (apex apart) with mirror images apart, {len(lrT)} together (representatives `lrA`, `lrT`). "
               f"The squared distances used (`scr_simp`), the orientation of every triangle like the outer normal of its "
               f"face, and so the positive determinant of every cone (`det_pos`), are checked here from the coordinates."))
        w(f"namespace CornerVariants.Solid{nm}\n\nopen CornerVariants\n")
        w(f"/-- The apexes: centre (unused index), corner, edge midpoint, face centre. -/")
        w(f"def ia : Fin 4 → Fin {nP} := ![0, 0, {ia[2]}, {ia[3]}]\n")
        if fan:
            w(f"/-- The cones of the search. -/\nabbrev SIx := FIx {K} Z ia\n")
            w(f"noncomputable def scone : SIx → Cn := fcone Pt Z fv cf ia\n")
        else:
            w(f"/-- The cones of the search. -/\nabbrev SIx := TIx Z ia\n")
            w(f"noncomputable def scone : SIx → Cn := tcone Pt Z fv ia\n")
        w(f"/-- Class representatives, mirror images apart. -/")
        w(f"def lrA : Fin {len(lrA)} → SIx :=\n  ![" + ", ".join(f"⟨{ixs(nm, r)}, rfl⟩" for r in lrA) + "]\n")
        w(f"/-- Class representatives, mirror images together (a part of `lrA`). -/")
        w(f"def lrT : Fin {len(lrT)} → SIx :=\n  ![" + ", ".join(f"lrA {lrA.index(t)}" for t in lrT) + "]\n")
        pairs = set()
        for c in cones:
            P_ = c["P"]
            for i in range(3):
                pairs.add((P_[i], c["ap"]))
                pairs.add((P_[(i + 1) % 3], P_[(i + 2) % 3]))
        for (p, qq) in sorted(pairs, key=lambda t: (t[0], -1 if t[1] is None else t[1])):
            Pt_ = S["Pt"]
            if qq is None:
                v = sqn(Pt_[p])
                w(f"@[scr_simp] lemma sq_{p}_c : sqn (Pt {p}) = {lean(v)} := by simp [sqn, Pt] <;> s5sign\n")
            else:
                v = sqn(sub(Pt_[p], Pt_[qq]))
                w(f"@[scr_simp] lemma sq_{p}_{qq} : sqn (Pt {p} - Pt {qq}) = {lean(v)} := by simp [sqn, Pt] <;> s5sign\n")
        w(f"end CornerVariants.Solid{nm}")
        write(f"Scr{nm}", "\n".join(o))
        o = []
        w = o.append
        w(f"import CornerVariants.Scr{nm}\n")
        w(head(f"Section 5, the {NAMES[nm]}: orientations and determinants (generated by `gen/gen_screen.py`)",
               "Every triangle of the search is oriented like the outer normal of its face, so every cone has positive "
               "determinant (`det_pos`); the number of cones (`card`)."))
        w(f"namespace CornerVariants.Solid{nm}\n\nopen CornerVariants\n")
        w(f"set_option maxRecDepth 100000 in\ntheorem card : Fintype.card SIx = {len(cones)} := by decide\n")
        w(f"lemma Hpos (f : Fin {F}) : 0 < H f := by fin_cases f <;> simp [H] <;> s5sign\n")
        trip = (lambda f, sp: f"(splTri fv cf {f} {sp})") if fan else (lambda f, sp: f"(fv {f})")
        for (f, sp), kap in ori.items():
            if fan:
                if sp[0] == "r" and not sp[2] + 2 < K: continue
                spl = f"(Sum.inl {sp[1]})" if sp[0] == "l" else f"(Sum.inr ({sp[1]}, {sp[2]}))"
                tg = f"{f}_" + (f"l{sp[1]}" if sp[0] == "l" else f"r{sp[1]}_{sp[2]}")
                T_ = f"splTri fv cf {f} {spl}"
                w(f"lemma ori_{tg} : crs (Pt ({T_} 1) - Pt ({T_} 0)) (Pt ({T_} 2) - Pt ({T_} 0)) = ({lean(kap)} : ℝ) • N {f} := by")
                w(f"  funext r; fin_cases r <;> simp [crs, splTri, fv, cf, Pt, N] <;> s5sign\n")
            else:
                w(f"lemma ori_{f} : crs (Pt (fv {f} 1) - Pt (fv {f} 0)) (Pt (fv {f} 2) - Pt (fv {f} 0)) = ({lean(kap)} : ℝ) • N {f} := by")
                w(f"  funext r; fin_cases r <;> simp [crs, fv, Pt, N] <;> s5sign\n")
        if fan:
            w(f"theorem hori (f : Fin {F}) (sp : Spl {K}) (h : splOK sp = true) : ∃ κ : ℝ, 0 < κ ∧")
            w(f"    crs (Pt (splTri fv cf f sp 1) - Pt (splTri fv cf f sp 0)) (Pt (splTri fv cf f sp 2) - Pt (splTri fv cf f sp 0)) = κ • N f := by")
            w(f"  fin_cases f <;> rcases sp with j | ⟨j, i⟩ <;> fin_cases j <;> (try fin_cases i)")
            ex = []
            for f in range(F):
                for j in range(K):
                    ex.append(f"⟨_, by s5sign, ori_{f}_l{j}⟩")
                for j in range(K):
                    for i in range(K):
                        ex.append(f"⟨_, by s5sign, ori_{f}_r{j}_{i}⟩" if i + 2 < K else "absurd h (by decide)")
            w("  exacts [" + ", ".join(ex) + "]\n")
            w(f"theorem hon : ∀ f sp, Z f (splTri fv cf f sp 0) = true := by decide\n")
            w(f"/-- **Every cone has positive determinant.** -/")
            w(f"theorem det_pos (x : SIx) : 0 < det3 ((scone x).2 0 - (scone x).1) ((scone x).2 1 - (scone x).1) ((scone x).2 2 - (scone x).1) :=")
            w(f"  fdet_pos hZ Hpos hon hori x\n")
        else:
            w(f"theorem hori (f : Fin {F}) : ∃ κ : ℝ, 0 < κ ∧ crs (Pt (fv f 1) - Pt (fv f 0)) (Pt (fv f 2) - Pt (fv f 0)) = κ • N f := by")
            w(f"  fin_cases f")
            w("  exacts [" + ", ".join(f"⟨_, by s5sign, ori_{f}⟩" for f in range(F)) + "]\n")
            w(f"theorem hon : ∀ f, Z f (fv f 0) = true := by decide\n")
            w(f"/-- **Every cone has positive determinant.** -/")
            w(f"theorem det_pos (x : SIx) : 0 < det3 ((scone x).2 0 - (scone x).1) ((scone x).2 1 - (scone x).1) ((scone x).2 2 - (scone x).1) :=")
            w(f"  tdet_pos hZ Hpos hon hori x\n")
        w(f"end CornerVariants.Solid{nm}")
        write(f"Scr{nm}o", "\n".join(o))
        # ---------- certificate modules, by faces
        def cert_lemma(c, w):
            r = [x for x in lrA if x["akey"] == c["akey"]][0]
            if r is c: return None
            s, k = find_cert(c, r, True)
            j = lrA.index(r)
            hyp = f"(farB Z ia {c['a']} {c['f']} && splOK ({ixs(nm, c).split(', ', 2)[2][:-1]})) = true" if fan else \
                f"farB Z ia {c['a']} {c['f']} = true"
            w(f"lemma cv_{tag(c)} (h : {hyp}) : PSim (scone ⟨{ixs(nm, c)}, h⟩) (scone (lrA {j})) :=")
            w(f"  psim_of_pairs {s} (by decide) {lean(k)} (by s5sign)")
            w(f"    (fun i => by fin_cases i <;> simp [{SIMP}] <;> s5sign)")
            w(f"    (fun i => by fin_cases i <;> simp [{SIMP}] <;> s5sign) (det_pos _) (det_pos _)\n")
            return j
        byface = {}
        for c in cones: byface.setdefault(c["f"], []).append(c)
        groups, cur, n = [], [], 0
        for f in range(F):
            m = sum(1 for c in byface.get(f, []) if [x for x in lrA if x["akey"] == c["akey"]][0] is not c)
            if cur and n + m > CHUNK:
                groups.append(cur); cur, n = [], 0
            cur.append(f); n += m
        if cur: groups.append(cur)
        cvmods = []
        for gi, fs in enumerate(groups):
            o = []
            w = o.append
            w(f"import CornerVariants.Scr{nm}o\n")
            w(head(f"Section 5, the {NAMES[nm]}: certificates, faces {fs[0]}–{fs[-1]} (generated by `gen/gen_screen.py`)",
                   "For every cone over these faces an even order of the base and a scale taking its squared edges to "
                   "those of its class representative (`psim_of_pairs`): a similarity by a rotation."))
            w(f"namespace CornerVariants.Solid{nm}\n\nopen CornerVariants\n")
            for f in fs:
                jmap = {}
                for c in byface.get(f, []):
                    j = cert_lemma(c, w)
                    jmap[(c["a"], c["sp"])] = (j, c) if j is not None else (lrA.index(c), c)
                # the face's cover lemma
                if fan:
                    w("set_option maxRecDepth 100000 in")
                    w(f"lemma cover_{f} (a : Fin 4) (sp : Spl {K}) (h : (farB Z ia a {f} && splOK sp) = true) :")
                    w(f"    ∃ j, PSim (scone ⟨(a, {f}, sp), h⟩) (scone (lrA j)) := by")
                    w(f"  fin_cases a <;> rcases sp with j | ⟨j, i⟩ <;> fin_cases j <;> (try fin_cases i)")
                    ex = []
                    for a in range(4):
                        for sp in [("l", j) for j in range(K)] + [("r", j, i) for j in range(K) for i in range(K)]:
                            e = jmap.get((a, sp))
                            if e is None: ex.append("absurd h (by decide)")
                            else:
                                j, c = e
                                isrep = [x for x in lrA if x["akey"] == c["akey"]][0] is c
                                ex.append(f"⟨{j}, PSim.refl _⟩" if isrep else f"⟨{j}, cv_{tag(c)} h⟩")
                    w("  exacts [" + ", ".join(ex) + "]\n")
                else:
                    w("set_option maxRecDepth 100000 in")
                    w(f"lemma cover_{f} (a : Fin 4) (h : farB Z ia a {f} = true) :")
                    w(f"    ∃ j, PSim (scone ⟨(a, {f}), h⟩) (scone (lrA j)) := by")
                    w(f"  fin_cases a")
                    ex = []
                    for a in range(4):
                        e = jmap.get((a, None))
                        if e is None: ex.append("absurd h (by decide)")
                        else:
                            j, c = e
                            isrep = [x for x in lrA if x["akey"] == c["akey"]][0] is c
                            ex.append(f"⟨{j}, PSim.refl _⟩" if isrep else f"⟨{j}, cv_{tag(c)} h⟩")
                    w("  exacts [" + ", ".join(ex) + "]\n")
            w(f"end CornerVariants.Solid{nm}")
            fn = f"Scr{nm}cv{gi}"
            write(fn, "\n".join(o)); cvmods.append(fn)
        # ---------- cover module
        o = []
        w = o.append
        w("\n".join(f"import CornerVariants.{m}" for m in cvmods) + "\n")
        w(head(f"Section 5, the {NAMES[nm]}: every cone is similar to a representative (generated by `gen/gen_screen.py`)",
               "Mirror images apart (`cover`), and with mirror images together (`coverT`, through the improper maps "
               "`ac_j` between mirror representatives)."))
        w(f"namespace CornerVariants.Solid{nm}\n\nopen CornerVariants\n")
        if fan:
            w("set_option maxRecDepth 100000 in")
            w(f"theorem cover (x : SIx) : ∃ j, PSim (scone x) (scone (lrA j)) := by")
            w(f"  obtain ⟨⟨a, f, sp⟩, h⟩ := x")
            w(f"  fin_cases f")
            w("  exacts [" + ", ".join(f"cover_{f} a sp h" for f in range(F)) + "]\n")
        else:
            w("set_option maxRecDepth 100000 in")
            w(f"theorem cover (x : SIx) : ∃ j, PSim (scone x) (scone (lrA j)) := by")
            w(f"  obtain ⟨⟨a, f⟩, h⟩ := x")
            w(f"  fin_cases f")
            w("  exacts [" + ", ".join(f"cover_{f} a h" for f in range(F)) + "]\n")
        # improper maps
        tof = []
        for ri, r in enumerate(lrA):
            t = [x for x in lrT if x["tkey"] == r["tkey"]][0]
            tof.append(lrT.index(t))
            if t is r: continue
            s, k = find_cert(r, t, False)
            w(f"lemma ac_{ri} : SSim (scone (lrA {ri})) (scone (lrT {lrT.index(t)})) :=")
            w(f"  ssim_of_pairs {s} {lean(k)} (by s5sign)")
            w(f"    (fun i => by fin_cases i <;> simp [{SIMP}, lrT] <;> s5sign)")
            w(f"    (fun i => by fin_cases i <;> simp [{SIMP}, lrT] <;> s5sign) (det_pos _)\n")
        w(f"/-- The class with mirror images together of each representative. -/")
        w(f"def tof : Fin {len(lrA)} → Fin {len(lrT)} := ![" + ", ".join(map(str, tof)) + "]\n")
        w(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 4000000 in")
        w(f"theorem toT (j : Fin {len(lrA)}) : SSim (scone (lrA j)) (scone (lrT (tof j))) := by")
        w(f"  fin_cases j")
        ex = []
        for ri, r in enumerate(lrA):
            t = lrT[tof[ri]]
            ex.append("SSim.refl _" if t is r else f"ac_{ri}")
        w("  exacts [" + ", ".join(ex) + "]\n")
        w(f"end CornerVariants.Solid{nm}")
        write(f"Scr{nm}cov", "\n".join(o))
        # ---------- invariant modules (values for every representative), in chunks
        reps = list(enumerate(lrA))
        chunks = [reps[i:i + 40] for i in range(0, len(reps), 40)]
        for ci, ch in enumerate(chunks):
            o = []
            w = o.append
            w(f"import CornerVariants.Scr{nm}o\n")
            w(head(f"Section 5, the {NAMES[nm]}: invariants of the representatives {ch[0][0]}–{ch[-1][0]} (generated by "
                   f"`gen/gen_screen.py`)", f"Exact values of the squared edges, their sum, the `zᵢ` (`t = {pt}`), "
                   f"`{JS}` and `{KS}`."))
            w(f"namespace CornerVariants.Solid{nm}\n\nopen CornerVariants\n")
            for ri, r in ch:
                C = f"(scone (lrA {ri}))"
                for i in range(3):
                    w(f"lemma av_{ri}_{i} : av {C}.1 {C}.2 {i} = {lean(r['av'][i])} := by simp [{SIMP}] <;> s5sign\n")
                    w(f"lemma bv_{ri}_{i} : bv {C}.2 {i} = {lean(r['bv'][i])} := by simp [{SIMP}] <;> s5sign\n")
                al = ", ".join([f"av_{ri}_{i}" for i in range(3)] + [f"bv_{ri}_{i}" for i in range(3)])
                w(f"lemma ss_{ri} : ssum {C} = {lean(r['S'])} := by simp only [ssum, Fin.sum_univ_three, {al}]; s5sign\n")
                z = zs(r, pt)
                for i in range(3):
                    w(f"lemma z_{ri}_{i} : zz {ZT} {C} {i} = {lean(z[i])} := by")
                    w(f"  rw [zz, ss_{ri}, av_{ri}_{i}, bv_{ri}_{i}, div_eq_iff (ne_of_gt (by s5sign))]; s5sign\n")
                zl = ", ".join(f"z_{ri}_{i}" for i in range(3))
                w(f"lemma J_{ri} : {JS} {C} = {lean(J(r, P))} := by")
                w(f"  simp only [jinv, Fin.sum_univ_three, {zl}]; s5sign\n")
                w(f"lemma K_{ri} : {KS} {C} = {lean(Kv(r, P))} := by")
                w(f"  rw [kinv, J_{ri}, kch, sg_of_pos (det_pos _), {zl}]; s5sign\n")
            w(f"end CornerVariants.Solid{nm}")
            write(f"Scr{nm}inv{ci}", "\n".join(o))
    # ---------- the global module
    o = []
    w = o.append
    imps = []
    for nm in SOL:
        imps.append(f"Scr{nm}cov")
        imps += [f for f in files if f.startswith(f"Scr{nm}inv")]
    w("\n".join(f"import CornerVariants.{m}" for m in imps) + "\n")
    w(head("Section 5: the cones of the search, the representatives and their invariants (generated by `gen/gen_screen.py`)",
           "All cones of the search (`GIdx`, `gcone`; `sol`: the solid, 0 to 4 for T, C, O, D, I) fall into exactly 223 "
           "classes up to similarity with the apex kept apart and mirror images apart, and 142 with mirror images together "
           "(`screen_count`); in both counts exactly one class meets two solids (`shared_apart`, `shared_together`): the "
           "regular tetrahedron with its apex at a corner, from the tetrahedron's corner and the octahedron's face centre; "
           "and no cone of one solid is similar to a cone of another except these (`no_other_shared`)."))
    w("namespace CornerVariants\n\nopen CornerVariants\n\nset_option maxRecDepth 100000\n")
    w("/-- All cones of the search: the five solids. -/")
    w("abbrev GIdx := SolidT.SIx ⊕ SolidC.SIx ⊕ SolidO.SIx ⊕ SolidD.SIx ⊕ SolidI.SIx\n")
    w("noncomputable def gcone : GIdx → Cn :=\n  Sum.elim SolidT.scone (Sum.elim SolidC.scone (Sum.elim SolidO.scone "
      "(Sum.elim SolidD.scone SolidI.scone)))\n")
    w("/-- The solid of a cone: 0 to 4 for T, C, O, D, I. -/")
    w("def sol : GIdx → Fin 5 :=\n  Sum.elim (fun _ => 0) (Sum.elim (fun _ => 1) (Sum.elim (fun _ => 2) (Sum.elim (fun _ => 3) "
      "(fun _ => 4))))\n")
    inj = {"T": "Sum.inl", "C": "Sum.inr ∘ Sum.inl", "O": "Sum.inr ∘ Sum.inr ∘ Sum.inl",
           "D": "Sum.inr ∘ Sum.inr ∘ Sum.inr ∘ Sum.inl", "I": "Sum.inr ∘ Sum.inr ∘ Sum.inr ∘ Sum.inr"}
    injx = {"T": lambda e: f"Sum.inl ({e})", "C": lambda e: f"Sum.inr (Sum.inl ({e}))",
            "O": lambda e: f"Sum.inr (Sum.inr (Sum.inl ({e})))", "D": lambda e: f"Sum.inr (Sum.inr (Sum.inr (Sum.inl ({e}))))",
            "I": lambda e: f"Sum.inr (Sum.inr (Sum.inr (Sum.inr ({e}))))"}
    gref = lambda r: injx[r["solid"]](f"Solid{r['solid']}.lrA {loc[r['solid']][0].index(r)}")
    w("/-- The representatives with mirror images apart, in increasing order of `kinv`. -/")
    w("def rA : Fin 223 → GIdx :=\n  ![" + ",\n    ".join(gref(r) for r in gA) + "]\n")
    w("/-- The representatives with mirror images together, in increasing order of `jinv`. -/")
    w("def rT : Fin 142 → GIdx :=\n  ![" + ",\n    ".join(gref(r) for r in gT) + "]\n")
    w(f"noncomputable def vK : Fin 223 → ℝ :=\n  ![" + ", ".join(lean(Kv(r, P)) for r in gA) + "]\n")
    w(f"noncomputable def vJ : Fin 142 → ℝ :=\n  ![" + ", ".join(lean(J(r, P)) for r in gT) + "]\n")
    ex = [f"Solid{r['solid']}.K_{loc[r['solid']][0].index(r)}" for r in gA]
    w("set_option maxHeartbeats 2000000 in")
    w(f"theorem hvK (j : Fin 223) : {KS} (gcone (rA j)) = vK j := by")
    w("  fin_cases j\n  exacts [" + ", ".join(ex) + "]\n")
    ex = [f"Solid{r['solid']}.J_{loc[r['solid']][0].index(r)}" for r in gT]
    w("set_option maxHeartbeats 2000000 in")
    w(f"theorem hvJ (j : Fin 142) : {JS} (gcone (rT j)) = vJ j := by")
    w("  fin_cases j\n  exacts [" + ", ".join(ex) + "]\n")
    for i in range(222):
        w(f"lemma vK_lt_{i} : vK {i} < vK {i + 1} := by show ({lean(Kv(gA[i], P))} : ℝ) < {lean(Kv(gA[i + 1], P))}; s5sign'\n")
    w("theorem vK_mono : StrictMono vK := by")
    w("  refine Fin.strictMono_iff_lt_succ.2 fun i => ?_")
    w("  fin_cases i\n  exacts [" + ", ".join(f"vK_lt_{i}" for i in range(222)) + "]\n")
    for i in range(141):
        w(f"lemma vJ_lt_{i} : vJ {i} < vJ {i + 1} := by show ({lean(J(gT[i], P))} : ℝ) < {lean(J(gT[i + 1], P))}; s5sign'\n")
    w("theorem vJ_mono : StrictMono vJ := by")
    w("  refine Fin.strictMono_iff_lt_succ.2 fun i => ?_")
    w("  fin_cases i\n  exacts [" + ", ".join(f"vJ_lt_{i}" for i in range(141)) + "]\n")
    w("end CornerVariants")
    write("ScreenVals", "\n".join(o))
    o = []
    w = o.append
    w("import CornerVariants.ScreenVals\n")
    w(head("Section 5: the counts and the one shared class (generated by `gen/gen_screen.py`)",
           "Every cone is similar to a representative (`coverA`, `coverT`); the representatives are separated by the "
           "strictly increasing invariants of `ScreenVals`; the theorems `screen_count`, `shared_apart`, "
           "`shared_together`, `no_other_shared`."))
    w("namespace CornerVariants\n\nopen CornerVariants\n\nset_option maxRecDepth 100000\n")
    # local -> global maps
    regT_loc = [r for r in loc["T"][0] if r["akey"] == regA][0]
    regO_loc = [r for r in loc["O"][0] if r["akey"] == regA][0]
    jregA = gA.index(regT_loc)
    jregT = gT.index([r for r in loc["T"][1] if r["tkey"] == regA[0]][0])
    for nm in SOL:
        lrA, lrT = loc[nm]
        m = []
        for r in lrA:
            m.append(jregA if (nm == "O" and r is regO_loc) else gA.index(r))
        w(f"def locA{nm} : Fin {len(lrA)} → Fin 223 := ![" + ", ".join(map(str, m)) + "]\n")
        mt = []
        for t in lrT:
            mt.append(jregT if (nm == "O" and t["tkey"] == regA[0]) else gT.index(t))
        w(f"def locT{nm} : Fin {len(lrT)} → Fin 142 := ![" + ", ".join(map(str, mt)) + "]\n")
    # cross certificate O regular -> T regular
    oi = loc["O"][0].index(regO_loc); ti = loc["T"][0].index(regT_loc)
    s, k = find_cert(regO_loc, regT_loc, True)
    w("/-- The octahedron's regular cone (face centre over the opposite face) and the tetrahedron's corner cone. -/")
    w(f"theorem reg_OT : PSim (SolidO.scone (SolidO.lrA {oi})) (SolidT.scone (SolidT.lrA {ti})) :=")
    w(f"  psim_of_pairs {s} (by decide) {lean(k)} (by s5sign)")
    w(f"    (fun i => by fin_cases i <;> simp [SolidO.scone, SolidT.scone, tcone, apx, SolidO.fv, SolidT.fv, SolidO.ia, "
      f"SolidT.ia, av, bv, perm3, SolidO.lrA, SolidT.lrA, scr_simp] <;> s5sign)")
    w(f"    (fun i => by fin_cases i <;> simp [SolidO.scone, SolidT.scone, tcone, apx, SolidO.fv, SolidT.fv, SolidO.ia, "
      f"SolidT.ia, av, bv, perm3, SolidO.lrA, SolidT.lrA, scr_simp] <;> s5sign)")
    w(f"    (SolidO.det_pos _) (SolidT.det_pos _)\n")
    for nm in SOL:
        lrA = loc[nm][0]
        w(f"set_option maxRecDepth 100000 in")
        w(f"theorem loc{nm} (l : Fin {len(lrA)}) : PSim (Solid{nm}.scone (Solid{nm}.lrA l)) (gcone (rA (locA{nm} l))) := by")
        w(f"  fin_cases l")
        ex = ["reg_OT" if (nm == "O" and r is regO_loc) else "PSim.refl _" for r in lrA]
        w("  exacts [" + ", ".join(ex) + "]\n")
    # membership tables
    memA = {nm: [False] * 223 for nm in SOL}
    memT = {nm: [False] * 142 for nm in SOL}
    for nm in SOL:
        lrA, lrT = loc[nm]
        for r in lrA:
            jA = jregA if (nm == "O" and r is regO_loc) else gA.index(r)
            memA[nm][jA] = True
            t = [x for x in lrT if x["tkey"] == r["tkey"]][0]
            jT = jregT if (nm == "O" and t["tkey"] == regA[0]) else gT.index(t)
            memT[nm][jT] = True
    bl = lambda b: "true" if b else "false"
    w("/-- The classes (mirror images apart) met by each solid. -/")
    w("def memA : Fin 5 → Fin 223 → Bool :=\n  ![" + ",\n    ".join("![" + ", ".join(bl(b) for b in memA[nm]) + "]" for nm in SOL) + "]\n")
    w("/-- The classes (mirror images together) met by each solid. -/")
    w("def memT : Fin 5 → Fin 142 → Bool :=\n  ![" + ",\n    ".join("![" + ", ".join(bl(b) for b in memT[nm]) + "]" for nm in SOL) + "]\n")
    w(f"theorem memA_shared : ∀ j : Fin 223, ∀ X Y : Fin 5, X ≠ Y → memA X j = true → memA Y j = true → j = {jregA} := by decide\n")
    w(f"theorem memT_shared : ∀ j : Fin 142, ∀ X Y : Fin 5, X ≠ Y → memT X j = true → memT Y j = true → j = {jregT} := by decide\n")
    for i, nm in enumerate(SOL):
        w(f"theorem memA{nm} : ∀ l, memA {i} (locA{nm} l) = true := by decide\n")
        w(f"theorem memT{nm} : ∀ l, memT {i} (locT{nm} (Solid{nm}.tof l)) = true := by decide\n")
    # global cover with membership
    w("theorem coverA (x : GIdx) : ∃ j, memA (sol x) j = true ∧ PSim (gcone x) (gcone (rA j)) := by")
    w("  rcases x with x | x | x | x | x")
    for i, nm in enumerate(SOL):
        w(f"  · obtain ⟨l, hl⟩ := Solid{nm}.cover x; exact ⟨locA{nm} l, memA{nm} l, hl.trans (loc{nm} l)⟩")
    w("")
    for nm in SOL:
        lrT = loc[nm][1]
        w(f"set_option maxRecDepth 100000 in")
        w(f"theorem locT{nm}_eq (l : Fin {len(lrT)}) : SSim (Solid{nm}.scone (Solid{nm}.lrT l)) (gcone (rT (locT{nm} l))) := by")
        w(f"  fin_cases l")
        ex = []
        for t in lrT:
            if nm == "O" and t["tkey"] == regA[0]: ex.append("reg_OT.ssim")
            else: ex.append("SSim.refl _")
        w("  exacts [" + ", ".join(ex) + "]\n")
    w("theorem coverT (x : GIdx) : ∃ j, memT (sol x) j = true ∧ SSim (gcone x) (gcone (rT j)) := by")
    w("  rcases x with x | x | x | x | x")
    for i, nm in enumerate(SOL):
        w(f"  · obtain ⟨l, hl⟩ := Solid{nm}.cover x")
        w(f"    exact ⟨locT{nm} (Solid{nm}.tof l), memT{nm} l, (hl.ssim.trans (Solid{nm}.toT l)).trans (locT{nm}_eq _)⟩")
    w("")
    w(f"""theorem kinj {{j j' : Fin 223}} (h : {KS} (gcone (rA j)) = {KS} (gcone (rA j'))) : j = j' := by
  rw [hvK, hvK] at h; exact vK_mono.injective h

theorem jinj {{j j' : Fin 142}} (h : {JS} (gcone (rT j)) = {JS} (gcone (rT j'))) : j = j' := by
  rw [hvJ, hvJ] at h; exact vJ_mono.injective h

/-- **The count of Section 5**: the cones fall into exactly 223 classes up to similarity with the apex kept apart and mirror
images apart, and 142 with mirror images together. -/
theorem screen_count : SClasses gcone PSim 223 ∧ SClasses gcone SSim 142 :=
  ⟨⟨rA, fun x => (coverA x).imp fun _ h => h.2, fun j j' h => kinj (kinv_eq h _ _ _ _ _)⟩,
   ⟨rT, fun x => (coverT x).imp fun _ h => h.2, fun j j' h => jinj (jinv_eq h _ _ _ _)⟩⟩

/-- The counts are determined (any other count of the same classes is the same number). -/
theorem screen_count_unique : (∀ k, SClasses gcone PSim k → k = 223) ∧ (∀ k, SClasses gcone SSim k → k = 142) :=
  ⟨fun k h => sclasses_unique (C := gcone) (R := PSim) PSim.trans h screen_count.1,
   fun k h => sclasses_unique (C := gcone) (R := SSim) SSim.trans h screen_count.2⟩

/-- The regular tetrahedron with apex at a corner: the tetrahedron's corner cone (all six squared edges 8). -/
noncomputable def regCone : Cn := SolidT.scone (SolidT.lrA {ti})

theorem rA_reg : gcone (rA {jregA}) = regCone := rfl

theorem regCone_regular : ∀ i, av regCone.1 regCone.2 i = 8 ∧ bv regCone.2 i = 8 := by
  intro i; fin_cases i <;> simp [regCone, SolidT.scone, tcone, apx, SolidT.fv, SolidT.ia, av, bv, SolidT.lrA,
    scr_simp] <;> norm_num

theorem rT_reg : gcone (rT {jregT}) = regCone := rfl

/-- **Exactly one shared class, mirror images apart**: a class meets two solids exactly when it is the regular one. -/
theorem shared_apart (j : Fin 223) :
    (∃ x y : GIdx, sol x ≠ sol y ∧ PSim (gcone x) (gcone (rA j)) ∧ PSim (gcone y) (gcone (rA j))) ↔ j = {jregA} := by
  constructor
  · rintro ⟨x, y, hxy, hx, hy⟩
    obtain ⟨jx, mx, hx'⟩ := coverA x
    obtain ⟨jy, my, hy'⟩ := coverA y
    have ex : jx = j := kinj ((kinv_eq hx' _ _ _ _ _).symm.trans (kinv_eq hx _ _ _ _ _))
    have ey : jy = j := kinj ((kinv_eq hy' _ _ _ _ _).symm.trans (kinv_eq hy _ _ _ _ _))
    subst ex ey
    exact memA_shared _ _ _ hxy mx my
  · rintro rfl
    exact ⟨rA {jregA}, Sum.inr (Sum.inr (Sum.inl (SolidO.lrA {oi}))), by decide, PSim.refl _, reg_OT⟩

/-- **Exactly one shared class, mirror images together.** -/
theorem shared_together (j : Fin 142) :
    (∃ x y : GIdx, sol x ≠ sol y ∧ SSim (gcone x) (gcone (rT j)) ∧ SSim (gcone y) (gcone (rT j))) ↔ j = {jregT} := by
  constructor
  · rintro ⟨x, y, hxy, hx, hy⟩
    obtain ⟨jx, mx, hx'⟩ := coverT x
    obtain ⟨jy, my, hy'⟩ := coverT y
    have ex : jx = j := jinj ((jinv_eq hx' _ _ _ _).symm.trans (jinv_eq hx _ _ _ _))
    have ey : jy = j := jinj ((jinv_eq hy' _ _ _ _).symm.trans (jinv_eq hy _ _ _ _))
    subst ex ey
    exact memT_shared _ _ _ hxy mx my
  · rintro rfl
    exact ⟨rT {jregT}, Sum.inr (Sum.inr (Sum.inl (SolidO.lrA {oi}))), by decide, SSim.refl _, reg_OT.ssim⟩

/-- **The decisive claim**: two similar cones (apex to apex, mirror images together) from different solids are both
similar to the regular tetrahedron with apex at a corner. -/
theorem no_other_shared (x y : GIdx) (hxy : sol x ≠ sol y) (h : SSim (gcone x) (gcone y)) :
    SSim (gcone x) regCone ∧ SSim (gcone y) regCone := by
  obtain ⟨jx, mx, hx⟩ := coverT x
  obtain ⟨jy, my, hy⟩ := coverT y
  have e : jx = jy := jinj ((jinv_eq hx _ _ _ _).symm.trans ((jinv_eq h _ _ _ _).trans (jinv_eq hy _ _ _ _)))
  subst e
  have := memT_shared jx (sol x) (sol y) hxy mx my
  subst this
  exact ⟨hx, hy⟩

end CornerVariants""")
    write("ScreenCount", "\n".join(o))
    sys.stderr.write("files: " + " ".join(files) + "\n")
    sys.stderr.write(f"jregA={jregA} jregT={jregT}\n")


if __name__ == "__main__":
    main()
