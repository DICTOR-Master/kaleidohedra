# Thm 14.1 rework, fact (L): for each carrying pair and side, (m, P) -> X_k = e_k m + Tr(mu_k P) (side j), Y_k = f_k m' + Tr(nu_k conj P) (side i)
# is a Q-linear isomorphism Q x K -> Q^3. Exact. Also reports the determinant, used as the content constant K0.
import json
from fractions import Fraction as F
d = json.load(open("zl_data.json"))
def det3(M): return (M[0][0]*(M[1][1]*M[2][2]-M[1][2]*M[2][1]) - M[0][1]*(M[1][0]*M[2][2]-M[1][2]*M[2][0]) + M[0][2]*(M[1][0]*M[2][1]-M[1][1]*M[2][0]))
bad = []; dets = []
for x in d:
    fj = [[F(v) for v in f] for f in x["fj"]]; fi = [[F(v) for v in f] for f in x["fi"]]
    # Tr(c P) = (2c0 + c1) p0 + (c0 + 3c1) p1 ; Tr(c conj P), conj P = (p0 + p1, -p1): (2c0 + c1) p0 + ((2c0 + c1) - (c0 + 3c1)) p1
    Mj = [[f[0], 2*f[2]+f[3], f[2]+3*f[3]] for f in fj]
    Mi = [[f[0], 2*f[2]+f[3], (2*f[2]+f[3]) - (f[2]+3*f[3])] for f in fi]
    a, b = det3(Mj), det3(Mi); dets += [a, b]
    if a == 0 or b == 0: bad.append((x["j"], x["i"], a, b))
print("pairs:", len(d), "; singular sides:", bad)
print("nonzero dets, distinct |values| (first 8):", sorted(set(abs(v) for v in dets))[:8])
