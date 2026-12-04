import sys, html, collections
sys.path.insert(0, sys.argv[1])
from rows import STRANDS, S, C, D, N, U
out = sys.argv[2]

cnt = collections.Counter(r["v"] for _, _, rows in STRANDS for r in rows)
total = sum(cnt.values())
order = [S, C, D, N, U]
countline = " · ".join(f"{k} {cnt[k]}" for k in order) + f" · total {total}"

INTRO = ("What is known: most of DICTO's terms name objects that mathematicians already have, under other names "
 "(face fans, power diagrams, Jagodzinski's c/h words, the antipedal and pedal steps, spherical designs, Kleetopes, gnomons, "
 "excavated and segmentochoric polytopes, scutoids). What is new: the theorems DICTO's papers prove about these objects, and a "
 "smaller set of laws and constructions for which no standard counterpart was found in the sources checked (the Mirror Law, the "
 "Rule of Halves, the Swap Rule, the face-pyramid classifications, the golden and tight cycles, the core turn, the "
 "Hollow-straw transformation). The question answered: for each of DICTO's terms and named results, what is it called elsewhere, "
 "who introduced it, how far do the two coincide, and what exactly is DICTO's own. Each row was checked against a source; the "
 "check level is stated in the row.")

KEY = [
 (S, "the same object or law under another name"),
 (C, "the same object with a different emphasis, a special case, or a generalisation"),
 (D, "the nearest standard object found looks alike but is a different thing"),
 (N, "no standard counterpart found in the sources checked (this is not a claim that none exists)"),
 (U, "no source was checked for the identification; it is a guess and is marked as such"),
]

OVERLAPS = [
 "Reverse step P is Smarandache's face pedal polyhedron (2010, Problem 7.3), and the growth rule T is the antipedal step carried into space (#39, #80).",
 "The Resonus of the permutohedron is the resonance (all-subsets) arrangement of Shadrin, Shapiro and Vainshtein, Kamiya, Takemura and Terao, and Kühne (#120 Theorem 5).",
 "Tacitus in degree k is a spherical design of harmonic index k (Bannai, Okuda and Tagami); silent in all degrees up to t is a spherical t-design (Delsarte, Goethals and Seidel).",
 "The weight walk and the web of bonds are power diagrams and their weighted Delaunay duals (Aurenhammer) (#52).",
 "The balance law is, in substance, the symmetry h_S = h_S̄ of completely balanced spheres (Bayer and Billera 1985, p. 152), with the counting step of Stanley 1979, Proposition 3.6 (#104 Theorem 4, #108 Theorem 1).",
]
NEW = [
 "The face pyramids of the Platonic solids fill space exactly as {C}, {T, O} or {C, T, O} (#44 Main theorem), and face-to-face tilings by them reduce to tilings by whole solids (#77 Theorem 1).",
 "The Mirror Law: which faces of a Wythoff polytope lie on its mirrors, read off the Coxeter diagram (#107 Theorem 1).",
 "The Rule of Halves, the Swap Rule and the Hexagonality Law for the hole pieces of every close-packed stacking (#57, #61, #66).",
 "A fair die with given face directions exists exactly when Alexandrov's condition holds for equal curvatures, and is unique; exactly 149 Aequi in the main catalogue; Alexandrov's theorem machine-checked (#112 Theorems A and B, #121).",
 "Every tetrahedron cut at three corners by a third fills space, and the skins of the builds have the networks of the Goldberg cages (#126 Theorems 1, 7, 8), within Goldberg's 1978 class 7-XVI but not stated there.",
]

