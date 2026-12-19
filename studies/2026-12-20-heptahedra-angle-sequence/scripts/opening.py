# Opening (c): exact azimuths of the centre beams, cone by cone, round the corner axis (20 Dec 2026, DICTO chose his opening
# 0, 72, 144, 216, 288, 360 for the comments; with Claude (Anthropic)).
# PURPOSE: give every centre-beam angle exactly: a whole/rational number of degrees when it is one (proved by sympy: the beam's
# projected direction times e^{-i theta} has zero imaginary part, exactly), otherwise k*(180/fold) +- arctan(sqrt q), q exact.
# Input angle_seq.json (u, v exact in Z[sqrt5]; true direction (u, v/sqrt(A.A))). Usage: python3 opening.py angle_seq.json -> opening.json
import sys, json, math
import sympy as sp
D = json.load(open(sys.argv[1])); s5 = sp.sqrt(5); out = {}; allok = True
q = lambda x: sp.Integer(x[0]) + sp.Integer(x[1]) * s5
for nm, v in D.items():
    AA = q(v['AA']); fold = v['fold']; cones = []
    for c in v['cones']:
        angs = []
        for a in c['azimuths']:
            u, w = q(a['u']), q(a['v']) / sp.sqrt(AA); deg = a['deg']
            lab = None
            for N in (1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 15, 18, 20, 24, 30, 36, 40, 45, 60, 72, 90, 120, 180, 360):
                kk = round(deg * N / 180)
                if abs(kk * 180 / N - deg) < 1e-9:
                    th = sp.pi * kk / N
                    if sp.simplify(w * sp.cos(th) - u * sp.sin(th)) == 0 and sp.simplify(u * sp.cos(th) + w * sp.sin(th)) > 0:
                        lab = f"{sp.Rational(kk * 180, N)}°"
                    break
            if lab is None:   # nearest multiple of 180/fold, plus/minus arctan sqrt q (q = tan^2 of the remainder, exact)
                st = 180 / fold; kk = round(deg / st); th = sp.pi * kk / fold; d = deg - kk * st
                tr = sp.radsimp(sp.simplify((w * sp.cos(th) - u * sp.sin(th)) / (u * sp.cos(th) + w * sp.sin(th))))
                q2 = sp.radsimp(sp.expand(tr ** 2))
                assert abs(math.degrees(math.atan(float(tr))) - d) < 1e-9
                lab = f"{int(kk * st) % 360}° {'+' if d > 0 else '−'} arctan √({sp.nsimplify(q2)}) = {deg:.10f}°"
            angs.append(lab)
        cones.append(dict(polar_deg=c['polar_deg'], n_beams=c['n_beams'], angles=angs))
        print(nm, f"cone {c['polar_deg']:.6f}° ({c['n_beams']} beams):", ', '.join(angs) if angs else '(on the axis)', flush=True)
    out[nm] = cones
ic = [c for c in out['icosahedron'] if c['angles']][0]['angles']
ok = ic == ['0°', '72°', '144°', '216°', '288°']; print("icosahedron first cone = 0, 72, 144, 216, 288:", ok)
json.dump(out, open('opening.json', 'w'), indent=1)
print("FINAL ok" if ok else "FINAL FAIL")
