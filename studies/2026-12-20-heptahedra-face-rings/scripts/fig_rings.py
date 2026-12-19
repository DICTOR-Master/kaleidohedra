# Pilot page for the face rings (20 Dec 2026, with Claude (Anthropic)); reads rings.json from face_rings.py.
# Per solid (D I C T O): drawing of the section (pieces of body and shells 1..4, shaded by shell) with the outline of the part that
# holds the core for n = 0..4, spikes and pits marked; table n = 0..7: corners, spikes, pits, interior angles (exact), turns sorted
# with counts, smallest turn, islands, windows. Also writes summary.txt with the exact check that the turns add to 360 degrees.
# Usage: python3 fig_rings.py OUT.pdf LOGO.png
import sys, json, re, textwrap, numpy as np
from collections import Counter
from fractions import Fraction
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
R = json.load(open('rings.json')); out, logo = sys.argv[1], sys.argv[2]
ORDER = [('dodecahedron', 'D', 'Dodecahedron', (138, 92, 196)), ('icosahedron', 'I', 'Icosahedron', (58, 112, 205)),
         ('cube', 'C', 'Cube', (72, 142, 72)), ('tetrahedron', 'T', 'Tetrahedron', (205, 62, 40)), ('octahedron', 'O', 'Octahedron', (232, 200, 82))]
DRAWN = 4
import math; BETA = math.degrees(math.acos(math.sqrt((23 + 3 * 5 ** 0.5) / 32)))
# Icosahedron angles: with beta = arccos(sqrt((23+3*sqrt5)/32)) = 15.522...°, exactly
#   arccos(sqrt((23-3*sqrt5)/32)) = 60° - beta   (cos of the sum: sqrt(484)/32 - sqrt(36)/32 = 1/2)
#   arccos(sqrt((9-3*sqrt5)/16))  = 60° + beta/2 (twice it = 180° - (60° - beta): cos 2c = (1-3*sqrt5)/8 = -sqrt((23-3*sqrt5)/32))
BASE = {'arccos(√((23+3√5)/32))': (Fraction(0), Fraction(1)), 'arccos(√((23-3√5)/32))': (Fraction(60), Fraction(-1)),
        'arccos(√((9-3√5)/16))': (Fraction(60), Fraction(1, 2))}
def parse(lab):
    """exact label -> (rational degrees, coefficient of beta)"""
    lab = lab.strip()
    if lab.startswith('360° − '): r, k = parse(lab[len('360° − '):]); return 360 - r, -k
    m = re.fullmatch(r"(-?[\d.]+)°", lab)
    if m: return Fraction(m.group(1)).limit_denominator(1000), Fraction(0)
    m = re.fullmatch(r"(-?\d+)° ([+-]) (arccos\(.*\))", lab)
    if m:
        r, k = parse(m.group(3)); sg = 1 if m.group(2) == '+' else -1; return int(m.group(1)) + sg * r, sg * k
    if lab.startswith('arccos(-'): r, k = BASE['arccos(' + lab[8:]]; return 180 - r, -k
    return BASE[lab]
def beta_form(lab):
    r, k = parse(lab)
    if k == 0: return f"{r}°"
    ks = {1: '', -1: '−'}.get(k, f"{k}".replace('-', '−'))
    ks = {Fraction(1, 2): '½', Fraction(-1, 2): '−½'}.get(k, ks)
    return f"{r}° {'+' if k > 0 else '−'} {ks.lstrip('−')}β"
def exact_turn_sum(corners):
    rat = Fraction(0); kb = Fraction(0)
    for c in corners:
        r, k = parse(c['exact']); rat += 180 - r; kb -= k
        assert abs(float(r) + float(k) * BETA - c['interior']) < 1e-7, (c['exact'], c['interior'])
    return rat, ({'beta': kb} if kb else {})
