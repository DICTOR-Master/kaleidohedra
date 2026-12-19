import html
E=html.escape
SEARCHES = 'terms: oeis.org/search?q=17,63,155,309,541,867,1303,1865&fmt=json -> no results\nfirst term dropped: oeis.org/search?q=63,155,309,541,867,1303,1865,2569&fmt=json -> no results\nsigns reversed: oeis.org/search?q=-17,-63,-155,-309,-541,-867,-1303,-1865&fmt=json -> no results\nshifted (a(-1) = 1 put in front): oeis.org/search?q=1,17,63,155,309,541,867,1303&fmt=json -> no results\nterms in reverse order: oeis.org/search?q=1865,1303,867,541,309,155,63,17&fmt=json -> no results\nper-piece polynomial (n+1)(n+2)(8n+21)/6: oeis.org/search?q=7,29,74,150,265,427,644,924&fmt=json -> no results\nper-piece, first term dropped: oeis.org/search?q=29,74,150,265,427,644,924,1275&fmt=json -> no results\nper-piece, shifted (0 in front): oeis.org/search?q=0,7,29,74,150,265,427,644&fmt=json -> no results\nfirst differences: oeis.org/search?q=46,92,154,232,326,436,562,704&fmt=json -> no results\nfirst differences / 2: oeis.org/search?q=23,46,77,116,163,218,281,352&fmt=json -> A033951 Write 1,2,... in a clockwise spiral; sequence gives numbers on positive x axis.'
DATA = '17, 63, 155, 309, 541, 867, 1303, 1865, 2569, 3431, 4467, 5693, 7125, 8779, 10671, 12817, 15233, 17935, 20939, 24261, 27917, 31923, 36295, 41049, 46201, 51767, 57763, 64205, 71109, 78491, 86367, 94753, 103665, 113119, 123131, 133717, 144893, 156675, 169079, 182121, 195817, 210183'
PROG = "def a(n):\n    # piece corners in cone coordinates (one third of the edges to the 3 corners of the solid as unit)\n    D = [(0,0,0), (2,0,0), (0,2,0), (0,0,2), (2,1,0), (2,0,1), (1,2,0), (0,2,1), (1,0,2), (0,1,2)]\n    S = set()\n    for k in range(4):  # the 4 cones; cone k spans the rays to the corners other than k\n        R = [r for r in range(4) if r != k]\n        for s in range(n+1):  # shell s: pieces moved by 2*(i, j, s-i-j)\n            for i in range(s+1):\n                for j in range(s-i+1):\n                    p = (2*i, 2*j, 2*(s-i-j))\n                    for d in D:  # a point = its nonzero coordinates on the rays to the corners\n                        S.add(frozenset((R[t], p[t]+d[t]) for t in range(3) if p[t]+d[t]))\n    return len(S)\nprint(', '.join(str(a(n)) for n in range(42)))"
# key, label, required?, what-it-is, paste options (each a complete text), background-only text
F=[
('name','Name',True,'A one-line title saying what the numbers count. Choose one: option 1 follows the A403005 pattern (what is counted, of what, then which part); option 2 follows A402191 ("Number of distinct ... that ..."); option 3 follows the first comment of A016061 ("Number of ZnS molecules in cluster of n layers ...").',[
 'Number of vertices of the pieces of the n-th figure of the DICTO Heptahedra of the tetrahedron (the 4 pieces of the body and the shells 1 to n).',
 'Number of distinct vertices of the 4*binomial(n+3,3) heptahedra that make up the body and the first n shells of the DICTO Heptahedra of the tetrahedron.',
 'Number of vertices in a cluster of n shells of heptahedra grown outward from the 4 heptahedra of a tetrahedron cut from its center.'],
 'What is counted: the corners of all the pieces of figure n (body = shell 0, plus shells 1..n), each point counted once however many pieces share it; corners inside the figure count too. The figure has 4*binomial(n+3,3) = 4*A000292(n+1) pieces. Option 2 states the piece count in the name; options 1 and 3 leave it to the Comments.'),
('data','Data',True,'The first 42 numbers, a(0) to a(41): 280 characters with ", " (the limit, rule of 1 Dec). Paste exactly.',[DATA],
 'Checked three ways, all equal: the proved closed form (n = 0..59); the corners counted from the exact coordinates of the pieces in the study (n = 0..40); the counting program in the Program field (n = 0..41).'),
('offset','Offset',True,'The first number is a(0) (the body alone); it is already greater than 1, so the second number is 1. Paste exactly.',['0,1'],None),
('comments','Comments',False,'Extra explanation. Choose, mix, or write your own; each option is one paragraph.',[
 'The DICTO Heptahedra: a solid is cut from its center O into tetrahedra, one for each face (here the 4 faces of the tetrahedron); in each tetrahedron the corner O is kept and the other three corners are cut off a third of the way along the edges from them, leaving a heptahedron with 10 vertices (3 triangles, 3 pentagons, 1 hexagon). A piece with cut corners X_1, X_2, X_3 gives three copies moved by (2/3)(X_i - O); applied to the 4 pieces of the body this gives shell 1, and applied to shell n, with the copies already present removed, shell n+1, which has 2*(n+2)*(n+3) pieces. a(n) is the number of distinct vertices of the pieces of the body and shells 1..n, including those inside the figure.',
 'The same count for a solid cut from its center into N triangular cones is N*(n+1)*(n+2)*(8*n+21)/12 + 2*n + 3: N = 8 for the octahedron (31, 121, 303, 609, ...), N = 20 for the icosahedron (73, 295, 747, 1509, ...), N = 24 for the cube and N = 60 for the dodecahedron, their faces cut at the center into triangles (87, 353, 895, 1809, ... and 213, 875, 2227, 4509, ...). The polynomial (n+1)*(n+2)*(8*n+21)/6 = 7, 29, 74, 150, 265, ... shared by all of them is (a(n) - 2*n - 3)/2 here.',
 'For n >= 1 the only vertices of shell n that are already vertices of the figure before it are the kept corners of its own pieces; the other 2*A033951(n+1) vertices of shell n are new.',
 'Counted as a cell complex (each long edge of a piece cut at the vertex of the shell below that lies at its middle, each pentagon cut along the triangle of the piece below that lies in it), the figure has Euler characteristic 1 - 2*A016061(n); the cuts do not change the numbers of vertices, edges or faces.'],
 'Facts checked against the data and the proof in the study: option 1, the construction is #126 Section 4 ("Pits, shells and windows": three moved copies by (2/3)(X_i - O), copies already present removed); 7 faces, 3 triangles, 3 pentagons, 1 hexagon (#126, Section 2 on the piece H(T)) and 10 vertices (the study); shell n has 2(n+1)(n+2) pieces (checked n = 0..40). Option 2, the general-N formula is proved for every fan of N triangular cones (study, Proof step 2); the four other lists are the study\'s counted terms. Option 3, proof step 2 (shell n repeats exactly the even points of coordinate sum 2n, the kept corners) and the R2 rule of the angle-sequence study; 2*A033951(n+1) = a(n) - a(n-1), checked n = 1..59. Option 4, proof step 6; chi = 1 - 2*A016061(n) equals the counted values n = 0..40 and a second decomposition without cuts (n = 0..8); it is about the figure, not about a(n) itself, so leave it out if you want only what bears on the count. Sources of wording: option 1 follows A403291 (what the objects are, then what is counted); option 2 follows A402231 ("The same numbers hold at ...") and A400949 (third comment); option 3 follows A402191 (second comment, how the count is made up); option 4 follows A016061 ("Number of ZnS molecules in cluster of n layers": a property of the figure). Your own idea (20 Dec 2026, "surely 3d heptahedral gnomons could give figures") needs no line here: the DICTO links carry it.'),
('references','References',False,'Leave EMPTY: both sources have links, so they go under Links only (rule 11).',[],None),
('links','Links',False,'Web links to the sources, in OEIS order (DICTO lines, then the Index line last). Choose one set and paste all its lines.',[
 'DICTO, <a href="https://doi.org/10.5281/zenodo.24830778">The DICTO Heptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space. One Piece for Each Solid, from the Platonic to the Archimedean Solids</a>, Zenodo (2026). See Section 4.\nDICTO, <a href="https://github.com/DICTOR-Master/kaleidohedra/blob/cc363d429878d187581b236506fb73cd1532795d/studies/2026-12-20-heptahedra-gnomon-figurate/README.md">Heptahedra gnomon figurate numbers: definitions, counts and proof</a>, study notes, GitHub (2026).\n<a href="/index/Rec#order_04">Index entries for linear recurrences with constant coefficients</a>, signature (4,-6,4,-1).',
 'DICTO, <a href="https://doi.org/10.5281/zenodo.24830778">The DICTO Heptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space. One Piece for Each Solid, from the Platonic to the Archimedean Solids</a>, Zenodo (2026). See Section 4.\n<a href="/index/Rec#order_04">Index entries for linear recurrences with constant coefficients</a>, signature (4,-6,4,-1).'],
 'Checked: 10.5281/zenodo.24830778 is #126 Version 4 (the latest; title as on Zenodo), and its Section 4 "Pits, shells and windows" states the growth rule used here. The counts and their proof are not in #126; they are in the study notes, at a fixed commit (link answers 200, opened 20 Dec). Set 1 follows A403003 (a DOI paper plus study notes on GitHub); set 2 gives the paper only, so the count itself then has no source in the entry. The Index line is the standard one for cubic polynomials (as in A016061 and A006566).'),
('formula','Formula',False,'Formulas, each proved (the closed form by the counting proof in the study; the others from it by algebra) and checked on the first 60 terms. Paste any or all, each on its own line.',[
 'a(n) = (n+1)*(n+2)*(8*n+21)/3 + 2*n + 3 = (8*n^3 + 45*n^2 + 85*n + 51)/3.',
 'G.f.: (17 - 5*x + 5*x^2 - x^3)/(1-x)^4.',
 'a(n) = 4*a(n-1) - 6*a(n-2) + 4*a(n-3) - a(n-4) for n >= 4, with a(0) = 17, a(1) = 63, a(2) = 155, a(3) = 309.',
 'E.g.f.: exp(x)*(51 + 138*x + 69*x^2 + 8*x^3)/3.',
 'a(n) = 16*A000292(n+1) - 2*A000217(n+1) + 2*n + 3.',
 'a(n) = 1 + 2*Sum_{k=1..n+1} A033951(k).'],
 'Wording follows: 1 and 4 A016061 ("a(n) = ...", "E.g.f.: exp(x)*..."); 2 A016061 ("G.f.: ..."); 3 A006566 (recurrence "with a(0)=..."); 5 A006566 ("a(n) = A000292(...)"); 6 A016061 ("Partial sums of ..."). The per-solid version is in Comments option 2. Checked by a short program (closed form, expanded cubic, g.f. series, recurrence, e.g.f., the A000292/A000217 and A033951 forms: all equal for n = 0..59); the g.f., e.g.f. and closed form also in PARI (42 terms).'),
('example','Example',False,'One or two simple cases. Choose one or both.',[
 'a(0) = 17: the 4 pieces of the body have 40 vertices in all; they share the center (in all 4 pieces), 4 points on the rays from the center to the corners of the tetrahedron (each in 3 pieces) and 12 points on the 6 planes between neighboring pieces (each in 2 pieces): 1 + 4 + 12 = 17.',
 'a(1) = 63: shell 1 has 12 pieces and brings 46 new vertices to the 17 of the body.'],
 'Checked: n = 0 counts by place (center, rays, walls, inside) are 1, 4, 12, 0, and 4 + 3*4 + 2*12 = 40 = 4*10; shell 1 has 12 pieces and 46 new vertices (study terms). Option 1 follows A402191 ("a(4) = 15: ... and 3*4 + 12*2 = 36"); option 2 follows A400064 ("For n = 3, there are 12 closed walks: ...").'),
('program','Program',False,'Computer code that prints the terms. Choose one or more. Options 1 and 2 (PARI) were run: they give exactly the 42 numbers of the Data. Option 3 (Python) counts the vertices directly: it lists the 10 corners of every piece in the coordinates of its cone and counts distinct points (a point is known by its nonzero coordinates along the rays to the corners of the tetrahedron); it prints exactly the Data line, in about 10 seconds.',[
 '(PARI) a(n) = (n+1)*(n+2)*(8*n+21)/3 + 2*n + 3',
 '(PARI) Vec((17 - 5*x + 5*x^2 - x^3)/(1-x)^4 + O(x^42))',
 '(Python)\n'+PROG],
 'Option 1 follows A006566 ("(PARI) a(n)=..."); option 2 is the g.f. expanded (pattern of the CoefficientList line of A016061). The Python program does not use the formula, so it is an independent check of it.'),
('xref','Crossrefs',False,'Related sequences, each checked to exist with this name. Choose one.',[
 'Cf. A000217, A000292, A016061, A033951, A033954.',
 'Cf. A000217, A000292, A000330, A016061, A033951, A033954.'],
 'Names checked on the OEIS 20 Dec: A000217 triangular numbers; A000292 tetrahedral numbers; A000330 square pyramidal numbers; A016061 n*(n+1)*(4*n+5)/6; A033951 "Write 1,2,... in a clockwise spiral; ... positive x axis" (= 4*n^2 + 3*n + 1); A033954 second decagonal numbers n*(4*n+3). Uses here: A000217, A000292 (Formula 5; pieces 4*A000292(n+1)); A033951 (Formula 6, Comments 3; it is A033954 + 1); A016061 (Comments 4); A000330 only for another count of the same figure (inner faces 6*A000330(n+1)), so option 2 only if you keep a line that names it. Both options follow A016061 ("Cf. A000292, A000330, ...", numerical order).'),
('keyword','Keywords',True,'Short tags. Choose one.',['nonn,easy','nonn'],
 'Option 1 as A016061, A006566 and your A401429, A403005 (a closed formula makes it "easy"); option 2 as A402191.'),
('author','Author',True,'The OEIS form fills this from your login; it shows as in your approved entries (A400064, A400069), with the day of submission.',['_James Baker_, Dec 20 2026'],None),
]
TITLE='Gnomon Corners Worksheet'
H1='OEIS worksheet: the corners of the growing DICTO Heptahedra of the tetrahedron (17, 63, 155, 309, ...)'
STATUS='''<p class="status">READY TO CHOOSE; NOT SUBMITTED. OPEN ENTRIES: the records show A403319 still in review (OEIS today: "allocated"), and the Queens layers worksheet (20 Dec) waits for the next sequence place before this one. Whether the diagonal-simplex entry and the A403005 edit are still open is not recorded, so I cannot confirm that 3 are open; this one goes in only when a sequence place is free (rule 14).</p>
<p class="status">WHICH SEQUENCE. Asked for: the shared polynomial (n+1)(n+2)(8n+21)/6 = 7, 29, 74, 150, 265, ... It does not count anything definite on its own: in the proof the corners of a figure are counted by place (inside a cone, on a wall between two cones, on a ray, the center), and this polynomial is 2*(inside one cone) + 3*(on one wall) + (n+1): walls are halved and each ray is shared out as if it lay in 6 cones, so at n = 0 it gives 7, half of which (3.5) is not a number of corners. So this sheet is for one solid, the tetrahedron, where a(n) is a plain count: the corners of figure n. The shared polynomial goes in as a Comment (option 2), with the other four solids.</p>'''
CHECKS='''<details><summary>Checks done (background, not for pasting)</summary><div style="margin-top:8px;display:flex;flex-direction:column;gap:6px">
<p>Terms: closed form (proved in the study by counting, step 2) = the counts from exact coordinates in the study (n = 0..40) = the Python counting program (n = 0..41); all formulas equal on n = 0..59; PARI lines give the 42 Data terms.</p>
<p>OEIS searched 20 Dec 2026 (oeis.org/search?q=...&amp;fmt=json), each with 8 terms:</p>
<pre>'''+E(SEARCHES)+'''</pre>
<p>The one match is A033951 (4n^2 + 3n + 1, the spiral numbers), for half the first differences; it is cited in Formula 6. The study's own search (20 Dec, 122 queries) also found nothing for the figure corners of any of the five solids or for the shared polynomial.</p>
</div></details>'''
MODELS=['A016061','A006566']
NOTES={'A016061':'n(n+1)(4n+5)/6: a cubic with a comment about a crystal cluster of n layers; formulas, g.f., recurrence, e.g.f., Index line.','A006566':'Dodecahedral numbers: a figurate cubic; Formula and Program lines in short form.'}
PREFIX='gnomon-'
OUT='gnomon-corners.html'