SOURCES_READ = [
 "P. Diaconis, J. B. Keller, Fair dice, Amer. Math. Monthly 96 (1989) 337–339 — read in full.",
 "E. Bannai, T. Okuda, M. Tagami, Spherical designs of harmonic index t, arXiv:1308.5101 — abstract and §1.",
 "E. Bannai, Spherical t-designs which are orbits of finite groups (1984) — Theorem A passage.",
 "A. Fel'shtyn, E. Troitsky, Twisted Burnside–Frobenius theory (2018) — Lemma 5.1, Theorem 4.3.",
 "W. A. Wythoff, A relation between the polytopes of the C600-family (1918) — pp. 966–967.",
 "M. Goldberg, On the space-filling heptahedra (1978) — the passage on 7-XVI.",
 "F. Smarandache, Nine solved and nine open problems in elementary geometry (2010) — Problem 7.",
 "C. Castellano, C. Manack, Linear triangle dynamics: the pedal map and beyond (2013) — §1.",
 "C.-A. Hsu et al., Topics on pedal polygons (2021) — abstract and §1.",
 "A. Daniilidis, C. Petitjean, A partial answer to the Demyanov–Ryabova conjecture (2017) — abstract and §1.",
 "J. H. Conway, C. Radin, L. Sadun, On angles whose squared trigonometric functions are rational (1999) — abstract and introduction.",
 "J. C. Lagarias, C. Zong, Mysteries in packing regular tetrahedra (2012) — the section on Aristotle.",
 "T. L. Heath, A History of Greek Mathematics, vol. 1 (1921) — pp. 78–79, the history of the term gnomon.",
 "M. Baake, A guide to mathematical quasicrystals (1999) — §4, the Fibonacci chain.",
 "M. Hart, T. C. Hansen, W. F. Kuhs, Markov description of stacking-disordered crystals (2021) — the passage on the Wyckoff–Jagodzinski notation.",
 "P. Gómez-Gálvez et al., Scutoids are a geometrical solution to three-dimensional packing of epithelia, Nat. Commun. 9 (2018) 2960 — abstract, introduction, the T1 passage.",
 "L. Kühne, The universality of the resonance arrangement and its Betti numbers, arXiv:2008.10553 — abstract.",
 "Wikipedia (reference-library copies, 2026): Excavated dodecahedron; Kleetope; Truncation (geometry); Dual polyhedron.",
]
SOURCES_RECORD = [
 "M. M. Bayer, L. J. Billera (1985) and R. P. Stanley (1979), read in full for study 2026-11-15-stanley-check; its record was read here.",
 "The prior-art and sources-checked sections of DICTO's papers #8, #17, #22, #34, #39, #40, #44, #48–#52, #54, #57, #61, #66, #69, #77–#81, #84, #87, #88, #90, #91, #96, #104, #107–#112, #114, #117–#121, #123, #124 and #126, read here; where a row relies on a source those sections record as opened, the row says so.",
 "The names audit of 17 November 2026, and the studies 2026-11-25-tacitus and 2026-11-25-plate-harmony.",
]
NOT_OPENED = ("Cited in the rows but not opened for this table: Ziegler, Lectures on Polytopes; McMullen 1970; Aurenhammer 1987; "
 "Jagodzinski 1949; Wenninger, Polyhedron Models; Grünbaum 2009 catalogue; Choyke et al. 1964; Cheng, Needs and Heine 1988; "
 "Berthé 1996; Debye 1915; Bader 1990; Milnor 1963; Kaul and Rossignac; Ogawa 1985; Dyskin et al. 2003; Adiprasito and Ziegler 2015; "
 "Koca et al. 2015 (held in the library, cited in #48 and #51).")

NAMES = ("Shape names are not repeated here. The names audit of 17 November 2026 found, among 253 names, 13 DICTO names for shapes with "
 "a standard name (for example White Queen = the 600-cell, Red Queen = the 120-cell, Delilah = the regular octahedron, Cleo-Icos = "
 "the icosahedron's face pyramid and Mackay's unit tetrahedron, CLEO and AXE = Mosseri–Sadoc tiles, Goliath = the hull of Jessen's "
 "icosahedron, Unborn = Koca et al.'s pseudoicosahedron, Dogstar = Hart's dodecahedron stellation 8); about twenty more name one "
 "member of a known family (chamfered cube, Kleetopes, non-uniform truncations, permutohedra); the rest are DICTO's own shapes, pieces, "
 "compounds and laws. The audit is in papers/names-audit.md.")

