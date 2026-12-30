"""Generate the kind-count certificates of one set (solid, apex) for CornerVariants/Kinds.lean, exact in Q(sqrt5).

Usage: python3 gen_kinds.py <T|C|O|D|I> <corner|edge|face> <a|b> > CornerVariants/K<X><set><a|b>.lean
Part a: for every cone a rotation Q (det 1) and an order of the base taking it onto its class representative (mirror
images apart), and for every representative an orthogonal Q onto its representative with mirror images together.
Part b: invariants of the representatives and the theorem `<set>_kinds` (exactly k classes, apart and together).
Classes are found here from the six squared edge lengths (apex kept apart) and the determinant sign, as in
kinds_exact.py; Lean checks every certificate. With Claude (Anthropic).
"""
import sys
from fractions import Fraction as Fr
from gen_sets import Q5, q, lean, vlean, dot, sub, det, build, NAMES

PERM = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
PSIGN = [1, -1, -1, 1, 1, -1]


def sqn(u): return dot(u, u)


def key(x): return (x.a, x.b)


def matcols(cols):  # matrix with the given columns, as rows
    return [[cols[j][i] for j in range(3)] for i in range(3)]


def matmul(A, B): return [[sum((A[i][k] * B[k][j] for k in range(3)), Q5(0)) for j in range(3)] for i in range(3)]


def transpose(A): return [[A[j][i] for j in range(3)] for i in range(3)]


def inv3(M):
    D = det(M[0], M[1], M[2])
    assert not D.iszero()
    C = [[None] * 3 for _ in range(3)]
    for i in range(3):
        for j in range(3):
            m = [[M[r][c] for c in range(3) if c != j] for r in range(3) if r != i]
            C[i][j] = (m[0][0] * m[1][1] - m[0][1] * m[1][0]) * (1 if (i + j) % 2 == 0 else -1)
    return [[C[j][i] / D for j in range(3)] for i in range(3)]


def mlean(Q): return "!![" + "; ".join(", ".join(lean(x) for x in row) for row in Q) + "]"