models={a:open(a+'.txt').read().strip() for a in MODELS}
o=[]
o.append('''<!DOCTYPE html>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>'''+E(TITLE)+'''</title>
<meta name="claude:search" content="A worksheet for one new OEIS sequence: the corners of a growing figure of heptahedra built outward from a tetrahedron, 17, 63, 155, 309. Each submission field is listed in form order with numbered ready-to-paste options, a box to write in, and a button that copies the whole entry. Plain single-column form layout with model entries at the bottom.">
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;600&family=IBM+Plex+Mono:wght@400&display=swap">
<style>
/* Layout: one column in OEIS form order; each field: what it is, paste-ready choices, your box. */
:root{--bg:#f6f7f9;--panel:#fff;--fg:#1d232b;--muted:#5a6573;--line:#d9dee5;--accent:#2f5d8a;--code:#eef1f5;--ok:#2e7d4f;--req:#a3461f;--note:#fbf6e8;
--sans:"IBM Plex Sans",system-ui,-apple-system,"Segoe UI",sans-serif;--mono:"IBM Plex Mono",ui-monospace,Menlo,monospace}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){--bg:#13171c;--panel:#1b2128;--fg:#e4e8ee;--muted:#9aa5b2;--line:#2c343e;--accent:#8db7e0;--code:#222a33;--ok:#6cc08f;--req:#e59a74;--note:#2a2618;color-scheme:dark}}
:root[data-theme="dark"]{--bg:#13171c;--panel:#1b2128;--fg:#e4e8ee;--muted:#9aa5b2;--line:#2c343e;--accent:#8db7e0;--code:#222a33;--ok:#6cc08f;--req:#e59a74;--note:#2a2618;color-scheme:dark}
body{background:var(--bg);color:var(--fg);font:16px/1.55 var(--sans);padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px));padding-block:24px 48px}
main{max-width:760px;margin:0 auto;display:flex;flex-direction:column;gap:18px}
h1{font-size:1.5rem;margin:0;text-wrap:balance}h2{font-size:1.1rem;margin:10px 0 0;color:var(--accent)}p{margin:0}
.card{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:12px 14px;display:flex;flex-direction:column;gap:9px;min-width:0}
.top{display:flex;align-items:center;gap:10px;flex-wrap:wrap}.lab{font-weight:600;font-size:1.05rem}
.tag{font:600 .72rem var(--sans);letter-spacing:.06em;text-transform:uppercase;padding:2px 8px;border-radius:99px;border:1px solid}
.tag.r{color:var(--req);border-color:var(--req)}.tag.o{color:var(--muted);border-color:var(--line)}
.what{color:var(--muted)}
.sub{font:600 .78rem var(--sans);letter-spacing:.05em;text-transform:uppercase;color:var(--accent)}
.opt{display:flex;gap:8px;align-items:flex-start}
.n{font:600 .8rem var(--sans);color:var(--muted);padding-top:9px;min-width:1.4em}
pre{flex:1;min-width:0;margin:0;background:var(--code);border-radius:6px;padding:8px 10px;font:.86rem/1.5 var(--mono);white-space:pre-wrap;word-break:break-word}
.bg{background:var(--note);border-radius:6px;padding:8px 10px}
textarea{width:100%;box-sizing:border-box;min-height:3.4em;font:.9rem/1.5 var(--mono);color:var(--fg);background:var(--bg);border:1px dashed var(--line);border-radius:6px;padding:8px}
button{font:600 .8rem var(--sans);color:var(--accent);background:none;border:1px solid var(--accent);border-radius:6px;padding:4px 10px;cursor:pointer;white-space:nowrap}
button.ok{color:var(--ok);border-color:var(--ok)}button:focus-visible,textarea:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
details{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:10px 14px}summary{cursor:pointer;font-weight:600}
.status{border-left:3px solid var(--accent);padding-left:12px}
</style>
<main>
<header style="display:flex;flex-direction:column;gap:8px">
<h1>'''+E(H1)+'''</h1>
'''+STATUS+'''
<p>How to use it: the fields are in the same order as the OEIS submission form. Each field says what it is and whether it is <b>required</b> or <b>optional</b>. Under <b>Ready to paste</b> are complete texts: choose one and press Copy. The box at the bottom of each field is yours to write in. At the end, <b>Copy my entry</b> collects what you wrote.</p>
</header>
'''+CHECKS)
for key,lab,req,what,opts,bg in F:
    o.append(f'<div class="card"><div class="top"><span class="lab">{E(lab)}</span><span class="tag {"r" if req else "o"}">{"required" if req else "optional"}</span></div><p class="what">{E(what)}</p>')
    if opts:
        o.append(f'<p class="sub">Ready to paste{" — choose one" if len(opts)>1 and key not in ("program","formula","comments","example") else ""}</p>')
        for i,t in enumerate(opts):
            num=f'<span class="n">{i+1}</span>' if len(opts)>1 else ''
            o.append(f'<div class="opt">{num}<pre>{E(t)}</pre><button type="button" class="cp">Copy</button></div>')
    if bg:
        o.append(f'<p class="sub">Background for you (not for pasting)</p><p class="bg">{E(bg)}</p>')
    o.append(f'<textarea id="f-{key}" data-label="{E(lab)}" aria-label="Your {E(lab)}" placeholder="Your {E(lab.lower())} (paste or write here)"></textarea></div>')
