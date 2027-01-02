# Generates CuspPD{1..4}.lean: for each carrying pair (j, i) two PairData (side j first, side i first) with Cert proofs.
import json, math, sys
from fractions import Fraction as F
out_dir = sys.argv[1]; only = sys.argv[2].split(",") if len(sys.argv) > 2 else None
data = json.load(open("zl_data.json"))
def scale(fs):
    fs = [[F(x) for x in f] for f in fs]; D = math.lcm(*[x.denominator for f in fs for x in f])
    return [[int(x*D) for x in f] for f in fs]
def det3(M): return (M[0][0]*(M[1][1]*M[2][2]-M[1][2]*M[2][1]) - M[0][1]*(M[1][0]*M[2][2]-M[1][2]*M[2][0]) + M[0][2]*(M[1][0]*M[2][1]-M[1][1]*M[2][0]))
def adj3(M):
    C = [[0]*3 for _ in range(3)]
    for r in range(3):
        for c in range(3):
            m = [[M[i][j] for j in range(3) if j != c] for i in range(3) if i != r]
            C[r][c] = (-1)**(r+c) * (m[0][0]*m[1][1] - m[0][1]*m[1][0])
    return [[C[c][r] for c in range(3)] for r in range(3)]   # adjugate = transpose of cofactors
def kc(x): return (x[0]+x[1], -x[1])
def L(v): return "![" + ", ".join(f"({x})" for x in v) + "]"
def Lz(v): return "![" + ", ".join(f"(⟨{a}, {b}⟩ : ZPhi)" for a, b in v) + "]"
def side(f):
    e = [x[0] for x in f]; mu = [(x[2], x[3]) for x in f]
    Mat = [[e[k], mu[k][0], mu[k][1]] for k in range(3)]   # x = Mat (m, TrP, Tr(phi P))
    K0 = det3(Mat); A = adj3(Mat)
    for r in range(3):   # check adj * Mat = K0 I
        for c in range(3): assert sum(A[r][k]*Mat[k][c] for k in range(3)) == (K0 if r == c else 0)
    assert K0 != 0
    return e, mu, K0, A
BLK = []
SIMPX = "simp only [Side.x, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.cons_val_succ, trace_def, re_mul, im_mul, re_add, im_add, omega_mul_mk]"
for d in data:
    j, i = d["j"], d["i"]
    if only and f"{j}_{i}" not in only: continue
    fj = scale(d["fj"]); fi = scale(d["fi"])
    for tag, fX, fY in (("a", fj, fi), ("b", fi, fj)):
        eX, muX, K0X, AX = side(fX); eY, muY, K0Y, AY = side(fY)
        musX = (sum(m[0] for m in muX), sum(m[1] for m in muX)); musY = (sum(m[0] for m in muY), sum(m[1] for m in muY))
        sY = kc(musY)
        # (p1, p2) = N (q0, q1): Tr(w Q) = w0 (2q0 + q1) + w1 (q0 + 3q1)
        N = [[2*musX[0] + musX[1], musX[0] + 3*musX[1]], [2*sY[0] + sY[1], sY[0] + 3*sY[1]]]
        dl = N[0][0]*N[1][1] - N[0][1]*N[1][0]; assert dl != 0
        r = [[N[1][1], -N[0][1]], [-N[1][0], N[0][0]]]
        # delta^2 N(Q), Q = r p / delta: (r p)_0^2 + (r p)_0 (r p)_1 - (r p)_1^2
        a0, a1 = r[0]; b0, b1 = r[1]
        q11 = a0*a0 + a0*b0 - b0*b0; q12 = 2*a0*a1 + a0*b1 + a1*b0 - 2*b0*b1; q22 = a1*a1 + a1*b1 - b1*b1
        assert q22 != 0
        Sa = sum(abs(x) for x in AX[0]); Sbc = sum(abs(x) for x in AX[1]) + sum(abs(x) for x in AX[2])
        Cst = max(5*Sa, 5*(abs(musX[0]) + abs(musX[1]))*Sbc, 5*(abs(sY[0]) + abs(sY[1]))*Sbc)
        nm = f"pd_{j}_{i}{tag}"
        BLK.append(f"""/-- Pair `({j}, {i})`, side {"j" if tag == "a" else "i"} first. -/
def {nm} : PairData where
  X := ⟨{L(eX)}, {Lz(muX)}, {K0X}, {L(AX[0])}, {L(AX[1])}, {L(AX[2])}⟩
  Y := ⟨{L(eY)}, {Lz(muY)}, {K0Y}, {L(AY[0])}, {L(AY[1])}, {L(AY[2])}⟩
  δ := {dl}
  r := ![![{r[0][0]}, {r[0][1]}], ![{r[1][0]}, {r[1][1]}]]
  q11 := {q11}
  q12 := {q12}
  q22 := {q22}
  Cst := {Cst}

set_option maxHeartbeats 4000000 in
theorem {nm}_cert : {nm}.Cert := by
  refine ⟨⟨by norm_num [{nm}], fun m P => ?_⟩, ⟨by norm_num [{nm}], fun m P => ?_⟩, by norm_num [{nm}],
    by norm_num [{nm}], fun Q => ?_, fun Q => ?_, by norm_num [{nm}, Side.μsum], by norm_num [{nm}, Side.μsum],
    by norm_num [{nm}, Side.μsum]⟩
  · obtain ⟨p, q⟩ := P; simp only [{nm}, Side.x, Side.μsum, PairData.p1, PairData.p2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.cons_val_succ, Matrix.vecHead, Matrix.vecTail, Function.comp, trace_def, re_mul, im_mul, re_add, im_add, re_star, im_star, norm_def, omega_mul_mk]; refine ⟨by ring, by ring, by ring⟩
  · obtain ⟨p, q⟩ := P; simp only [{nm}, Side.x, Side.μsum, PairData.p1, PairData.p2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.cons_val_succ, Matrix.vecHead, Matrix.vecTail, Function.comp, trace_def, re_mul, im_mul, re_add, im_add, re_star, im_star, norm_def, omega_mul_mk]; refine ⟨by ring, by ring, by ring⟩
  · obtain ⟨p, q⟩ := Q; simp only [{nm}, Side.x, Side.μsum, PairData.p1, PairData.p2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.cons_val_succ, Matrix.vecHead, Matrix.vecTail, Function.comp, trace_def, re_mul, im_mul, re_add, im_add, re_star, im_star, norm_def, omega_mul_mk]; exact ⟨by ring, by ring⟩
  · obtain ⟨p, q⟩ := Q; simp only [{nm}, Side.x, Side.μsum, PairData.p1, PairData.p2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.cons_val_succ, Matrix.vecHead, Matrix.vecTail, Function.comp, trace_def, re_mul, im_mul, re_add, im_add, re_star, im_star, norm_def, omega_mul_mk]; ring
""")
n = max(1, (len(BLK) + 3) // 4)
for k in range(4):
    chunk = BLK[k*n:(k+1)*n]
    if not chunk: break
    open(f"{out_dir}/CuspPD{k+1}.lean", "w").write("import DodAngles.Thm141Link\n\n/-! Pair data and certificates for Theorem 14.1 (generated by scripts/gen_pd.py): for each carrying pair, the\nentries of both sides (from the per-entry identities `CuspEnt`), the inverses (L), the recovery of `Q` and the form `q`. -/\n\nnamespace DodAngles.Cusp\n\nopen ZPhi QuadraticAlgebra\n\n" + "\n".join(chunk) + "\nend DodAngles.Cusp\n")
print("blocks", len(BLK))
