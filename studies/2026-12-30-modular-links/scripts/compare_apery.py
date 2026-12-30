"""Part 2(b): compare the closed-walk counts of the heptahedra networks with the
Apery-like sequences (exact integers). For each network sequence W_0..W_25 we test the
full sequence, its even part W_{2n} and its odd part W_{2n+1} against each reference
sequence a(n), and also against c * a(n) * r^n for small integers c, r (a rescaled
lattice Green function), on all available terms.
Usage: compare_apery.py results_dir OUT.json
"""
import json, sys, glob, os
from math import comb, factorial

N = 30
def S(f): return [f(n) for n in range(N)]
ref = {
 "A002895 Domb (diamond walks)": S(lambda n: sum(comb(n,k)**2*comb(2*k,k)*comb(2*n-2*k,n-k) for k in range(n+1))),
 "A002893 honeycomb walks": S(lambda n: sum(comb(n,k)**2*comb(2*k,k) for k in range(n+1))),
 "A002896 simple cubic walks": S(lambda n: comb(2*n,n)*sum(comb(n,k)**2*comb(2*k,k) for k in range(n+1))),
 "A002897 bcc walks": S(lambda n: comb(2*n,n)**3),
 "A002899 fcc closed walks (all lengths)": None,
 "A000172 Franel": S(lambda n: sum(comb(n,k)**3 for k in range(n+1))),
 "A005259 Apery zeta(3)": S(lambda n: sum(comb(n,k)**2*comb(n+k,k)**2 for k in range(n+1))),
 "A005258 Apery zeta(2)": S(lambda n: sum(comb(n,k)**2*comb(n+k,k) for k in range(n+1))),
 "level-8 sum C(n,k)C(2k,k)C(2n-2k,n-k), sign (-1)^k (A081085 up to sign)": S(lambda n: sum((-1)**k*comb(n,k)*comb(2*k,k)*comb(2*n-2*k,n-k) for k in range(n+1))),
 "level-8 sum C(n,k)C(2k,k)C(2n-2k,n-k), no sign": S(lambda n: sum(comb(n,k)*comb(2*k,k)*comb(2*n-2*k,n-k) for k in range(n+1))),
 "A093388 Zagier sporadic 6(A)": S(lambda n: sum((-8)**(n-k)*comb(n,k)*sum(comb(k,j)**3 for j in range(k+1)) for k in range(n+1))),
 "A291898 Zagier sporadic level 9": S(lambda n: sum((-3)**(n-3*k)*comb(n,3*k)*comb(2*k,k)*comb(3*k,k)*1 for k in range(n//3+1))),
 "A125143 Almkvist-Zudilin": S(lambda n: sum((-3)**(n-3*k)*comb(n,3*k)*comb(n+k,n)*factorial(3*k)//factorial(k)**3 for k in range(n//3+1))),
 "A290575": S(lambda n: sum(comb(n,k)**2*comb(2*k,n)**2 for k in range(n+1))),
 "A000984 central binomial (square walks/2D)": S(lambda n: comb(2*n,n)),
 "A002894 square lattice walks": S(lambda n: comb(2*n,n)**2),
}
# fcc closed walks: number of closed walks of length n on fcc (12 neighbours), by
# exact Fourier-free count: constant term of (sum over 12 vectors)^n via dynamic programming.
def fcc_walks(L):
    vecs = [(a,b,0) for a in (1,-1) for b in (1,-1)] + [(a,0,b) for a in (1,-1) for b in (1,-1)] + [(0,a,b) for a in (1,-1) for b in (1,-1)]
    x = {(0,0,0): 1}; out = [1]
    for n in range(1, L+1):
        y = {}
        for p, c in x.items():
            for v in vecs:
                q = (p[0]+v[0], p[1]+v[1], p[2]+v[2])
                if abs(q[0])+abs(q[1])+abs(q[2]) <= 2*(L-n):
                    y[q] = y.get(q, 0) + c
        x = y; out.append(x.get((0,0,0), 0))
    return out
ref["A002899 fcc closed walks (all lengths)"] = fcc_walks(14)

def parts(W):
    return {"all": W, "even": W[0::2], "odd": W[1::2]}

def match(seq, a):
    m = min(len(seq), len(a))
    if m < 6: return None
    for c in (1, 2, 3, 4, 6, 8, 12, 24, -1):
        for r in (1, -1, 2, -2, 3, 4, 6, 8, 9, 12, 16):
            if all(seq[n] == c * a[n] * r**n for n in range(m)):
                return {"c": c, "r": r, "terms": m}
    return None

nets = {}
for f in sorted(glob.glob(os.path.join(sys.argv[1], "nw_*.json"))):
    J = json.load(open(f))
    for name, d in J["networks"].items():
        if "closed_walks_at_centre" in d:
            nets[name + " (centre)"] = d["closed_walks_at_centre"]
        else:
            for site, e in d.items():
                nets[name + " " + site] = e["closed_walks"]
res = {"references": list(ref), "matches": [], "tested": []}
for nn, W in nets.items():
    for pn, s in parts(W).items():
        # drop leading zeros consistently for the odd part (W_1 = 0)
        for rn, a in ref.items():
            for shift in (0, 1):
                ss = s[shift:]
                mm = match(ss, a)
                res["tested"].append([nn, pn, rn, shift])
                if mm:
                    res["matches"].append({"network": nn, "part": pn, "ref": rn, "shift": shift, **mm})
res["n_tests"] = len(res["tested"]); del res["tested"]
res["networks"] = {k: v for k, v in nets.items()}
json.dump(res, open(sys.argv[2], "w"), indent=1)
print("tests", res["n_tests"], "matches", len(res["matches"]))
for m in res["matches"]: print(m)
