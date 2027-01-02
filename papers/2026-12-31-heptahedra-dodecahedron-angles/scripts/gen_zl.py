# Generates CuspEnt{1..8}.lean (per-entry Hermitian identities) and CuspZL{1..4}.lean (zero lines of G, per pair).
# Input: zl_data.json (zl_data.py) and the herm literals of CuspPairs. Usage: gen_zl.py DIR [pairs-limit] [pair-list]
import json, math, sys, re, glob
from fractions import Fraction as F
out_dir = sys.argv[1]; lim = int(sys.argv[2]) if len(sys.argv) > 2 else 10**9
only = [tuple(map(int, p.split("_"))) for p in sys.argv[3].split(",")] if len(sys.argv) > 3 else None
data = json.load(open("zl_data.json"))
txt = "".join(open(f).read() for f in sorted(glob.glob("CuspPairs[1-4].lean")))
HP = {}
for j, i, s, D, e, m0, m1 in re.findall(r"theorem herm_(\d+)_(\d+)([ab]) \(x y : ZPhi\) :\s*\n\s*(-?\d+) \* HC W\d+ \(planeV x y\) = (-?\d+) \* QuadraticAlgebra\.norm .*?\n\s*trace \(⟨(-?\d+), (-?\d+)⟩", txt):
    HP.setdefault((int(j), int(i)), {})[s] = (int(e), int(m0), int(m1))
def km(x, y): return (x[0]*y[0]+x[1]*y[1], x[0]*y[1]+x[1]*y[0]+x[1]*y[1])
def kc(x): return (x[0]+x[1], -x[1])
def kn(x): return x[0]*x[0]+x[0]*x[1]-x[1]*x[1]
def ktr(x): return 2*x[0]+x[1]
def scale(fs):
    fs = [[F(x) for x in f] for f in fs]; D = math.lcm(*[x.denominator for f in fs for x in f])
    return D, [[int(x*D) for x in f] for f in fs]
def lit(c): return f"⟨{c[0]}, {c[1]}⟩"
def issq(n): return n >= 0 and math.isqrt(n)**2 == n
def infeasible(X, Z):
    forms = X + Z; zd = set()
    for cu, cw in forms:
        if (cu, cw) != (0, 0): zd.add((-cw, cu)); zd.add((cw, -cu))
    zd = sorted(zd, key=lambda p: math.atan2(p[1], p[0]))
    cands = [(F(p[0], abs(p[0])+abs(p[1])) + F(q[0], abs(q[0])+abs(q[1])), F(p[1], abs(p[0])+abs(p[1])) + F(q[1], abs(q[0])+abs(q[1]))) for p, q in zip(zd, zd[1:]+zd[:1])]
    assert all(c != (0, 0) for c in cands)
    for u, w in cands:
        v = [a*u + b*w for a, b in forms]
        if (all(x > 0 for x in v[:3]) or all(x < 0 for x in v[:3])) and (all(x > 0 for x in v[3:]) or all(x < 0 for x in v[3:])): return False
    return True
