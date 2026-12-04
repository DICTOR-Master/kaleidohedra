#!/usr/bin/env python3
"""Certify every crossing t1 = 1 that the screen found on a two-orbit Ih family (one axis orbit + 60 on a mirror arc):
bisect in double precision to a bracket of width 2e-4 around the crossing, then certify.py (Krawczyk + Arb) on it.
Crossings on the families with three or more orbits are listed, not certified (they need a Krawczyk test in two or more
depths, not built here). -> data/certify.json"""
import json, sys
from fractions import Fraction as Fr
sys.argv = ["x"]
exec(open("scripts/screen.py").read().split("if __name__")[0])
import importlib.util
spec = importlib.util.spec_from_file_location("cert", "scripts/certify.py"); cert = importlib.util.module_from_spec(spec); spec.loader.exec_module(cert)
scr = json.load(open("data/screen.json"))
fams = {f[0]: f for f in FAMS}
out = []; listed = []
for fr in scr["families"]:
    name = fr["family"]
    for (s0, s1_, t0, t1_) in fr["crossings"]:
        two = name.startswith("Ih: ") and name.count("+") == 1
        if not two:
            listed.append(dict(family=name, bracket=[s0, s1_], t1=[t0, t1_])); continue
        X = name.split(": ")[1].split(" + ")[0]; arc = name.split("arc ")[1]
        f = fams[name]
        good = [r for r in fr["rows"] if "t1" in r]
        def t1f(s):   # warm start from the nearest screen sample (as the screen itself did)
            near = min(good, key=lambda r: abs(r["s"] - s))
            r = run_family(name, f[1], f[2], f[3], f[4], [s], x0=np.array(near["logdepths"]))["rows"][0]; return r.get("t1"), r
        lo, hi = s0, s1_; tlo, _ = t1f(lo)
        for _ in range(40):
            m = (lo + hi) / 2; tm, _ = t1f(m)
            for eps in (1e-7, -1e-7, 1e-6, -1e-6):        # a failed double-precision solve: step aside
                if tm is not None: break
                m2 = m + eps * (hi - lo); tm, _ = t1f(m2)
                if tm is not None: m = m2
            if tm is None: break
            if (tm - 1) * (tlo - 1) > 0: lo, tlo = m, tm
            else: hi = m
        sc = (lo + hi) / 2
        sa = Fr(round(sc * 10000) - 1, 10000); sb = Fr(round(sc * 10000) + 1, 10000)
        ta, ra = t1f(float(sa)); tb, rb = t1f(float(sb))
        if ta is None or tb is None or (ta - 1) * (tb - 1) >= 0:
            out.append(dict(family=name, bracket=[str(sa), str(sb)], note="float bracket failed")); continue
        dg = float(np.exp(ra["logdepths"][0]))
        try:
            res = cert.certify(X, arc, sa, sb, dg, 100)
        except Exception as e:
            res = dict(family=name, bracket=[str(sa), str(sb)], error=repr(e))
        res["screen_family"] = name
        out.append(res)
        json.dump(dict(certified=out, listed_not_certified=listed), open("data/certify.json", "w"), indent=1)
        print("PROGRESS", name, sa, sb, res.get("sign_change_certified"), flush=True)
# negative control: a bracket with both ends above 1 (D12 + 60 on D-I, before its crossing) must not certify a sign change
neg = cert.certify("D12", "D-I", Fr(6560, 10000), Fr(6562, 10000), 1.0019, 20)
negok = (not neg["sign_change_certified"]) and neg["t1_a_above_1"] and neg["t1_b_above_1"]
print("negative control (both ends above 1, no sign change):", negok, flush=True)
json.dump(dict(certified=out, listed_not_certified=listed, negative_control=neg), open("data/certify.json", "w"), indent=1)
ok = sum(1 for r in out if r.get("sign_change_certified"))
print(f"certified sign changes: {ok} of {len(out)} two-orbit crossings; listed (three or more orbits): {len(listed)}")
print("FINAL ok" if negok and ok >= 1 and all(r.get("sign_change_certified") for r in out) else "FINAL FAIL")
