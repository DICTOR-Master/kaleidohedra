# Certificates for the boundedness of J13 (1 Jan 2027): for each direction d = ±e_r, three faces at a corner
# whose outward normals have d as a nonnegative combination, d = sum lam_m n_m; then <d, x> <= sum lam_m b_m <= 8.
import sys, itertools
sys.argv = ['x', 'j13']
src = open('gen_j13_edges.py').read().split('o = []')[0]
exec(src)
out = []
for r in range(3):
    for sg in (1, -1):
        d = [Q(sg if t == r else 0) for t in range(3)]
        found = None
        for k in range(K):
            for tri in itertools.combinations(faces_at[k], 3):
                rows = [[N[m][t] for m in tri] for t in range(3)]
                lam = solve3(rows, d)
                if lam is None or not all(l == Q(0) or pos(l) for l in lam): continue
                val = sum((lam[t] * B[tri[t]] for t in range(3)), Q(0))
                if pos(Q(8) - val): found = (tri, lam, val); break
            if found: break
        assert found, (r, sg)
        tri, lam, val = found
        goal = f"x {r} ≤ 8" if sg == 1 else f"-8 ≤ x {r}"
        name = f"b{r}{'u' if sg == 1 else 'l'}"
        out.append(f"  have {name} : {goal} := by")
        for t in range(3):
            out.append(f"    have k{t} := mul_le_mul_of_nonneg_left e{tri[t]} (show (0 : ℝ) ≤ {lam[t].lean()} by s5nn)")
        out.append("    linarith")
print("\n".join(out))