# ---------- README.md ----------
md = []
md.append("# Rosetta: DICTO's terms and the standard language\n")
md.append("DICTO · study 2026-12-05-rosetta · 5 December 2026\n")
md.append("> **Status box.** Study note for DICTO's reading; not published. Every identification below was checked against a source at the level stated in its row. "
          "Two items to carry to the papers' next versions: the balance-law credit to Bayer–Billera 1985 and Stanley 1979 (Proposition 3.6) is not yet in #104 or #108; "
          "the Concordance entry for the balance law still says 'the symmetry of a-balanced spheres (Stanley 1979)', which study 2026-11-15-stanley-check corrected (Stanley 1979 does not state the symmetry).\n")
md.append(INTRO + "\n")
md.append(f"**Counts.** {countline}.\n")
md.append("**Verdicts.** " + "; ".join(f"{k}: {v}" for k, v in KEY) + ".\n")
md.append("## Five clearest overlaps\n")
md += [f"{i}. {x}" for i, x in enumerate(OVERLAPS, 1)]
md.append("\n## Five clearest new items\n")
md += [f"{i}. {x}" for i, x in enumerate(NEW, 1)]
md.append("\n## Shape names\n\n" + NAMES + "\n")
def mdcell(s): return s.replace("|", "\\|")
for code, title, rows in STRANDS:
    md.append(f"\n## {code}. {title}\n")
    md.append("| Term | DICTO's definition (paper) | Standard term (who, when) | Source checked (level) | Verdict | New in DICTO's work (paper) |")
    md.append("|---|---|---|---|---|---|")
    for r in rows:
        md.append("| **" + " | ".join(mdcell(x) for x in [r['t'] + "**", r['d'], r['s'], r['c'], r['v'], r['n']]) + " |")
md.append("\n## Sources checked\n\nRead for this table:\n")
md += ["- " + x for x in SOURCES_READ]
md.append("\nRead through existing records:\n")
md += ["- " + x for x in SOURCES_RECORD]
md.append("\n" + NOT_OPENED + "\n")
md.append("\nwith Claude (Anthropic).\n")
open(out + "/README.md", "w").write("\n".join(md))

# ---------- paper.html ----------
e = lambda s: html.escape(s, quote=False)
vclass = {S: "same", C: "close", D: "diff", N: "none", U: "unch"}
h = []
h.append("""<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Rosetta: DICTO's terms and the standard language</title>
<style>
@page { size: A4; }
body { font-family: "Charter", "Georgia", serif; font-size: 9.6pt; line-height: 1.38; color: #1d1d1d; background: #fff; margin: 0; }
.logo { float: right; width: 26mm; margin: 0 0 4mm 6mm; }
h1 { font-size: 19pt; margin: 0 0 2mm; font-weight: 600; }
.sub { font-size: 11pt; color: #444; margin: 0 0 3mm; }
.meta { font-size: 8.6pt; color: #555; margin-bottom: 3mm; }
.status { border: 1.5px solid #b3261e; color: #6b1510; background: #fdf3f2; padding: 2.5mm 3.5mm; font-size: 8.6pt; margin: 0 0 4mm; }
h2 { font-size: 12.5pt; margin: 6mm 0 2mm; font-weight: 600; break-after: avoid; }
p { margin: 0 0 2.5mm; }
ol { margin: 0 0 2.5mm 5mm; padding-left: 4mm; } li { margin-bottom: 1mm; }
table { width: 100%; border-collapse: collapse; font-size: 7.9pt; line-height: 1.3; margin-bottom: 3mm; }
th { text-align: left; background: #ececec; border-bottom: 1.2px solid #888; padding: 1.4mm 1.6mm; font-weight: 600; }
td { vertical-align: top; border-bottom: 0.6px solid #ccc; padding: 1.4mm 1.6mm; }
tr { break-inside: avoid; }
td.term { font-weight: 600; width: 10%; } td.def { width: 19%; } td.std { width: 19%; } td.src { width: 17%; } td.v { width: 7%; font-weight: 600; font-size: 7.4pt; } td.new { width: 28%; }
.same { color: #1f5f2a; } .close { color: #2a4f86; } .diff { color: #8a4b00; } .none { color: #5b2d82; } .unch { color: #8a1c1c; }
.key td { border: none; padding: 0.6mm 1.6mm; font-size: 8.4pt; }
.small { font-size: 8.4pt; } ul.src { font-size: 8.2pt; margin: 0 0 2mm 4mm; padding-left: 4mm; }
.credit { margin-top: 6mm; font-size: 9pt; }
</style></head><body>
<img class="logo" src="dicto-logo.png" alt="DICTO mark">
<h1>Rosetta: DICTO's terms and the standard language</h1>
<p class="sub">Each of DICTO's terms and named results beside the standard term, its source, the overlap, and what is new</p>
<p class="meta">DICTO (artist, Osaka, Japan) · dictospheres.com · Study note · 5 December 2026 · study 2026-12-05-rosetta</p>
""")
h.append('<div class="status"><b>Status.</b> Study note for DICTO\'s reading; not published. Two items for the papers\' next versions: '
         'the balance-law credit to Bayer–Billera 1985 and Stanley 1979 (Proposition 3.6) is not yet in #104 or #108; and the Concordance entry for the balance law still credits '
         '"the symmetry of a-balanced spheres (Stanley 1979)", which the check of 15 November 2026 corrected: Stanley 1979 gives the counting step, not the symmetry.</div>')
