# #54 Version 4 draft (fourteen stations; DICTO 12 Dec "yes to all 123"): exact edits of papers/2026-10-25-gnomon-polar/paper.src.html.
# Every replacement must match exactly once. Table 5 from data/gnomon14x.json. With Claude (Anthropic).
import json, sys, re
P = '~/k-research/papers/2026-10-25-gnomon-polar/paper.src.html'
s = open(P).read()
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (c, a[:90]); s = s.replace(a, b)
rep("Theorem: in DICTO's twelve-station golden cycle", "Theorem: in DICTO's fourteen-station golden cycle")
rep("Paper #54 · Version 3 · 21 November 2026 (Version 2: 10 November 2026; Version 1: 25 October 2026)",
    "Paper #54 · Version 4 (draft, 12 December 2026; Version 3: 21 November 2026; Version 2: 10 November 2026; Version 1: 25 October 2026)")
rep("for Propositions 1 and 2, …/studies/2026-11-21-gaps-batch-b (commit 6d46ee1, https://github.com/DICTOR-Master/kaleidohedra/tree/6d46ee1/studies/2026-11-21-gaps-batch-b)",
    "for Propositions 1 and 2, …/studies/2026-11-21-gaps-batch-b (commit 6d46ee1, https://github.com/DICTOR-Master/kaleidohedra/tree/6d46ee1/studies/2026-11-21-gaps-batch-b); for Version 4, …/studies/2026-12-12-fourteen-station-audit")
rep("and, from his earlier papers, the twelve-station golden cycle,", "and, from his earlier papers, the golden cycle (now with fourteen stations, the Keystone and the Dancing Sun among them),")
i = s.index('<div class="meta">'); j = s.index('</div>', i) + 6
s = s[:j] + ('\n<div class="status" style="border:2px solid #a00;border-radius:2mm;padding:2mm 3mm;margin:3mm 0;font-size:9pt;color:#300;background:#fff6f6">'
             '<b>Draft notes (Version 4; delete at publication).</b> (1) Fourteen stations throughout (Theorem A, Tables 1–5, Corollary A, '
             'Proposition 1); all new numbers from study [S5], exact (the Dancing Sun in ℚ(√2, √3, √5)). (2) Step labels G3′, G3″, G5′, G5″ with face '
             'letters (DICTO 12 Dec). (3) Figures 1 and 2 still show the twelve stations: to redraw before release. (4) The fourteen-station cycle and '
             'the names Keystone and Dancing Sun follow Vajrayana #35 Version 5, itself waiting for "read ok"; release this version only after it. '
             '(5) The same Frustrua and steps go into the Golden Cycle book, Chapter 14.</div>') + s[j:]
rep('<p class="version"><b>Version 3 adds</b>',
    '<p class="version"><b>Version 4 adds</b> the fourteen stations: the Keystone between D′ and ID and the Dancing Sun between OG and rTI close '
    'the two loose steps of the twelve-station cycle (Vajrayana [5], Version 5). Theorem A holds for the fourteen stations: the new equal corner '
    'counts, the Keystone with TI and the Dancing Sun with jtI, are not similar, by exact tests. The four new step pieces are the Julias G3′, '
    'G3″, G5′ and G5″ (names DICTO\'s). Proposition 1 becomes 24 windows, every one a single scale at which the inserted solid touches both '
    'neighbours; the thin shells are gone, and the shortest gnomon from the cycle\'s own solids is two steps. The Dancing Sun is (9/2)φ³·I, so '
    'fifteen of the 91 volume ratios are golden. All new numbers are exact, those of the Dancing Sun in ℚ(√2, √3, √5) [S5].</p>\n'
    '<p class="version"><b>Version 3 adds</b>')
rep("walk through his golden cycle of twelve nested solids", "walk through his golden cycle of fourteen nested solids")
rep("shorter runs become classical gnomons, down to a single step, and at eleven exact scales the inserted solid touches both its neighbours;",
    "shorter runs become classical gnomons, down to two steps, each at a single exact scale where the inserted solid touches both its neighbours;")