pairs = [d for d in data if only is None or (d["j"], d["i"]) in only][:lim]
ENT = []; ZL = []
SIMP = "simp only [norm_def, trace_def, re_mul, im_mul, re_add, im_add, re_star, im_star]"
for d in pairs:
    j, i = d["j"], d["i"]; v = "(planeV x y)"
    Dj, fj = scale(d["fj"]); Di, fi = scale(d["fi"])
    assert Dj > 0 and Di > 0 and all(f[1] == 0 for f in fj + fi)
    names = []
    for side, (D, fs, own, oth, c) in enumerate([(Dj, fj, j, i, "j"), (Di, fi, i, j, "i")]):
        for k, proj in enumerate([".1", ".2.1", ".2.2"]):
            f = fs[k]; nm = f"ent_{j}_{i}_{c}{k+1}"; names.append(nm)
            ENT.append(f"""set_option maxHeartbeats 4000000 in
theorem {nm} (x y : ZPhi) :
    {D} * (TC W{own} {v}){proj} = {f[0]} * QuadraticAlgebra.norm (thC W{own} {v}) +
      trace ({lit((f[2], f[3]))} * star (thC W{own} {v}) * thC W{oth} {v}) := by
  rw [th{own}, th{oth}]; obtain ⟨a, b⟩ := x; obtain ⟨c, d⟩ := y; rw [T{own}]
  {SIMP}
  ring
""")
    e1, m0, m1 = HP[(j, i)]["a"]; e2, n0, n1 = HP[(j, i)]["b"]
    g0, g1, g2 = [int(F(x)) for x in d["G"]]
    # check G against the Lean definition: Gz e1 e2 mu mu' P
    def Gv(p): mus = kc((n0, n1)); return e1*e2*kn(p) - ktr(km((m0, m1), p))*ktr(km(mus, p))
    for p in [(1, 0), (0, 1), (1, 1), (2, -3)]: assert Gv(p) == g0*p[0]**2 + g1*p[0]*p[1] + g2*p[1]**2
    A = f"thC W{j} {v}"; Ap = f"thC W{i} {v}"
    Tj = [f"(TC W{j} {v}){p}" for p in (".1", ".2.1", ".2.2")]; Ti = [f"(TC W{i} {v}){p}" for p in (".1", ".2.1", ".2.2")]
    head = f"""set_option maxHeartbeats 4000000 in
theorem zl_{j}_{i} (x y : ZPhi) (hG : Gz ({e1}) ({e2}) {lit((m0, m1))} {lit((n0, n1))} (star ({A}) * {Ap}) = 0) :
    ¬ (Open3 {Tj[0]} {Tj[1]} {Tj[2]} ∧ Open3 {Ti[0]} {Ti[1]} {Ti[2]}) := by
  generalize hP : star ({A}) * {Ap} = P at hG
  obtain ⟨p0, p1⟩ := P
  simp only [Gz, norm_def, trace_def, re_mul, im_mul, re_star, im_star] at hG
  have hG2 : {g0} * p0 ^ 2 + {g1} * p0 * p1 + {g2} * p1 ^ 2 = 0 := by linear_combination hG
"""
    ents = " ".join(f"({n} x y)" for n in names[:3]) + " " + " ".join(f"({n} x y)" for n in names[3:])
    disc = g1*g1 - 4*g0*g2
    if not issq(disc):
        assert g0 != 0
        m = next(p for p in range(2, 2000) if all((r*r - disc) % p != 0 for r in range(p)))
        body = f"""  obtain ⟨rfl, rfl⟩ := binform_zero (by norm_num) (not_isSquare_of_mod {m} (by norm_num) (by decide)) hG2
  exact excl_zero _ _ (by rw [hP]; rfl) {Dj} {Di} (by norm_num) (by norm_num) _ _ _ _ _ _ _ _ _ _ ({names[0]} x y) ({names[3]} x y)
"""
    else:
        s = math.isqrt(disc)
        if g0 != 0: L1 = (2*g0, g1 - s); L2 = (2*g0, g1 + s); k = 4*g0
        else: L1 = (0, 1); L2 = (g1, g2); k = 1
        g_1 = math.gcd(*L1); g_2 = math.gcd(*L2); L1 = (L1[0]//g_1, L1[1]//g_1); L2 = (L2[0]//g_2, L2[1]//g_2); gg = g_1*g_2
        for p in [(1, 0), (0, 1), (1, 1), (2, -3)]:
            assert k*(g0*p[0]**2 + g1*p[0]*p[1] + g2*p[1]**2) == gg*(L1[0]*p[0]+L1[1]*p[1])*(L2[0]*p[0]+L2[1]*p[1])
        body = f"""  have hF : {gg} * (({L1[0]} * p0 + {L1[1]} * p1) * ({L2[0]} * p0 + {L2[1]} * p1)) = 0 := by linear_combination {k} * hG2
  rcases mul_eq_zero.mp ((mul_eq_zero.mp hF).resolve_left (by norm_num)) with h | h
"""
        for L in (L1, L2):
            la, lb = L; P0 = (lb, -la); N0 = kn(P0); assert N0 != 0
            X = [(f[0], ktr(km((f[2], f[3]), P0))) for f in fj]; Z = [(ktr(km((f[2], f[3]), kc(P0))), f[0]*N0) for f in fi]
            assert infeasible(X, Z), (j, i, L)
            body += f"""  · obtain ⟨t, rfl, rfl⟩ := line_param (Int.isCoprime_iff_gcd_eq_one.mpr (by norm_num)) h
    refine excl_core _ _ {lit(P0)} t (by rw [hP]; ext <;> simp) (by norm_num [norm_def]) {Dj} {Di} (by norm_num) (by norm_num)
      _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ {ents} ?_
    intro u w h
    simp only [Open3, norm_def, trace_def, re_mul, im_mul, re_star, im_star] at h
    omega
"""
    ZL.append(head + body)
HDR = "namespace DodAngles.Cusp\n\nopen ZPhi QuadraticAlgebra\n\n"
ne = max(1, (len(ENT) + 7) // 8)
ent_files = []
for q in range(8):
    chunk = ENT[q*ne:(q+1)*ne]
    if not chunk: break
    nm = f"CuspEnt{q+1}"; ent_files.append(nm)
    open(f"{out_dir}/{nm}.lean", "w").write("import DodAngles.CuspContent1\nimport DodAngles.CuspContent2\nimport DodAngles.CuspContent3\nimport DodAngles.CuspContent4\n\n/-! Per-entry Hermitian identities of the carrying pairs (generated by scripts/gen_zl.py): for a pair `(j, i)`,\n`D·T_{j,k} = e N(θ_j) + Tr(μ θ̄_j θ_i)`, no `N(θ_i)` term. -/\n\n" + HDR + "\n".join(chunk) + "\nend DodAngles.Cusp\n")
nz = max(1, (len(ZL) + 3) // 4)
for q in range(4):
    chunk = ZL[q*nz:(q+1)*nz]
    if not chunk: break
    imps = "".join(f"import DodAngles.{n}\n" for n in ent_files) + "import DodAngles.CuspZero\n"
    open(f"{out_dir}/CuspZL{q+1}.lean", "w").write(imps + "\n/-! Zero lines of `G` for the carrying pairs (generated by scripts/gen_zl.py): if `G(θ̄_j θ_i) = 0`, the partner\ntriples of the two cones are not both in open cones. -/\n\n" + HDR + "\n".join(chunk) + "\nend DodAngles.Cusp\n")
print("pairs", len(pairs), "entries", len(ENT), "ent files", len(ent_files))
