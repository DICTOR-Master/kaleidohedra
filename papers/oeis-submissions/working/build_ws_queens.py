import html
E=html.escape
models={a:open(a+'.txt').read().strip() for a in ['A118785','A108997']}
# key, label, required?, what-it-is, paste options (each a complete text), background-only text
F=[
('name','Name',True,'A one-line title saying what the numbers count. Choose one (option 1 follows A118785, which names the solid and its Schläfli symbol).',[
 'Number of cells of the 600-cell (or {3,3,5}) in the n-th layer, the cells grouped by the height of their centers along the axis through a vertex.',
 'Number of vertices of the 120-cell (or {5,3,3}) in the n-th layer perpendicular to the axis through the center of a cell.'],
 'Both name the same 15 numbers: the corners of the 120-cell are exactly the centers of the cells of the 600-cell (its polar), so a layer of 600-cell cells is a layer of 120-cell corners. Proved in Lean: rq_corners and rq_corner_layers (library module Rec040).'),
('data','Data',True,'The 15 numbers, all of them (56 characters with spaces).',['20, 20, 30, 60, 60, 60, 20, 60, 20, 60, 60, 60, 30, 20, 20'],None),
('offset','Offset',True,'The first layer is numbered 1; the first number greater than 1 is the first one. Paste exactly.',['1,1'],None),
('comments','Comments',False,'Extra explanation. Choose, mix, or write your own.',[
 'The 600 cells of the 600-cell, grouped by the height of their centers along the axis through one vertex, form 15 layers; the first is the 20 cells at that vertex. The centers of the 600 cells are the 600 vertices of the 120-cell, so these are also the layers of the vertices of the 120-cell along the axis through the center of one cell.',
 'The sequence is a palindrome because the 600-cell is centrally symmetric. The sum of the terms is 600.'],
 'Facts checked: 15 distinct heights; counts as listed; first layer = the 20 cells round the vertex; palindrome (central symmetry); sum 600. The White Queen paper (#63) calls these the fifteen Cleo shells (Figure 3 and the paragraph after it). Option 1 follows the A403291 pattern (what the objects are, then what is counted); option 2 follows the A402191 second comment.'),
('references','References',False,'Leave EMPTY: both sources have links, so they go under Links only (rule 11).',[],'Coxeter, Regular Polytopes, may list sections of {3,3,5} and {5,3,3} with these numbers (his tables of sections). Not opened here, so not cited; add it only if you check the page.'),
('links','Links',False,'Web links to the sources; each states these 15 numbers. Both are DICTO papers; paste both lines.',[
 'DICTO, <a href="https://doi.org/10.5281/zenodo.23717292">The Red Queen 120-cell: Aristotle\'s five pyramids as the cores of the regular four-dimensional solids</a>, Zenodo (2026). See Section 2.\nDICTO, <a href="https://doi.org/10.5281/zenodo.23717227">The White Queen 600-cell: an Exact Atlas of the Slices and Shadows of the 600-cell, and its Fifteen Cleo Shells</a>, Zenodo (2026).'],
 'Checked: the White Queen PDF (version 3, 23717227) prints "15 shells of 20, 20, 30, 60, 60, 60, 20, 60, 20, 60, 60, 60, 30, 20 and 20 cells"; the Red Queen paper (version 2, 23717292) Section 2 "Layers and core" prints the same list as the 600 corners in fifteen layers.'),
('formula','Formula',False,'Leave EMPTY: a finite list has no formula.',[],None),
('example','Example',False,'One simple case. Choose one.',[
 'a(1) = 20: the 20 cells of the 600-cell that meet at the chosen vertex.',
 'a(1) = 20: the 20 vertices of one dodecahedral cell of the 120-cell, the cell whose center lies on the axis.'],None),
('program','Program',False,'Computer code that prints the Data line. Run and checked (it prints exactly the 15 numbers, in about 7 seconds). It builds the 120 vertices of the 600-cell, finds its 600 cells (four vertices pairwise one edge apart), and groups them by the height of their centers along the vertex (1,0,0,0).',['(Python)\n'+'from itertools import permutations, product, combinations\nfrom collections import Counter\nf = (1 + 5**0.5)/2\nV = {tuple(s*(i == j) for j in range(4)) for i in range(4) for s in (1, -1)}\nV |= set(product((0.5, -0.5), repeat=4))\nfor a, b, c in product((1, -1), repeat=3):\n    w = (a*f/2, b/2, c/(2*f), 0)\n    for p in permutations(range(4)):\n        if sum(p[i] > p[j] for i in range(4) for j in range(i+1, 4)) % 2 == 0:\n            V.add(tuple(w[k] for k in p))\nV = list(V)\ne = lambda u, v: abs(sum((x-y)**2 for x, y in zip(u, v)) - 1/f**2) < 1e-9\ncells = [c for c in combinations(range(120), 4) if all(e(V[i], V[j]) for i, j in combinations(c, 2))]\nh = Counter(round(sum(V[i][0] for i in c), 6) for c in cells)\nprint([h[k] for k in sorted(h, reverse=True)])'],None),
('xref','Crossrefs',False,'Related sequences. Paste exactly (each checked to exist: 600-cell and 120-cell coordination sequences, figurate numbers).',['Cf. A092182, A092183, A108997, A118785.'],None),
('keyword','Keywords',True,'Short tags: nonnegative, finite, the full list given. Paste exactly.',['nonn,fini,full'],None),
]
o=[]
o.append('''<title>Queens Layers Worksheet</title>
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
<h1>OEIS worksheet: the fifteen layers of the 600-cell's cells (the Red Queen's corners)</h1>
<p class="status">READY. The 15 numbers are proved in Lean (Rec040: rq_corner_layers) and recomputed independently by the program below; OEIS searched 20 Dec (by the terms): not found. Like for like (rule 14): a new sequence goes in when a sequence place is free.
<p>How to use it: the fields are in the same order as the OEIS submission form. Each field says what it is and whether it is <b>required</b> or <b>optional</b>. Under <b>Ready to paste</b> are complete texts: choose one and press Copy. The box at the bottom of each field is yours to write in. At the end, <b>Copy my entry</b> collects what you wrote.</p>
</header>
''')
for key,lab,req,what,opts,bg in F:
    o.append(f'<div class="card"><div class="top"><span class="lab">{E(lab)}</span><span class="tag {"r" if req else "o"}">{"required" if req else "optional"}</span></div><p class="what">{E(what)}</p>')
    if opts:
        o.append(f'<p class="sub">Ready to paste{" — choose one" if len(opts)>1 and key not in ("program",) else ""}</p>')
        for i,t in enumerate(opts):
            num=f'<span class="n">{i+1}</span>' if len(opts)>1 else ''
            o.append(f'<div class="opt">{num}<pre>{E(t)}</pre><button type="button" class="cp">Copy</button></div>')
    if bg:
        o.append(f'<p class="sub">Background for you (not for pasting)</p><p class="bg">{E(bg)}</p>')
    o.append(f'<textarea id="f-{key}" data-label="{E(lab)}" aria-label="Your {E(lab)}" placeholder="Your {E(lab.lower())} (paste or write here)"></textarea></div>')