rep("In the cycle I ⊂ Cleo star ⊂ D′ ⊂ ID ⊂ OG ⊂ rTI ⊂ TI ⊂ H ⊂ jtI ⊂ RT ⊂ M ⊂ I·φ³ the only",
    "In the cycle I ⊂ Cleo star ⊂ D′ ⊂ Keystone ⊂ ID ⊂ OG ⊂ Dancing Sun ⊂ rTI ⊂ TI ⊂ H ⊂ jtI ⊂ RT ⊂ M ⊂ I·φ³ the only")
rep("Cleo star = 2·I, RT = 81·I/φ², M = φ⁸·I, I·φ³ = φ·M; exactly four steps (1, 6, 7, 11) add a rational multiple of φ<sup>k</sup>·I.",
    "Cleo star = 2·I, Dancing Sun = (9/2)φ³·I, RT = 81·I/φ², M = φ⁸·I, I·φ³ = φ·M; exactly four of the thirteen steps (1, 8, 9, 13) add a rational multiple of φ<sup>k</sup>·I.")
rep("fits between two consecutive stations in exactly 23 exact windows (Table 5), giving classical gnomons shorter than a turn, down to one step.",
    "fits between two consecutive stations in exactly 24 exact windows (Table 5), each a single touching scale, giving classical gnomons shorter than a turn, down to two steps.")
rep("All results are exact (135 checks, none failed).", "All results are exact (135 checks in Versions 1–3 and the fourteen-station checks of Version 4, none failed).")
rep("and closed the last loose step with the DICTO Metaxyhexecontahedron (M) [6], making twelve stations.",
    "and closed the loose step RT ⊂ I·φ³ with the DICTO Metaxyhexecontahedron (M) [6], making twelve stations; the Keystone and the Dancing Sun then closed the two remaining loose steps, D′ ⊂ ID and OG ⊂ rTI [5, Version 5], making fourteen.")
rep("<h2>Part A. 2. The twelve stations, exactly</h2>", "<h2>Part A. 2. The fourteen stations, exactly</h2>")
rep("Ten of the twelve volumes come from the earlier papers; two, rTI and jtI, are measured here.",
    "Ten of the fourteen volumes come from the earlier papers; rTI and jtI were measured in Version 1, and the Keystone and the Dancing Sun are measured here [S5].")
rep("<td>#35 [5]</td></tr>\n<tr><td>ID</td>",
    "<td>#35 [5]</td></tr>\n<tr><td>Keystone</td><td>DICTO Keystone</td><td>truncated-icosahedron form across the 3-fold axes through D′'s 20 corners and across the 5-fold axes; touches D′ (its 20 corners) and ID (its 60 corners on ID's pentagons)</td><td>#35, Version 5 [5]</td></tr>\n<tr><td>ID</td>")
rep("<td>#31, #34 [3]</td></tr>\n",
    "<td>#31, #34 [3]</td></tr>\n<tr><td>Dancing Sun</td><td>DICTO Dancing Sun</td><td>polar of the Dancing Star (20 roof truncated triangles turned by tan θ = √3(√5 − 2)/3), scaled to hold OG; touches OG (30 corners) and rTI (20 corners on its faces); chiral</td><td>#35, Version 5 [5]</td></tr>\n")
rep("<p style=\"font-size:8.6pt\"><b>Table 1.</b> The twelve stations of one turn, from the centre out.</p>", "<p style=\"font-size:8.6pt\"><b>Table 1.</b> The fourteen stations of one turn, from the centre out.</p>")
rep("and obtained the same twelve volumes.</p>", "and obtained the same twelve volumes. Version 4 adds the Keystone (corners exact in ℚ(√5)) and the Dancing Sun (corners exact in ℚ(√2, √3, √5), volume in ℚ(√5)) [S5].</p>")
rep('<td class="n">4.4086</td></tr>\n',
    '<td class="n">4.4086</td></tr>\n<tr><td>Keystone</td><td>DICTO Keystone, between D′ and ID [5]</td><td class="n">155/48 + (19/48)√5</td><td class="n">25/8 + (87/40)√5</td><td class="n">7.9884</td></tr>\n')
rep('<td class="n">16.9309</td></tr>\n',
    '<td class="n">16.9309</td></tr>\n<tr><td>Dancing Sun</td><td>DICTO Dancing Sun, between OG and rTI [5]</td><td class="n">45/8 + (15/8)√5</td><td class="n"><b>(9/2)φ³</b> = 9 + (9/2)√5</td><td class="n">19.0623</td></tr>\n')
