# Pilot page for the beam angles round a corner axis (20 Dec 2026, with Claude (Anthropic)); reads beams.json from beam_angles.py.
# Per solid (D I C T O): view down the axis through a corner (nodes of body and shells 1..3 shaded by shell; the beams at the centre
# drawn, the cone nearest the axis drawn bold with rays at its angles); three small tables: (c) beams at the centre by cone,
# (b) nodes by distance from the centre, (a) nodes by shell.
# Usage: python3 fig_beams.py OUT.pdf LOGO.png
import sys, json, re, numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
R = json.load(open('beams.json')); out, logo = sys.argv[1], sys.argv[2]
ORDER = [('dodecahedron', 'D', 'Dodecahedron', (138, 92, 196)), ('icosahedron', 'I', 'Icosahedron', (58, 112, 205)),
         ('cube', 'C', 'Cube', (72, 142, 72)), ('tetrahedron', 'T', 'Tetrahedron', (205, 62, 40)), ('octahedron', 'O', 'Octahedron', (232, 200, 82))]
def short(labels, sym):
    """exact labels -> short text; one irrational arctan term is named by a symbol"""
    terms = sorted({m for s in labels for m in re.findall(r"arctan√\([^)]*\)", s)}); names = {}
    for k, t in enumerate(terms): names[t] = sym[k] if k < len(sym) else t
    txt = []
    for s in labels:
        for t, n in names.items(): s = s.replace(t, n)
        txt.append((s[5:] if s.startswith('0° + ') else s).replace(' ', ''))
    return ", ".join(txt), names
def gap(g): return "—" if g is None else f"{g:.4g}°"
def yes(r, prev): return "—" if not prev else ("yes" if r['contains_previous'] else "no")
fig = plt.figure(figsize=(11.69, 16.54))
fig.text(0.5, 0.985, "DICTO Heptahedra: angles round a corner axis, pilot", ha='center', va='top', fontsize=15, weight='bold')
fig.text(0.5, 0.968, "Axis from the centre through one corner of the solid (I 5-fold, O 4-fold, D C T 3-fold). Beams = piece edges, nodes = piece corners. "
         "\nEach node off the axis has an angle round the axis, measured from the body node nearest the axis on the corner's side. "
         "\nRings three ways: (c) the beams at the very centre, grouped by their angle from the axis (cones); (b) nodes by distance from the centre; "
         "(a) nodes by shell.\nView: looking down the axis from the corner; nodes of shells 0 to 2 (darker = nearer the core); beams at the centre in black, "
         "the cone nearest the axis bold,\nwith rays at its angles. Nodes on the axis have no angle. D and C pieces also have the face centres as corners: their centre beams form extra cones.", ha='center', va='top', fontsize=8)