h.append(f"<p>{e(INTRO)}</p>")
h.append(f"<p><b>Counts.</b> {e(countline)}.</p>")
h.append('<table class="key">' + "".join(f'<tr><td class="{vclass[k]}"><b>{e(k)}</b></td><td>{e(v)}</td></tr>' for k, v in KEY) + "</table>")
h.append("<h2>Five clearest overlaps</h2><ol>" + "".join(f"<li>{e(x)}</li>" for x in OVERLAPS) + "</ol>")
h.append("<h2>Five clearest new items</h2><ol>" + "".join(f"<li>{e(x)}</li>" for x in NEW) + "</ol>")
h.append(f"<h2>Shape names</h2><p class=\"small\">{e(NAMES).replace('papers/names-audit.md', 'the names audit')}</p>")
for code, title, rows in STRANDS:
    h.append(f"<h2>{code}. {e(title)}</h2>")
    h.append("<table><thead><tr><th>Term</th><th>DICTO's definition (paper)</th><th>Standard term (who, when)</th><th>Source checked (level)</th><th>Verdict</th><th>New in DICTO's work (paper)</th></tr></thead><tbody>")
    for r in rows:
        h.append(f'<tr><td class="term">{e(r["t"])}</td><td class="def">{e(r["d"])}</td><td class="std">{e(r["s"])}</td>'
                 f'<td class="src">{e(r["c"])}</td><td class="v {vclass[r["v"]]}">{e(r["v"])}</td><td class="new">{e(r["n"])}</td></tr>')
    h.append("</tbody></table>")
h.append("<h2>Sources checked</h2><p class=\"small\">Read for this table:</p><ul class=\"src\">" + "".join(f"<li>{e(x)}</li>" for x in SOURCES_READ) + "</ul>")
h.append("<p class=\"small\">Read through existing records:</p><ul class=\"src\">" + "".join(f"<li>{e(x)}</li>" for x in SOURCES_RECORD) + "</ul>")
h.append(f"<p class=\"small\">{e(NOT_OPENED)}</p>")
h.append("<h2>What this table gives</h2><ol><li>For 47 of DICTO's terms and named results, the standard term and its source, checked at a stated level.</li>"
         f"<li>A verdict for each: {e(countline)}.</li><li>For each, the exact result DICTO's papers prove, as the papers state it.</li></ol>")
h.append('<p class="credit">with Claude (Anthropic).</p></body></html>')
open(out + "/paper.html", "w").write("\n".join(h))
print(countline)