o.append('<div class="card"><div class="top"><span class="lab">Your whole entry</span><button type="button" id="all">Copy my entry</button></div><p class="what">Copies every field you filled in, labelled, in form order. Paste it back to me and I check it field by field.</p></div>')
o.append('<h2>Model entries to look at</h2><p class="what">Existing entries of the same kind, in full as the OEIS shows them. The letters mean: %N name, %S data, %F formula, %H links, %o program, %Y crossrefs, %K keywords, %O offset.</p>')
notes=NOTES
for a in MODELS:
    o.append(f'<details><summary>{a}: {E(notes[a])}</summary><pre style="margin-top:8px">{E(models[a])}</pre><p><a href="https://oeis.org/{a}" target="_blank" rel="noopener">Open {a} on the OEIS</a></p></details>')
o.append('''</main>
<script>
function flash(b,t){var o=b.id==='all'?'Copy my entry':'Copy';b.textContent=t;b.classList.add('ok');setTimeout(function(){b.textContent=o;b.classList.remove('ok')},1500)}
function copy(text,b,sel){try{navigator.clipboard.writeText(text).then(function(){flash(b,'Copied')},function(){sel&&sel();b.textContent='Selected'})}catch(e){sel&&sel();b.textContent='Selected'}}
document.querySelectorAll('button.cp').forEach(function(b){b.addEventListener('click',function(){var p=b.previousElementSibling;copy(p.innerText,b,function(){var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r)})})});
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('gnomon-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('gnomon-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>''')
open(OUT,'w').write('\n'.join(o))
print('ok')