o.append('<div class="card"><div class="top"><span class="lab">Your whole entry</span><button type="button" id="all">Copy my entry</button></div><p class="what">Copies every field you filled in, labelled, in form order. Paste it back to me and I check it field by field.</p></div>')
o.append('<h2>Model entries to look at</h2><p class="what">Existing entries of the same kind, in full as the OEIS shows them. The letters mean: %N name, %S data, %F formula, %H links, %o program, %Y crossrefs, %K keywords, %O offset.</p>')
notes={'A118785':'600-cell coordination sequence: a finite list, keywords nonn,fini,full; look at Name and Keywords.','A108997':'120-cell coordination sequence: same kind, with a Comment.'}
for a in ['A118785','A108997']:
    o.append(f'<details><summary>{a}: {E(notes[a])}</summary><pre style="margin-top:8px">{E(models[a])}</pre><p><a href="https://oeis.org/{a}" target="_blank" rel="noopener">Open {a} on the OEIS</a></p></details>')
o.append('''</main>
<script>
function flash(b,t){var o=b.id==='all'?'Copy my entry':'Copy';b.textContent=t;b.classList.add('ok');setTimeout(function(){b.textContent=o;b.classList.remove('ok')},1500)}
function copy(text,b,sel){try{navigator.clipboard.writeText(text).then(function(){flash(b,'Copied')},function(){sel&&sel();b.textContent='Selected'})}catch(e){sel&&sel();b.textContent='Selected'}}
document.querySelectorAll('button.cp').forEach(function(b){b.addEventListener('click',function(){var p=b.previousElementSibling;copy(p.innerText,b,function(){var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r)})})});
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('queens-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('queens-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>''')
open('queens-layers.html','w').write('\n'.join(o))
print('ok')