H = 0.182; top = 0.935
for row, (nm, L, full, rgb) in enumerate(ORDER):
    col = np.array(rgb) / 255; v = R[nm]; y0 = top - (row + 1) * H
    ax = fig.add_axes([0.02, y0 + 0.006, 0.2, H - 0.02]); ax.set_aspect('equal'); ax.axis('off')
    for d in (2, 1, 0):
        P = np.array(v['proj'][str(d)]); lt = 0.15 + 0.22 * d
        ax.scatter(P[:, 0], P[:, 1], s=1.2 if d else 3, color=col * (1 - lt) + lt, lw=0, zorder=2 + (3 - d))
    E = np.array(v['centre_beams']); first = [r for r in v['cones'] if r['n_angles']][0]
    rmax = np.abs(np.array(v['proj']['1'])[:, :2]).max()
    for a in first['angles']:
        t = np.radians(a); ax.plot([0, rmax * np.cos(t)], [0, rmax * np.sin(t)], color=col * 0.6, lw=0.6, ls=(0, (4, 2)), zorder=6)
    pol = np.degrees(np.arccos(np.clip(E[:, 2] / np.linalg.norm(E, axis=1), -1, 1)))
    fp = float(first['ring'].split()[1].rstrip('°'))
    for e, p in zip(E, pol):
        b = abs(p - fp) < 1e-3
        ax.plot([0, e[0]], [0, e[1]], color='black', lw=1.6 if b else 0.5, zorder=8 if b else 7)
        if b: ax.scatter([e[0]], [e[1]], s=14, color='black', zorder=9)
    ax.scatter([0], [0], s=12, marker='+', color='black', zorder=10)
    ax.set_title(f"{L}  {full}  ({v['fold']}-fold)", fontsize=10.5, weight='bold', color=col * 0.7, loc='left', pad=2)
    head_c = col * 0.25 + 0.75
    def table(x, w, rows, head, widths, fs=6.2):
        tax = fig.add_axes([x, y0 + 0.028, w, H - 0.04]); tax.axis('off')
        tb = tax.table(cellText=rows, colLabels=head, loc='upper center', cellLoc='center', colWidths=widths)
        tb.auto_set_font_size(False); tb.set_fontsize(fs); tb.scale(1, 1.0)
        for (i, j), c in tb.get_celld().items():
            c.set_linewidth(0.3)
            if i == 0: c.set_facecolor(head_c); c.set_text_props(weight='bold'); c.set_height(c.get_height() * 1.7)
        return tb
    # (c) cones
    syms = 'αβγδ'; rows = []; allnames = {}
    for r in v['cones']:
        lst, names = short(r['exact'], [s for s in syms if s not in allnames.values()]) if r['n_angles'] else ("on the axis", {})
        for t, n in names.items(): allnames.setdefault(t, n)
        for t, n in allnames.items(): lst = lst.replace(t, n)
        rows.append([r['ring'].split()[1], str(r['n_angles'] or '—'), lst])
    tb = table(0.235, 0.33, rows, ["(c) cone", "angles", "angles round the axis (beams at the centre)"], [0.16, 0.12, 0.72], fs=6.0)
    for (i, j), c in tb.get_celld().items():
        if j == 2 and i > 0: c._loc = 'left'
    note = "   ".join(f"{n} = {t} = {np.degrees(np.arctan(np.sqrt(eval(re.sub(r'(\d)√5', r'\1*5**0.5', t[8:-1]).replace('√5', '5**0.5'))))):.4f}°" for t, n in allnames.items()) if allnames else ""
    # (b) spheres
    rows = []; prev = False
    for r in v['spheres'][1:9]:
        rows.append([r['ring'].replace('r² = ', ''), str(r['n_angles']), gap(r['smallest_gap']), yes(r, prev), str(len(r['on_axis']))]); prev = r['n_angles'] > 0
    table(0.575, 0.2, rows, ["(b) r²", "angles", "smallest\ngap", "holds\nprevious", "on\naxis"], [0.3, 0.15, 0.2, 0.2, 0.15])
    # (a) shells
    rows = []
    for k, r in enumerate(v['shells']):
        rows.append([str(k), str(r['n_angles']), gap(r['smallest_gap']), yes(r, k > 0), str(len(r['on_axis']))])
    table(0.785, 0.2, rows, ["(a) shell", "angles", "smallest\ngap", "holds\nprevious", "on\naxis"], [0.2, 0.18, 0.24, 0.22, 0.16])
    fig.text(0.235, y0 + 0.012, note, fontsize=6.0, va='bottom')
    sh = v['shells']; trend = "shrinks every shell" if all(sh[k + 1]['smallest_gap'] <= sh[k]['smallest_gap'] + 1e-9 for k in range(len(sh) - 1)) else "shrinks overall, not every shell"
    nest = "each shell's angles hold the previous shell's" if all(r['contains_previous'] for r in sh[1:]) else \
           ("shells 1–3 hold the previous; later shells do not" if all(r['contains_previous'] for r in sh[1:4]) else "the shells' angle sets are not nested")
    fig.text(0.235, y0 + 0.003, f"(a): smallest gap {gap(sh[0]['smallest_gap'])} at shell 0 → {gap(sh[-1]['smallest_gap'])} at shell 7 ({trend}); {nest}.",
             fontsize=6.0, va='bottom', style='italic')
fig.text(0.02, 0.006, "Checks: each ring's angle set is unchanged by the corner's rotation (5-, 4- or 3-fold); azimuths of the centre beams recomputed at 50 digits; "
         "exact forms: rational degrees or k·3° ± arctan√q, q in Q(√5) (rings of up to 60 angles). Pilot, 20 Dec 2026, with Claude Code.", fontsize=6.2)
im = plt.imread(logo); lax = fig.add_axes([0.905, 0.004, 0.075, 0.04]); lax.imshow(im); lax.axis('off')
fig.savefig(out); print("FINAL ok")
