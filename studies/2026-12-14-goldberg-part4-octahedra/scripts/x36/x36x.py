# three cuts (A: one through the ridge M1M2; B: three free). DICTO 26 Dec: "sloping prism maybe ... maybe with a diagonal cut". (A) a sloping cut through the ridge M1 M2 = (1,1,3)(-1,-1,3)
# (second hexagon hinged on the 16-I face L T1 T2 R M2 M1) plus one free cut; (B) two free cuts of 16-I. Record every part with
# code 2024-28 and its volume (16-I = 64; a quarter = 16). Random sampling, fixed seeds, time-boxed.
import numpy as np, time
exec(open('x36i.py').read().split("cands = {")[0])
rng = np.random.default_rng(36); t0 = time.time(); V16 = dedup(verts(H16))
def part(Hs):
    P = verts(np.vstack([H16] + Hs))
    if P is None: return None
    P = dedup(P); return P if len(P) >= 4 else None
def randplane():
    n = rng.normal(size=3); n /= np.linalg.norm(n); s = V16 @ n
    return np.r_[n, -rng.uniform(s.min(), s.max())]
res = {"A": {}, "B": {}}; tries = {"A": 0, "B": 0}
while time.time() - t0 < 130:
    th = rng.uniform(0, np.pi); n1 = np.array([np.cos(th), -np.cos(th), np.sin(th)*np.sqrt(2)]); n1 /= np.linalg.norm(n1)
    h1 = np.r_[n1, -n1 @ np.array([1, 1, 3.0])]
    if h1[:3] @ np.array([1,3,1]) + h1[3] > 0: h1 = -h1          # keep the side containing L
    for key, Hs in (("A", [h1, randplane(), randplane()]), ("B", [randplane(), randplane(), randplane()])):
        tries[key] += 1; P = part(Hs)
        if P is None: continue
        if code(P)[3] == "2024-28":
            v = round(ConvexHull(P).volume, 2); res[key][v] = res[key].get(v, 0) + 1
res["C"] = {}; tries["C"] = 0; t1 = time.time()
while time.time() - t1 < 130:
    Hs = []
    for _ in range(3):
        n = rng.normal(size=3); n /= np.linalg.norm(n); Hs.append(np.r_[n, 0.0])
    tries["C"] += 1; P = part(Hs)
    if P is None: continue
    if code(P)[3] == "2024-28":
        v = round(ConvexHull(P).volume, 2); res["C"][v] = res["C"].get(v, 0) + 1
for k in "ABC":
    vs = sorted(res[k]); print(k, "tries", tries[k], "2024-28 parts:", sum(res[k].values()), "volumes", vs[:12], "...", vs[-5:] if vs else "")
    print("   near a quarter (15-17):", {v: c for v, c in res[k].items() if 15 <= v <= 17})
