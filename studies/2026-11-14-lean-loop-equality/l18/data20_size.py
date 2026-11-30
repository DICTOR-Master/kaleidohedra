# Data size of the length-20 Lean step against Palomar's 16 GB runner (1 Dec 2026, DICTO "start the length 20 data size check
# for Palomar"; with Claude (Anthropic)). For l = 18 and l = 20, through the definitions of law18_terms.py (mirrors of the Lean
# library): arc-table sizes per letter pattern (paths of length i from the start atom, i in the arc lengths used), candidate
# meeting pairs and four-point classes per far length n, and the number of shape-value sums. The ratios 20/18, applied to the
# measured l = 18 builds (Data18T 93 s / 4.0 GB, Data18C 684 s / 6.0 GB, Data18V 639 s / 5.1 GB), estimate the l = 20 modules.
import sys, time
src = open('law18_terms.py').read(); src = src[:src.index("LAW = {")]
exec(compile(src.replace("offs = range(-16, 17)", "offs = range(-OFF, OFF + 1)"), "law18_terms", "exec"))
PATS = [(1, 0), (1, 2), (2, 0), (2, 1)]
def meet_pairs(ext, n, L, OFF):
    cnt = 0; b0 = (0, 0); offs = range(-OFF, OFF + 1)
    for i in L:
        L1 = [l for l in ext(i, ((0, 0, 0, 1),)) if l[0][0] == 0 and l[0][3] == 1]
        for f in [(dx, dy) for dx in offs for dy in offs if dx % 3 == 0 and dy % 3 == 0]:
            L2 = [l for l in ext(n - i, ((0, f[0], f[1], 1),)) if l[0][0] == 0 and l[0][3] == 1]
            for l1 in L1:
                s1 = set(l1)
                cnt += sum(1 for l2 in L2 if s1 & set(l2))
    return cnt
res = {}
for l, splits, OFFl in ((18, [(6, 8), (8, 6)], 16), (20, [(6, 10), (8, 8), (10, 6)], 20)):
    OFF = OFFl; t0 = time.time()
    fars = sorted({s for _, s in splits}); arcl = list(range(2, max(fars) - 1, 2))
    tab = {}; cand = {}; cls = {}
    for b1, b2 in PATS:
        sig = lambda j, b1=b1, b2=b2: {1: b1, 2: b2}.get(j, 0)
        ext, _ = make(sig)
        tab[(b1, b2)] = {i: len(ext(i, ((0, 0, 0, 1),))) for i in arcl}
        for n in fars:
            cand[(b1, b2, n)] = meet_pairs(ext, n, list(range(2, n, 2)), OFF)
            cls[(b1, b2, n)] = len(classes(ext, n, list(range(2, n, 2))))
        print(f"l={l} far {b1}{b2}: table sizes {tab[(b1, b2)]}, meeting pairs {[cand[(b1, b2, n)] for n in fars]}, classes {[cls[(b1, b2, n)] for n in fars]} ({time.time() - t0:.0f} s)", flush=True)
    res[l] = dict(tab=sum(sum(v.values()) for v in tab.values()), cand=sum(cand.values()), cls=sum(cls.values()),
                  sums=len(PATS) ** 2 * 5 * len(splits))
    print(f"l={l} TOTAL: table paths {res[l]['tab']}, meeting pairs {res[l]['cand']}, classes {res[l]['cls']}, sums {res[l]['sums']}", flush=True)
r = {k: res[20][k] / res[18][k] for k in res[18]}
print("ratios 20/18:", {k: round(v, 2) for k, v in r.items()})
est = {'Data20T (tables)': (93, 4.0, r['tab']), 'Data20C (completeness)': (684, 6.0, r['cand']), 'Data20V (values)': (639, 5.1, r['cls'] * r['sums'] / 1)}
for name, (t, gb, f) in est.items():
    print(f"  {name}: about {t * f / 60:.0f} min and {gb * f:.1f} GB if time and memory scale with the ratio {f:.2f} (16 GB runner: {'fits' if gb * f < 14 else 'SPLIT NEEDED into ' + str(int(gb * f // 12) + 1) + ' pieces'})")
print("FINAL ok" if res[20]['cls'] > 0 else "FINAL FAIL")