rep("<b>Table 2.</b> The twelve stations in the frame of [3]", "<b>Table 2.</b> The fourteen stations in the frame of [3]")
rep("Let the twelve stations be as in Table 2", "Let the fourteen stations be as in Table 2")
rep("(i) Among the twelve stations exactly one pair is similar:", "(i) Among the fourteen stations exactly one pair is similar:")
rep("similar to the same station one turn (eleven steps) earlier", "similar to the same station one turn (thirteen steps) earlier")
rep("the only stations with equal corner counts are I and I·φ³ (12 each), and the Cleo star, RT and M (32 each). I·φ³ = φ³·I by construction [2]; the Cleo star, RT and M were tested pairwise and are not similar.",
    "the only stations with equal corner counts are I and I·φ³ (12 each), the Cleo star, RT and M (32 each), the Keystone and TI (60 each) and the Dancing Sun and jtI (92 each). I·φ³ = φ³·I by construction [2]; the Cleo star, RT and M were tested pairwise and are not similar. The Keystone and TI differ in R²/d²<sub>min</sub> (circumradius over least corner distance, squared: 45 + 20√5 against 29/8 + (9/8)√5), and the Dancing Sun and jtI in the ratios of their three squared corner norms (exact; [S5]).")
rep("Theorem A is about the twelve stations as they are.", "Theorem A is about the fourteen stations as they are.")
rep("It fits in 23 ways, and at eleven sizes, most of them golden, it touches both neighbours at once.",
    "It fits in 24 ways, each at a single size, most of them golden, where it touches both neighbours at once.")
i = s.index('<div class="thm"><b>Proposition 1 (rescaled stations; exact in ℚ(√5)).</b>'); j = s.index('</div>', i) + 6
s = s[:i] + ('<div class="thm"><b>Proposition 1 (rescaled stations; exact).</b> Let X be one of the thirteen convex stations and 1 &lt; s &lt; φ³. '
    'The copy s·X fits between two consecutive stations of the endless cycle, S<sub>j</sub> ⊂ s·X ⊂ S<sub>j+1</sub>, exactly in the 24 windows of '
    'Table 5, and every window is a single scale at which s·X touches both neighbours. In each, the run of steps X → … → s·X, shorter than a turn, '
    'is a classical gnomon of X.<br>(i) <i>Shortest.</i> Two steps: ((9 − √5)/6)·jtI between RT and M, and (φ⁵/9)·RT between M and I·φ³. No single '
    'step is a gnomon: the Keystone touches D′ and the Dancing Sun touches OG, so the thin shells of Version 3 are gone.<br>'
    '(ii) <i>Golden scales.</i> Between M and I·φ³: φ·ID, φ·OG, (φ³/2)·Keystone, (φ³/3)·Dancing Sun, (φ³/3)·rTI, (φ³/3)·TI, and (φ⁵/9)·H, '
    '(φ⁵/9)·jtI, (φ⁵/9)·RT; between I·φ³ and the Cleo star·φ³: (φ³/3)·RT; between ID·φ³ and OG·φ³: (φ⁵/3)·rTI; between D′·φ³ and the Keystone·φ³ '
    'the same solids at twice the scale (2φ·ID, 2φ·OG, (2φ³/3)·Dancing Sun, rTI, TI, (2φ⁵/9)·H, jtI, RT) and 2·M. Not golden: '
    '((9√5 − 15)/4)·Dancing Sun between RT and M, and ((31 + 14√5)/19)·rTI and ·TI between the Keystone·φ³ and ID·φ³.<br>'
    '(iii) <i>The Dharma dodecahedron fits nowhere.</i> D = (3/2)·D′, and D′ has no window.</div>') + s[j:]
rep("<p><b>Proof.</b> Study [S4] rebuilt the twelve stations from the exact corners of [S3];",
    "<p><b>Proof.</b> Study [S4] rebuilt the twelve stations from the exact corners of [S3], and Version 4 reran it with the fourteen [S5, scripts/gnomon14x.py], the Dancing Sun in exact arithmetic of ℚ(√2, √3, √5) (python-flint; comparisons by intervals with proved error bounds);")