def canon(seq):
    """cyclic word up to rotation and reflection"""
    n = len(seq); cands = []
    for s in (seq, seq[::-1]):
        for i in range(n): cands.append(tuple(s[i:] + s[:i]))
    return min(cands)
def fmt_turn(t): return f"{t:+.2f}".rstrip('0').rstrip('.') + "°"
summary = []
fig = plt.figure(figsize=(11.69, 16.54))
fig.text(0.5, 0.985, "DICTO Heptahedra: face rings, pilot", ha='center', va='top', fontsize=15, weight='bold')
fig.text(0.5, 0.968, "Each cluster (body = ring 0, then shells 1, 2, ...) cut by one plane through the centre, parallel to a face of the solid. "
         "Ring n = outline of the part of the section that holds the core.\nWalking round it anticlockwise, a spike turns left (+) and a pit turns right (−); "
         "the turns add to 360° in every ring (checked exactly).\nDrawing: shells 0 to 4 (pieces shaded by shell, alternate shells lighter); table: rings 0 to 7.",
         ha='center', va='top', fontsize=8.2)
H = 0.182; top = 0.94
for row, (nm, L, full, rgb) in enumerate(ORDER):
    col = np.array(rgb) / 255; v = R[nm]; rings = v['rings']
    y0 = top - (row + 1) * H
    ax = fig.add_axes([0.03, y0 + 0.008, 0.25, H - 0.02]); ax.set_aspect('equal'); ax.axis('off')
    for p in v['pieces']:
        if p['shell'] > DRAWN: continue
        xy = np.array(p['xy']); lt = 0.55 + 0.3 * (p['shell'] % 2) if p['shell'] else 0.35
        ax.fill(xy[:, 0], xy[:, 1], color=col * (1 - lt) + lt, lw=0.15, ec='white', zorder=1)
    for r in rings[:DRAWN + 1]:
        P = np.array([c['xy'] for c in r['corners']]); P2 = np.vstack([P, P[:1]])
        dark = 0.55 - 0.1 * r['n']
        ax.plot(P2[:, 0], P2[:, 1], color=col * dark, lw=0.9, zorder=3)
        sp = np.array([c['turn'] > 0 for c in r['corners']])
        ax.scatter(P[sp, 0], P[sp, 1], s=7, marker='o', color=col * dark, zorder=4, lw=0)
        ax.scatter(P[~sp, 0], P[~sp, 1], s=9, marker='s', facecolor='white', edgecolor='black', lw=0.5, zorder=5)
    ax.set_title(f"{L}  {full}", fontsize=11, weight='bold', color=col * 0.7, loc='left', pad=2)
    # table
    labs = sorted({c['exact'] for r in rings for c in r['corners']}, key=lambda s: min(c['interior'] for r in rings for c in r['corners'] if c['exact'] == s))
    letter = {s: chr(97 + i) for i, s in enumerate(labs)}
    deg = {s: next(c['interior'] for r in rings for c in r['corners'] if c['exact'] == s) for s in labs}
    head = ["n", "corners", "spikes", "pits", "interior angles (letter × count)", "turns, sorted (count)", "smallest\nturn", "islands\nout / in", "windows"]
    rows = []; prev = None; changed = []
    for r in rings:
        C = r['corners']; cnt = Counter(c['exact'] for c in C)
        ang = "\n".join(textwrap.wrap("  ".join(f"{letter[s]}×{cnt[s]}" for s in labs if cnt[s]).replace(' ', '\u00a0').replace('\u00a0\u00a0', '  '), 30))
        tc = Counter(round(c['turn'], 4) for c in C)
        turns = "\n".join(textwrap.wrap("  ".join(f"{fmt_turn(t)}({k})" for t, k in sorted(tc.items())).replace(' ', '\u00a0').replace('\u00a0\u00a0', '  '), 60))
        small = min(abs(c['turn']) for c in C)
        isl = r['islands']; io = sum(i['inside_outline'] for i in isl)
        sig = canon([c['exact'] for c in C]); diff = prev is None or sig != prev; prev = sig
        if diff: changed.append(r['n'])
        rows.append([f"{r['n']}{' *' if diff else ''}", len(C), sum(c['turn'] > 0 for c in C), sum(c['turn'] < 0 for c in C), ang, turns,
                     f"{small:.4g}°", f"{len(isl) - io} / {io}", len(r['holes'])])
        rat, irr = exact_turn_sum(C)
        summary.append(f"{nm} n={r['n']}: corners {len(C)}, exact turn sum = {rat}°{' + ' + str(irr) if irr else ''}; numeric {r['turn_sum']:.12f}; "
                       f"islands {len(isl)} ({io} inside the outline); windows {len(r['holes'])}; union area {r['union_area']:.9f} = sum {r['sum_section_area']:.9f}; "
                       f"sampled-point mismatches {r['mc_mismatch']}/{r['mc_points']}")
    tax = fig.add_axes([0.29, y0 + 0.035, 0.69, H - 0.05]); tax.axis('off')
    tb = tax.table(cellText=[[str(x) for x in rw] for rw in rows], colLabels=head, loc='upper center', cellLoc='center',
                   colWidths=[0.04, 0.065, 0.055, 0.045, 0.21, 0.37, 0.075, 0.07, 0.07])
    tb.auto_set_font_size(False); tb.set_fontsize(6.2); tb.scale(1, 1.0)
    nl = [1] + [max(str(x).count('\n') + 1 for x in rw) for rw in rows]
    for (i, j), cell in tb.get_celld().items():
        cell.set_linewidth(0.3)
        if i > 0 and nl[i] > 1: cell.set_height(cell.get_height() * (0.55 + 0.45 * nl[i]))
        if i == 0: cell.set_facecolor(col * 0.25 + 0.75); cell.set_height(cell.get_height() * 1.7); cell.set_text_props(weight='bold')
        if j in (4, 5) and i > 0: cell.set_text_props(ha='left'); cell._loc = 'left'
    key = "   ".join(f"{letter[s]} = {beta_form(s)}" + (f" = {deg[s]:.4f}°" if parse(s)[1] else "") for s in labs)
    if any(parse(s)[1] for s in labs): key += "    with β = arccos √((23+3√5)/32) = 15.5225°"
    fig.text(0.29, y0 + 0.012, "\n".join(textwrap.wrap("angles: " + key, 165)), fontsize=6.0, va='bottom')
    fig.text(0.29, y0 + 0.003, f"* = ring differs from the one before in its corner pattern (cyclic sequence of angles): rings {', '.join(map(str, changed))}",
             fontsize=6.0, va='bottom', style='italic')
    summary.append(f"{nm}: rings that differ from the previous one: {changed}")
# key of markers
hl = [Line2D([], [], marker='o', ls='', color='0.3', ms=4, label='spike (convex corner, turn +)'),
      Line2D([], [], marker='s', ls='', mfc='white', mec='black', ms=4, label='pit (reflex corner, turn −)'),
      Line2D([], [], color='0.3', lw=1, label='ring n (darker = nearer the core)')]
fig.legend(handles=hl, loc='lower left', bbox_to_anchor=(0.03, 0.012), ncol=3, fontsize=7.5, frameon=False)
fig.text(0.03, 0.006, "islands = parts of the section not joined to the core part (out = outside ring n, in = inside a window of it); "
         "windows = holes inside ring n. Exact angles: corners lie on piece vertices; cosines in Q(√5). Pilot, 20 Dec 2026, with Claude Code.",
         fontsize=6.2)
im = plt.imread(logo); lax = fig.add_axes([0.905, 0.004, 0.075, 0.04]); lax.imshow(im); lax.axis('off')
fig.savefig(out); open('summary.txt', 'w').write("\n".join(summary) + "\n")
print("\n".join(summary)); print("FINAL ok")
