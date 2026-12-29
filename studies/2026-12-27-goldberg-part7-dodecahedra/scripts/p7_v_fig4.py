"""Part VII (29 Dec 2026): Goldberg's two drawings of 12-V compared with his own text, corner by corner.
Purpose: Fig. 7's 12-V panel (p. 85) has the inner edges off the text's cell (p7_v_inner.py). Fig. 4 (p. 82) is his lettered
drawing of the same cell, the one the text describes ("A is equidistant from B, C, H and G"; "the quadrilaterals ... have the same
slope"). This script measures, from corners read by hand off the 300-dpi pages (Fig. 4: page px, about +-3 px; Fig. 7: panel px,
snapped to extracted corners in p7_v_inner.py), for each figure: (1) where the apex A is drawn against the circumcentre of the
drawn trapezoid; (2) the angle of the ridges AD, AF to the legs (text: perpendicular bisectors); (3) the drawn heights of E, J, D, F
as fractions of the apex rise against the equal-slope values c^2/R^2, g^2/R^2, 1/2, 1/2; (4) whether the drawn face C E A D and
H J A D are flat: the distance of D from the plane through the other three, built from his own plan and elevations.
Plain arithmetic, no fit. FINAL ok when the readings are usable in both figures: the drawn trapezoid's legs equal within 3 % and
the apex rise the same in the front and side views within 5 px (else the heights could not be compared). With Claude (Anthropic)."""
import numpy as np
FIG = {'Fig. 4 (p. 82)': dict(
          top=dict(C=(433, 1615), B=(955, 1615), H=(580, 1997), G=(803, 1997), E=(693, 1615), J=(693, 1997), A=(693, 1730), D=(505, 1808), F=(878, 1806)),
          front=dict(A=2057, D=2165, F=2165, J=2200, E=2100, corners=(2220, 2220, 2220, 2222)),
          side=dict(A=2057, E=2095, F=2167, J=2200, corners=(2222, 2220)), sideA=1415 - 1300, depth=1415 - 1037),
       'Fig. 7 12-V (p. 85)': dict(
          top=dict(C=(17, 12), B=(221, 13), H=(74, 162), G=(166, 162), E=(119, 12.2), J=(121, 162), A=(119.5, 45.5), D=(44, 84.2), F=(193, 90)),
          front=dict(A=219.3, D=257.3, F=257.0, J=265.8, corners=(272, 274.3, 273.3, 274)),
          side=dict(A=216, E=223, F=267.8, J=268, corners=(275, 273)), sideA=428.8 - 401, depth=428.8 - 280.2)}
ok = True
for name, f in FIG.items():
    t = {k: np.array(v, float) for k, v in f['top'].items()}; h = t['J'][1] - t['E'][1]
    M = np.array([2 * (t[k] - t['C']) for k in 'BGH']); rhs = np.array([t[k] @ t[k] - t['C'] @ t['C'] for k in 'BGH'])
    O = np.linalg.lstsq(M, rhs, rcond=None)[0]; R2 = np.mean([(t[k] - O) @ (t[k] - O) for k in 'CBGH'])
    print(f'{name}: plan height {h:.0f} px; half-sides c = {np.linalg.norm(t["B"] - t["C"]) / h:.3f}, g = {np.linalg.norm(t["G"] - t["H"]) / h:.3f} (height 2), c + g = {(np.linalg.norm(t["B"] - t["C"]) + np.linalg.norm(t["G"] - t["H"])) / h:.3f}')
    print(f'  (1) apex A drawn {t["A"][1] - t["E"][1]:.1f} px below the long side ({(t["A"][1] - t["E"][1]) / h:.3f} h); circumcentre {O[1] - t["E"][1]:.1f} px ({(O[1] - t["E"][1]) / h:.3f} h): '
          f'drawn A is {O[1] - t["A"][1]:+.1f} px nearer the long side = {100 * (O[1] - t["A"][1]) / h:.1f} % of the height; side view puts the apex {f["sideA"]:.1f} px from the long side '
          f'({f["sideA"] / f["depth"]:.3f} of the depth); |AC| / |AH| = {np.linalg.norm(t["A"] - t["C"]) / np.linalg.norm(t["A"] - t["H"]):.3f} (text: 1)')
    ang = lambda u, v: np.degrees(np.arccos(abs(u @ v) / np.linalg.norm(u) / np.linalg.norm(v)))
    print(f'  (2) ridge to leg: AD to CH {ang(t["D"] - t["A"], t["H"] - t["C"]):.1f} deg, AF to BG {ang(t["F"] - t["A"], t["G"] - t["B"]):.1f} deg (text: 90); D at {np.linalg.norm(t["D"] - t["C"]) / np.linalg.norm(t["H"] - t["C"]):.3f}, F at {np.linalg.norm(t["F"] - t["B"]) / np.linalg.norm(t["G"] - t["B"]):.3f} of the leg (text: 0.5)')
    pred = dict(E=(t['E'] - t['C']) @ (O - t['C']) / R2, J=(t['J'] - t['H']) @ (O - t['H']) / R2, D=0.5, F=0.5); Z = {}
    for v in ('front', 'side'):
        e = f[v]; lev = np.mean(e['corners']); zA = lev - e['A']; Z[v] = {k: lev - e[k] for k in e if k != 'corners'}
        print(f'  (3) {v} view: apex rise {zA:.1f} px; ' + '; '.join(f'{k} {Z[v][k]:.1f} px = {Z[v][k] / zA:.2f} (equal slope {pred[k]:.2f}, {pred[k] * zA - Z[v][k]:+.1f} px low)' for k in 'EJDF' if k in e))
    def off(a, b, c, d, z):          # distance of d from the plane through a, b, c; points = plan (x, y) with drawn height z
        P = [np.r_[t[k], z[k]] for k in (a, b, c, d)]; nrm = np.cross(P[1] - P[0], P[2] - P[0]); nrm /= np.linalg.norm(nrm); return abs((P[3] - P[0]) @ nrm)
    for v in ('front', 'side'):
        z = dict(Z[v]); z.update(C=0.0, H=0.0); z.setdefault('E', Z['side']['E']); z.setdefault('D', z.get('F')); src = '' if 'E' in f[v] else ' (E from the side view)'
        print(f'  (4) {v} heights{src}: D lies {off("C", "E", "A", "D", z):.1f} px off the plane C E A and {off("H", "J", "A", "D", z):.1f} px off the plane H J A ({100 * off("C", "E", "A", "D", z) / h:.1f} % and {100 * off("H", "J", "A", "D", z) / h:.1f} % of the plan height)')
    legs = np.linalg.norm(t['H'] - t['C']) / np.linalg.norm(t['G'] - t['B']); good = abs(legs - 1) <= 0.03 and abs(Z['front']['A'] - Z['side']['A']) <= 5; ok &= good
    print(f'  readings: leg ratio {legs:.3f}, apex rise front {Z["front"]["A"]:.1f} px, side {Z["side"]["A"]:.1f} px: {"usable" if good else "NOT USABLE"}')
    if name.startswith('Fig. 7'): print(f'  own views: ridge point F stands {Z["front"]["F"]:.1f} px above the corners in the front view and {Z["side"]["F"]:.1f} px in the side view (same scale; apex rise {Z["front"]["A"]:.1f} and {Z["side"]["A"]:.1f} px)')
print('FINAL ok' if ok else 'FINAL FAIL (readings not usable: legs unequal or the two elevations disagree on the apex rise)')