rep("all twelve stations are invariant under the 120 symmetries of I (checked exactly).",
    "every station is invariant under the 60 rotations of I (checked exactly; all but the chiral Dancing Sun under all 120 symmetries), which act transitively on the faces of I.")
rep("all eleven nestings of the cycle hold;", "all thirteen nestings of the cycle hold;")
# Table 5
W = json.load(open('~/k-research/studies/2026-12-12-fourteen-station-audit/data/gnomon14x.json'))['nonempty']
nice = {'1 + 1/2√5': 'φ³/2', '1/2 + 1/2√5': 'φ', '1 + 1√5': '2φ = 1 + √5', '2/3 + 1/3√5': 'φ³/3', '4/3 + 2/3√5': '2φ³/3', '31/19 + 14/19√5': '(31 + 14√5)/19',
        '11/6 + 5/6√5': 'φ⁵/3', '11/18 + 5/18√5': 'φ⁵/9', '11/9 + 5/9√5': '2φ⁵/9', '3/2 − 1/6√5': '(9 − √5)/6', '2': '2'}
golden = {'φ³/2', 'φ', '2φ = 1 + √5', 'φ³/3', '2φ³/3', 'φ⁵/3', 'φ⁵/9', '2φ⁵/9', '2'}
dsn = {1.41202: 'φ³/3', 2.82404: '2φ³/3', 1.28115: '(9√5 − 15)/4'}
def nm(x): return {'KS': 'Keystone', 'DS': 'Dancing Sun'}.get(x, x)
rows = []
for r in W:
    lo = r['lo']
    if r['X'] == 'DS' or 'DS' in r['gap'].split(' → ')[0] + r['gap'].split(' → ')[1]:
        key = min(dsn, key=lambda v: abs(v - r['lo_f'])); val = dsn[key]
    else: val = nice[lo]
    a, b = r['gap'].split(' → ')
    gap = f'{nm(a.replace("·φ³", ""))}{"·φ³" if "·φ³" in a else ""} and {nm(b.replace("·φ³", ""))}{"·φ³" if "·φ³" in b else ""}'
    v = f'<b>{val}</b>' if val in golden else val
    rows.append(f'<tr><td>{nm(r["X"])}</td><td>{gap}</td><td class="n">{v}</td><td class="n">{r["lo_f"]:.4f}</td><td class="n">{r["steps"]}</td></tr>')
i = s.index('<table><tr><th>X</th><th>s·X fits between</th>'); j = s.index('</table>', i)
s = s[:i] + '<table><tr><th>X</th><th>s·X fits between</th><th>Scale s (exact)</th><th>≈</th><th>Steps X → s·X</th></tr>\n' + '\n'.join(rows) + s[j:]
i = s.index('<b>Table 5.</b> The 23 windows of Proposition 1'); j = s.index('</p>', i)
s = s[:i] + ('<b>Table 5.</b> The 24 windows of Proposition 1 with the fourteen stations [S5, scripts/gnomon14x.py; data/gnomon14x.json]: '
             'the scales s, 1 &lt; s &lt; φ³, at which s·X lies between two consecutive stations of the endless cycle (containment allowing contact); '
             'every one is a single scale at which s·X touches both neighbours. Bold: golden scales. The Dancing Sun windows are exact in ℚ(√2, √3, √5) '
             'and lie in ℚ(√5). Version 3 (twelve stations) had 23 windows, eleven of them single points, including the one-step thin shells over D′ and OG.') + s[j:]
rep("with the twelve stations as they are, only the whole turn is a gnomon; with the same solids at other scales, gnomons of every length from one step up appear. The thin shells of (i) are trivial; the single scales of (ii), where a solid of the cycle fits exactly between two others, are not.",
    "with the fourteen stations as they are, only the whole turn is a gnomon; with the same solids at other scales, gnomons appear from two steps up, each at a single scale where a solid of the cycle fits exactly between two others.")