def main():
    name, setname, part = sys.argv[1], sys.argv[2], sys.argv[3]
    S = build(name)
    F, K, nV, nP = S["F"], S["K"], S["nV"], S["nP"]
    Pt, fv, Z = S["Pt"], S["fv"], S["Z"]
    a = {"corner": 0, "edge": nP - 1, "face": nV}[setname]
    A = Pt[a]
    fan = K > 3
    cones = []  # (label, element lean, X points)
    for f in range(F):
        if Z[f][a]: continue
        if fan:
            for j in range(K):
                X = [Pt[nV + f], Pt[fv[f][j]], Pt[fv[f][(j + 1) % K]]]
                cones.append(((f, j), X))
        else:
            cones.append(((f,), [Pt[fv[f][i]] for i in range(3)]))
    n = len(cones)

    def pairs(X):
        av = [sqn(sub(X[i], A)) for i in range(3)]
        bv = [sqn(sub(X[(i + 1) % 3], X[(i + 2) % 3])) for i in range(3)]
        return av, bv

    data = []
    for lab, X in cones:
        av, bv = pairs(X)
        d = det(sub(X[0], A), sub(X[1], A), sub(X[2], A))
        assert not d.iszero()
        seqs = []
        for s in range(6):
            p = PERM[s]
            seqs.append((tuple(key(av[p[i]]) for i in range(3)) + tuple(key(bv[p[i]]) for i in range(3)),
                         PSIGN[s] * d.sign()))
        k0 = min(t for t, _ in seqs)
        signs = {sg for t, sg in seqs if t == k0}
        orient = 0 if len(signs) == 2 else signs.pop()
        data.append(dict(lab=lab, X=X, av=av, bv=bv, det=d, tkey=k0, akey=(k0, orient)))
    # representatives
    areps, treps = [], []
    for c in range(n):
        if all(data[r]["akey"] != data[c]["akey"] for r in areps): areps.append(c)
    for r in areps:
        if all(data[t]["tkey"] != data[r]["tkey"] for t in treps): treps.append(r)
    arep_of = {c: [r for r in areps if data[r]["akey"] == data[c]["akey"]][0] for c in range(n)}
    trep_of = {r: [t for t in treps if data[t]["tkey"] == data[r]["tkey"]][0] for r in areps}
    sys.stderr.write(f"{name} {setname}: {n} cones, {len(treps)} kinds together, {len(areps)} apart\n")

    def find_Q(c, r, proper):
        Xc, Xr = data[c]["X"], data[r]["X"]
        Mc = matcols([sub(Xc[i], A) for i in range(3)])
        for s in range(6):
            p = PERM[s]
            if any(data[r]["av"][p[i]] != data[c]["av"][i] or data[r]["bv"][p[i]] != data[c]["bv"][i] for i in range(3)):
                continue
            Mr = matcols([sub(Xr[p[i]], A) for i in range(3)])
            Q = matmul(Mr, inv3(Mc))
            QtQ = matmul(transpose(Q), Q)
            assert all(QtQ[i][j] == (1 if i == j else 0) for i in range(3) for j in range(3))
            dQ = det(Q[0], Q[1], Q[2])
            if proper and dQ != 1: continue
            return Q, s, dQ
        raise SystemExit(f"no Q for {c} -> {r}")

    P = setname
    out = []
    w = out.append
    xs = f"fanX Z Pt fv cf {a}" if fan else f"triX Z Pt fv {a}"
    ctype = f"FanCone {K} Z {a}" if fan else f"TriCone Z {a}"

    def elem(lab):
        return f"⟨({lab[0]}, {lab[1]}), by decide⟩" if fan else f"⟨{lab[0]}, by decide⟩"

    simpX = "fanX, Pt, fv, cf" if fan else "triX, Pt, fv"
    if part == "a":
        w(f"import CornerVariants.Kinds\nimport CornerVariants.Solid{name}\n")
        w(f"/-!\n# Kinds of the {P} set of the {NAMES[name]}, part a: the congruences (generated by "
          f"`gen/gen_kinds.py {name} {P} a`)\n\n{n} cones; {len(areps)} classes with mirror images apart, {len(treps)} "
          f"together. For every cone a rotation onto its representative, and for every representative an orthogonal map "
          f"onto its representative with mirror images together; exact in ℚ(√5).\n\nWith Claude (Anthropic).\n-/\n")
        w(f"namespace CornerVariants.Solid{name}\n\nopen CornerVariants Matrix\n")
        w(f"/-- Representatives, mirror images apart. -/")
        w(f"def {P}_rap : Fin {len(areps)} → {ctype} :=\n  ![" + ", ".join(elem(data[r]["lab"]) for r in areps) + "]\n")
        w(f"/-- Representatives, mirror images together. -/")
        w(f"def {P}_rto : Fin {len(treps)} → {ctype} :=\n  ![" + ", ".join(f"{P}_rap {areps.index(t)}" for t in treps)
          + "]\n")
        Qs = []

        def qname(Q, dQ):
            for m, (Q2, d2) in enumerate(Qs):
                if Q2 == Q: return m
            Qs.append((Q, dQ)); return len(Qs) - 1

        certs = []
        for c in range(n):
            r = arep_of[c]
            if r == c: continue
            Q, s, dQ = find_Q(c, r, True)
            certs.append(("p", c, r, qname(Q, dQ), s))
        for r in areps:
            t = trep_of[r]
            if t == r: continue
            Q, s, dQ = find_Q(r, t, False)
            certs.append(("a", r, t, qname(Q, dQ), s))
        for m, (Q, dQ) in enumerate(Qs):
            w(f"noncomputable def {P}_Q{m} : Matrix (Fin 3) (Fin 3) ℝ := {mlean(Q)}\n")
            w(f"lemma {P}_Q{m}_orth : {P}_Q{m}ᵀ * {P}_Q{m} = 1 := by")
            w(f"  ext i j; fin_cases i <;> fin_cases j <;> simp [{P}_Q{m}, mul_apply, Fin.sum_univ_three] <;> s5sign\n")
            if dQ == 1:
                w(f"lemma {P}_Q{m}_det : {P}_Q{m}.det = 1 := by")
                w(f"  simp [{P}_Q{m}, det_fin_three] <;> s5sign\n")
        for kind, c, r, m, s in certs:
            lab = data[c]["lab"]
            tag = "_".join(str(x) for x in lab)
            if kind == "p":
                hyp = f"(h : Z {lab[0]} {a} = false)"
                el = f"⟨({lab[0]}, {lab[1]}), h⟩" if fan else f"⟨{lab[0]}, h⟩"
                w(f"lemma {P}_pc_{tag} {hyp} : PCong (Pt {a}) ({xs} {el}) (Pt {a}) ({xs} ({P}_rap {areps.index(r)})) :=")
                w(f"  ⟨{P}_Q{m}, {P}_Q{m}_orth, {P}_Q{m}_det, {s}, fun i => by")
                w(f"    fin_cases i <;> funext t <;> fin_cases t <;>")
                w(f"      simp [{simpX}, {P}_rap, {P}_Q{m}, perm3, mulVec, dotProduct, Fin.sum_univ_three] <;> s5sign⟩\n")
            else:
                w(f"lemma {P}_ac_{areps.index(c)} : ACong (Pt {a}) ({xs} ({P}_rap {areps.index(c)})) (Pt {a}) "
                  f"({xs} ({P}_rap {areps.index(r)})) :=")
                w(f"  ⟨{P}_Q{m}, {P}_Q{m}_orth, {s}, fun i => by")
                w(f"    fin_cases i <;> funext t <;> fin_cases t <;>")
                w(f"      simp [{simpX}, {P}_rap, {P}_Q{m}, perm3, mulVec, dotProduct, Fin.sum_univ_three] <;> s5sign⟩\n")
        w(f"end CornerVariants.Solid{name}")
        print("\n".join(out))
        return
    # ---- part b ----
    w(f"import CornerVariants.K{name}{P}a\n")
    w(f"/-!\n# Kinds of the {P} set of the {NAMES[name]}, part b: invariants and the count (generated by "
      f"`gen/gen_kinds.py {name} {P} b`)\n\nThe {n} cones fall into exactly {len(areps)} classes with mirror images apart "
      f"and {len(treps)} with mirror images together (`{P}_kinds`). Representatives are separated by `sinv` (kept by "
      f"every congruence) or, for mirror images, by `chi` (kept by rotations).\n\nWith Claude (Anthropic).\n-/\n")
    w(f"namespace CornerVariants.Solid{name}\n\nopen CornerVariants Matrix\n")
    na = len(areps)
    for ri, r in enumerate(areps):
        D = data[r]
        X = f"({xs} ({P}_rap {ri}))"
        for i in range(3):
            w(f"lemma {P}_av_{ri}_{i} : av (Pt {a}) {X} {i} = {lean(D['av'][i])} := by")
            w(f"  simp [av, sqn, {simpX}, {P}_rap] <;> s5sign\n")
            w(f"lemma {P}_bv_{ri}_{i} : bv {X} {i} = {lean(D['bv'][i])} := by")
            w(f"  simp [bv, sqn, {simpX}, {P}_rap] <;> s5sign\n")
    cands = [(t, k) for k in (1, 2, 3) for t in (0, 1, 2, 3, -1, 5)]

    def sinv(D, t, k):
        return sum([pw(D["av"][i] + Q5(t) * D["bv"][i], k) for i in range(3)], Q5(0))

    def pw(x, k):
        r = Q5(1)
        for _ in range(k): r = r * x
        return r

    def chi(D, t):
        g = [D["av"][i] + Q5(t) * D["bv"][i] for i in range(3)]
        return D["det"] * ((g[0] - g[1]) * (g[1] - g[2]) * (g[2] - g[0]))

    used_s, used_c = set(), set()
    seps = {}
    for x in range(na):
        for y in range(x + 1, na):
            Dx, Dy = data[areps[x]], data[areps[y]]
            if Dx["tkey"] != Dy["tkey"]:
                tk = next(c for c in cands if sinv(Dx, *c) != sinv(Dy, *c))
                seps[(x, y)] = ("s", tk); used_s.add((x, tk)); used_s.add((y, tk))
            else:
                t = next(t for t in (0, 1, 2, 3, -1, 5, 7, 11) if not chi(Dx, t).iszero())
                assert chi(Dy, t) == -chi(Dx, t)
                seps[(x, y)] = ("c", t); used_c.add((x, t)); used_c.add((y, t))
    for ri in range(na):
        D = data[areps[ri]]
        X = f"({xs} ({P}_rap {ri}))"
        if any(u[0] == ri for u in used_c):
            w(f"lemma {P}_det_{ri} : det3 ({X} 0 - Pt {a}) ({X} 1 - Pt {a}) ({X} 2 - Pt {a}) = {lean(D['det'])} := by")
            w(f"  simp [det3, {simpX}, {P}_rap] <;> s5sign\n")
    avb = lambda ri: ", ".join([f"{P}_av_{ri}_{i}" for i in range(3)] + [f"{P}_bv_{ri}_{i}" for i in range(3)])
    tl = lambda t: f"({t})" if t < 0 else f"{t}"
    for (ri, (t, k)) in sorted(used_s):
        D = data[areps[ri]]
        w(f"lemma {P}_sinv_{ri}_{t % 97}_{k} : sinv (Pt {a}) ({xs} ({P}_rap {ri})) {tl(t)} {k} = {lean(sinv(D, t, k))} := by")
        w(f"  simp only [sinv, Fin.sum_univ_three, {avb(ri)}]; s5sign\n")
    for (ri, t) in sorted(used_c):
        D = data[areps[ri]]
        w(f"lemma {P}_chi_{ri}_{t % 97} : chi (Pt {a}) ({xs} ({P}_rap {ri})) {tl(t)} = {lean(chi(D, t))} := by")
        w(f"  simp only [chi, {P}_det_{ri}, {avb(ri)}]; s5sign\n")
    for (x, y), (kind, prm) in sorted(seps.items()):
        X1, X2 = f"({xs} ({P}_rap {x}))", f"({xs} ({P}_rap {y}))"
        if kind == "s":
            t, k = prm
            w(f"lemma {P}_sep_{x}_{y} : ¬ ACong (Pt {a}) {X1} (Pt {a}) {X2} := fun h => by")
            w(f"  have e := sinv_eq h {tl(t)} {k}; rw [{P}_sinv_{x}_{t % 97}_{k}, {P}_sinv_{y}_{t % 97}_{k}] at e; s5sign\n")
            w(f"lemma {P}_psep_{x}_{y} : ¬ PCong (Pt {a}) {X1} (Pt {a}) {X2} := fun h => {P}_sep_{x}_{y} h.acong\n")
        else:
            t = prm
            w(f"lemma {P}_psep_{x}_{y} : ¬ PCong (Pt {a}) {X1} (Pt {a}) {X2} := fun h => by")
            w(f"  have e := chi_eq h {tl(t)}; rw [{P}_chi_{x}_{t % 97}, {P}_chi_{y}_{t % 97}] at e; s5sign\n")
    # rows of the apart separation, for many classes
    rows = na >= 20
    if rows:
        for x in range(na):
            ex = []
            for y in range(na):
                if x == y: ex.append("rfl")
                elif x < y: ex.append(f"absurd h {P}_psep_{x}_{y}")
                else: ex.append(f"absurd h.symm {P}_psep_{y}_{x}")
            w(f"lemma {P}_prow_{x} (j' : Fin {na}) (h : PCong (Pt {a}) ({xs} ({P}_rap {x})) (Pt {a}) ({xs} ({P}_rap j'))) :")
            w(f"    ({x} : Fin {na}) = j' := by")
            w(f"  fin_cases j'")
            w("  exacts [" + ", ".join(ex) + "]\n")
    if rows:
        nt0 = len(treps)
        for x in range(nt0):
            ex = []
            for y in range(nt0):
                ix, iy = areps.index(treps[x]), areps.index(treps[y])
                if x == y: ex.append("rfl")
                elif ix < iy: ex.append(f"absurd h {P}_sep_{ix}_{iy}")
                else: ex.append(f"absurd h.symm {P}_sep_{iy}_{ix}")
            w(f"lemma {P}_trow_{x} (j' : Fin {nt0}) (h : ACong (Pt {a}) ({xs} ({P}_rto {x})) (Pt {a}) ({xs} ({P}_rto j'))) :")
            w(f"    ({x} : Fin {nt0}) = j' := by")
            w(f"  fin_cases j'")
            w("  exacts [" + ", ".join(ex) + "]\n")
    # the theorem
    w(f"/-- **The kinds of the {P} set of the {NAMES[name]}**: its {n} cones fall into exactly {na} classes with mirror "
      f"images apart and {len(treps)} with mirror images together. -/")
    w(f"theorem {P}_kinds : Classes ({xs}) (PC (Pt {a})) {na} ∧ Classes ({xs}) (AC (Pt {a})) {len(treps)} := by")
    w(f"  refine ⟨⟨{P}_rap, ?_, ?_⟩, ⟨{P}_rto, ?_, ?_⟩⟩")
    # cover apart
    lines_p, lines_a = [], []
    for f in range(F):
        for j in (range(K) if fan else [None]):
            if Z[f][a]:
                lines_p.append("absurd h (by decide)"); lines_a.append("absurd h (by decide)"); continue
            lab = (f, j) if fan else (f,)
            c = [i for i in range(n) if data[i]["lab"] == lab][0]
            r = arep_of[c]; ri = areps.index(r)
            tag = "_".join(str(x) for x in lab)
            pc = f"PCong.refl _ _" if r == c else f"{P}_pc_{tag} h"
            lines_p.append(f"⟨{ri}, {pc}⟩")
            t = trep_of[r]; ti = treps.index(t)
            ac = f"({pc}).acong" if t == r else f"({pc}).acong.trans {P}_ac_{ri}"
            lines_a.append(f"⟨{ti}, {ac}⟩")
    intro = "rintro ⟨⟨f, j⟩, h⟩; fin_cases f <;> fin_cases j" if fan else "rintro ⟨f, h⟩; fin_cases f"
    w(f"  · {intro}")
    w("    exacts [" + ", ".join(lines_p) + "]")
    if rows:
        w(f"  · intro j j' h; fin_cases j")
        w("    exacts [" + ", ".join(f"{P}_prow_{x} j' h" for x in range(na)) + "]")
    ex = []
    for x in (range(0) if rows else range(na)):
        for y in range(na):
            if x == y: ex.append("rfl")
            elif x < y: ex.append(f"absurd h {P}_psep_{x}_{y}")
            else: ex.append(f"absurd h.symm {P}_psep_{y}_{x}")
    if not rows:
        w(f"  · intro j j' h; fin_cases j <;> fin_cases j'")
        w("    exacts [" + ", ".join(ex) + "]")
    w(f"  · {intro}")
    w("    exacts [" + ", ".join(lines_a) + "]")
    nt = len(treps)
    if rows:
        w(f"  · intro j j' h; fin_cases j")
        w("    exacts [" + ", ".join(f"{P}_trow_{x} j' h" for x in range(nt)) + "]\n")
        w(f"end CornerVariants.Solid{name}")
        print("\n".join(out))
        return
    w(f"  · intro j j' h; fin_cases j <;> fin_cases j'")
    ex = []
    for x in range(nt):
        for y in range(nt):
            ix, iy = areps.index(treps[x]), areps.index(treps[y])
            if x == y: ex.append("rfl")
            elif ix < iy: ex.append(f"absurd h {P}_sep_{ix}_{iy}")
            else: ex.append(f"absurd h.symm {P}_sep_{iy}_{ix}")
    w("    exacts [" + ", ".join(ex) + "]\n")
    w(f"end CornerVariants.Solid{name}")
    print("\n".join(out))


if __name__ == "__main__":
    main()