rep("and four of its eleven steps add a clean golden amount.", "and four of its thirteen steps add a clean golden amount.")
rep("(iv) of the 66 ratios V<sub>j</sub>/V<sub>i</sub> (i &lt; j) exactly ten are of the form q·φ<sup>k</sup> with q rational and k an integer, all among I, Cleo star, RT, M and I·φ³;",
    "(iv) of the 91 ratios V<sub>j</sub>/V<sub>i</sub> (i &lt; j) exactly fifteen are of the form q·φ<sup>k</sup> with q rational and k an integer, all among I, Cleo star, Dancing Sun, RT, M and I·φ³ (the Dancing Sun is (9/2)φ³·I);")
rep("(v) of the eleven added volumes exactly four are of the form q·φ<sup>k</sup>·I, those of steps 1, 6, 7 and 11:",
    "(v) of the thirteen added volumes exactly four are of the form q·φ<sup>k</sup>·I, those of steps 1, 8, 9 and 13:")
rep('<tr><td>D′ → ID</td><td class="n">353/72 + (791/360)√5</td><td class="n">9.8159</td><td>—</td><td class="n">3.2265</td></tr>',
    '<tr><td>D′ → Keystone</td><td class="n">65/72 + (431/360)√5</td><td class="n">3.5798</td><td>—</td><td class="n">1.8120</td></tr>\n'
    '<tr><td>Keystone → ID</td><td class="n">4 + √5</td><td class="n">6.2361</td><td>—</td><td class="n">1.7806</td></tr>')
rep('<tr><td>OG → rTI</td><td class="n">2187/152 − (2129/760)√5</td><td class="n">8.1242</td><td>—</td><td class="n">1.4798</td></tr>',
    '<tr><td>OG → Dancing Sun</td><td class="n">39/76 + (55/76)√5</td><td class="n">2.1314</td><td>—</td><td class="n">1.1259</td></tr>\n'
    '<tr><td>Dancing Sun → rTI</td><td class="n">111/8 − (141/40)√5</td><td class="n">5.9929</td><td>—</td><td class="n">1.3144</td></tr>')
rep("<b>Table 3.</b> What each step adds, by volume. The ten neat ratios of Corollary A (iv): Cleo star/I = 2, RT/I = 81/φ², M/I = φ⁸, I·φ³/I = φ⁹, RT/Cleo star = (81/2)/φ², M/Cleo star = φ⁸/2, I·φ³/Cleo star = φ⁹/2, M/RT = φ¹⁰/81, I·φ³/RT = φ¹¹/81, I·φ³/M = φ.",
    "<b>Table 3.</b> What each step adds, by volume. The fifteen neat ratios of Corollary A (iv): Cleo star/I = 2, Dancing Sun/I = (9/2)φ³, RT/I = 81/φ², M/I = φ⁸, I·φ³/I = φ⁹, Dancing Sun/Cleo star = (9/4)φ³, RT/Cleo star = (81/2)/φ², M/Cleo star = φ⁸/2, I·φ³/Cleo star = φ⁹/2, RT/Dancing Sun = 18φ⁻⁵, M/Dancing Sun = (2/9)φ⁵, I·φ³/Dancing Sun = (2/9)φ⁶, M/RT = φ¹⁰/81, I·φ³/RT = φ¹¹/81, I·φ³/M = φ.")
rep("The cycle's own solids at other scales do give shorter gnomons, down to a single step, and at eleven exact scales a solid of the cycle fits exactly between two others (Proposition 1);",
    "The cycle's own solids at other scales do give shorter gnomons, down to two steps, each at a single exact scale where a solid of the cycle fits exactly between two others (Proposition 1);")
rep("<li>Shorter gnomons from the cycle's own solids at other scales, down to one step, with eleven exact scales that touch both neighbours (Proposition 1, Table 5).</li>",
    "<li>Shorter gnomons from the cycle's own solids at other scales, down to two steps, each at a single exact scale that touches both neighbours (Proposition 1, Table 5).</li>\n<li>The fourteen-station cycle: Theorem A with the Keystone and the Dancing Sun, the new step pieces G3′, G3″, G5′, G5″, and the Dancing Sun at (9/2)φ³·I (Version 4).</li>")
rep("Inputs reused unchanged: stations-exact.json of [S3].<br>",
    "Inputs reused unchanged: stations-exact.json of [S3].<br>\n[S5] Fourteen-station audit, studies/2026-12-12-fourteen-station-audit (audit14.py similarity and contacts; gnomon14x.py Proposition 1; ds_exact2.py and q235.py the Dancing Sun exactly in ℚ(√2, √3, √5) with python-flint; pieces14.py the new step pieces; frust_ks.py, dehn_ks.py; v4_numbers.py the volumes and golden ratios).<br>")
# Table 4: new step rows and renumbering
t4 = s[s.index('<table><tr><th>Step</th><th>What the step adds'):]
t4 = t4[:t4.index('</table>')]
new = t4
new = new.replace('<tr><td>3 · D′ → ID</td>', 'XX3')
k = new.index('XX3'); e = new.index('</tr>', k) + 5
new = new[:k] + ('<tr><td>3 · D′ → Keystone</td><td><b>Julia G3′</b>, 12 over D′\'s pentagons: 15 corners, 5 triangles and 7 pentagons</td><td class="n">1</td><td class="n">65/72 + (431/360)√5</td></tr>\n'
                 '<tr><td>4 · Keystone → ID</td><td><b>Julia G3″</b>, 20 over the Keystone\'s hexagons: 9 corners, 4 triangles, 3 quadrilaterals and 1 hexagon (the Keystone\'s pentagons lie in ID\'s faces and get no piece)</td><td class="n">1</td><td class="n">4 + √5</td></tr>') + new[e:]
k = new.index('<tr><td>5 · OG → rTI</td>'); e = new.index('</tr>', k) + 5
new = new[:k] + ('<tr><td>6 · OG → Dancing Sun</td><td><b>Julia G5′q</b>, 60 over OG\'s quadrilaterals: 10 corners, 2 triangles, 4 quadrilaterals and 2 pentagons; <b>Julia G5′h</b>, 20 over OG\'s hexagons: 22 corners, 3 triangles, 3 quadrilaterals, 9 pentagons and 1 hexagon; one hand only (the Dancing Sun is chiral)</td><td class="n">1</td><td class="n">39/76 + (55/76)√5</td></tr>\n'
                 '<tr><td>7 · Dancing Sun → rTI</td><td><b>Julia G5″p</b>, 30 over the Dancing Sun\'s parallelograms: 11 corners, 4 triangles, 1 quadrilateral and 4 pentagons; <b>Julia G5″q</b>, 60 over its other quadrilaterals: 14 corners, 3 triangles, 2 quadrilaterals, 3 pentagons and 2 hexagons</td><td class="n">1</td><td class="n">111/8 − (141/40)√5</td></tr>') + new[e:]
for a, b in (('<tr><td>4 · ID → OG</td>', '<tr><td>5 · ID → OG</td>'), ('<tr><td>6 · rTI → TI</td>', '<tr><td>8 · rTI → TI</td>'), ('<tr><td>7 · TI → H</td>', '<tr><td>9 · TI → H</td>'),
             ('<tr><td>8 · H → jtI</td>', '<tr><td>10 · H → jtI</td>'), ('<tr><td>9 · jtI → RT</td>', '<tr><td>11 · jtI → RT</td>'), ('<tr><td>10 · RT → M</td>', '<tr><td>12 · RT → M</td>'),
             ('<tr><td>11 · M → I·φ³</td>', '<tr><td>13 · M → I·φ³</td>')):
    assert new.count(a) == 1, a; new = new.replace(a, b)
s = s.replace(t4, new)
i = s.index('<b>Table 4.</b> What each step of one turn adds [S3]:'); j = s.index('</p>', i)
cap = s[i:j]
cap2 = cap.replace('the Julias G1–G10 and the Pimentels G11', 'the Julias G1–G10 (with G3′, G3″, G5′, G5″ for the split steps, Version 4 [S5]) and the Pimentels G11')
cap2 = re.sub(r'Step 12, the first step of the next turn, is step 1 scale', 'Step 14, the first step of the next turn, is step 1 scale', cap2)
cap2 += ' Version 3\'s Julia G3 (over D′\'s pentagons, bounded by ID) and Julias G5a, G5b (over OG\'s faces, bounded by rTI) belong to the twelve-station steps that the Keystone and the Dancing Sun split.'
s = s.replace(cap, cap2)
open(P, 'w').write(s)
print('patched', len(s))
