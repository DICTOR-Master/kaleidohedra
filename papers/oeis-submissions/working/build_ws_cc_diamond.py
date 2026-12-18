import html
E=html.escape
models={a:open(a+'.txt').read().strip() for a in ['A005901','A008253','A008264']}
F=[('name','Name',True,'A one-line title.',['Coordination sequence for the Voronoi cells of the diamond structure, two cells being adjacent when they share a face.','Number of Voronoi cells of the diamond structure reached from a given cell in n steps across shared faces.'],''),
('data','Data',True,'n = 0..41, 257 characters with ", " (limit about 260).',['1,16,66,156,286,456,666,916,1206,1536,1906,2316,2766,3256,3786,4356,4966,5616,6306,7036,7806,8616,9466,10356,11286,12256,13266,14316,15406,16536,17706,18916,20166,21456,22786,24156,25566,27016,28506,30036,31606,33216'],''),
('offset','Offset',True,'The index of the first term, then the position of the first term > 1.',['0,2'],''),
('comments','Comments',False,'Yours to write (OEIS policy). The facts to choose from are below; the model entries at the end show the style.',[],'For you to write in your own words (OEIS policy: no AI-written comment text). Facts, each checked: (1) The Voronoi cell of an atom of diamond (the region nearer to it than to any other atom) is a 16-faced solid, the triakis truncated tetrahedron: 4 hexagons facing its 4 bonded atoms and 12 triangles facing its 12 next-nearest atoms. (2) These cells fill space; a(n) is the number of cells first reached after n steps from a cell to a neighbour across a shared face. Equivalently: the atoms of diamond joined to their first and second neighbours. (3) The bonds alone give A008253 (1, 4, 12, 24, ...). (4) For lonsdaleite the same count begins 1, 11, 41, 95, 173 (not in the OEIS, possible later entry). (5) Atoms of different stackings that have the same bond counts get different cell counts: the three atoms that share A403005 (the hexagonal atoms of 4H, the middle cubic atoms of 8H, and one more) begin 1, 13, 51, ...; 1, 16, 63, 142, 263, ...; 1, 16, 63, 142, 254, .... (6) Conway and Sloane (1997, section 5) asked for the coordination sequences of such Voronoi graphs. (7) Terms checked three ways: exact Voronoi cells to n = 10, the cell-contact rule of the paper (Theorem 4, proved in Lean) to n = 200, and the program below to n = 30.'),
('references','References',False,'None needed: the works are links.',[],''),
('links','Links',False,'Added when the rule paper has its DICTO DOI (it states the cell-contact rule that gives these terms). Until then leave empty.',[],'Planned line, in the form of your other entries: DICTO, <a href="https://doi.org/10.5281/zenodo.???">The Hagg Sum: A Counting Rule for ...</a>, Zenodo (2026). Conway and Sloane 1997 may also go in (they ask for these sequences, section 5).'),
('formula','Formula',False,'Empirical: agrees with the rule to n = 200, not proved in a paper. Choose one, or both on two lines.',['Empirical: a(n) = 20*n^2 - 10*n + 6 for n >= 1.','Empirical g.f.: (1 + 13*x + 21*x^2 + 5*x^3)/(1 - x)^3.'],''),
('example','Example',False,'Optional; one simple case.',['a(1) = 16: the Voronoi cell of an atom of diamond has 16 faces, 4 hexagons shared with the cells of its 4 bonded neighbours and 12 triangles shared with those of its 12 next-nearest neighbours.','a(1) = 4 + 12 = 16: the 4 bonded atoms (across the hexagonal faces of the cell) and the 12 next-nearest atoms (across the triangular faces).'],''),
('program','Program',False,'Prints the Data. Read the line-by-line note before submitting (OEIS policy: you must understand the program).',['(Python)\ndef cellcontacts(N):\n    fcc = [(a, b, 0) for a in (2, -2) for b in (2, -2)]\n    fcc = list({p for (a, b, c) in fcc for p in ((a, b, c), (a, c, b), (c, a, b))})\n    bonds = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]\n    def nbrs(p):\n        s = 1 if p[0] % 2 == 0 else -1\n        return [tuple(p[i] + v[i] for i in range(3)) for v in fcc] + [tuple(p[i] + s * v[i] for i in range(3)) for v in bonds]\n    seen = {(0, 0, 0)}; shell = [(0, 0, 0)]; out = [1]\n    for _ in range(N):\n        new = []\n        for p in shell:\n            for q in nbrs(p):\n                if q not in seen: seen.add(q); new.append(q)\n        shell = new; out.append(len(new))\n    return out\nprint(cellcontacts(41))'],'Line by line: the atoms of diamond are taken as integer points (x, y, z); fcc lists the 12 moves (+-2, +-2, 0) in every order, which reach the 12 next-nearest atoms (across the 12 triangular faces of the cell); bonds lists the 4 moves to the bonded atoms (across the 4 hexagons), taken with + from atoms with even coordinates and with - from atoms with odd ones; then the cells are visited shell by shell (breadth-first) and out[n] is the number of new cells in shell n. Printed output = the Data above (checked 18 Dec: program = rule to n = 30).'),
('xref','Crossrefs',False,'Choose one.',['Cf. A005901, A008253, A008264.','Cf. A008253 (the same atoms joined by bonds only), A005901, A008264.'],''),
('keyword','Keywords',True,'Required.',['nonn,easy','nonn'],'')]
o=[]
o.append('''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>OEIS Worksheet: PILOT diamond cell contacts</title>
<meta name="claude:search" content="A copy-and-paste worksheet for one proposed OEIS sequence, the face-contact counts of the Voronoi cells of the diamond structure. Each field of the OEIS submission form has ready texts with Copy buttons and a box to write in; model entries are shown at the end. Single-column form, plain and quiet.">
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
''')
o.append('''<main>
<header style="display:flex;flex-direction:column;gap:8px">
<h1>OEIS worksheet (PILOT): Coordination sequence for the Voronoi cells of the diamond structure</h1>
<p class="status">PILOT, 18 December 2026; not for submitting yet. Terms checked three independent ways (exact Voronoi cells to n = 10; the cell-contact rule to n = 200; the program below to n = 30); closed form and g.f. checked to n = 200 against the rule; OEIS searched 18 Dec 2026 for the terms: not found. No A-number yet.</p>
<p><b>Before submitting:</b> the rule paper is released with its DOI (for the Links line); a place is free among your 3 open submissions; the OEIS is searched again for the terms.</p>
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
notes={'A005901':'f.c.c.: its Voronoi cells (rhombic dodecahedra) sharing faces give the f.c.c. net itself; how a closed form and g.f. are given.','A008253':'diamond counted by bonds only: the same atoms, the other way of joining them.','A008264':'lonsdaleite: how a coordination sequence of a stacking is named and cross-referenced.'}
for a in ['A005901','A008253','A008264']:
    o.append(f'<details><summary>{a}: {E(notes[a])}</summary><pre style="margin-top:8px">{E(models[a])}</pre><p><a href="https://oeis.org/{a}" target="_blank" rel="noopener">Open {a} on the OEIS</a></p></details>')
o.append('''</main>
<script>
function flash(b,t){var o=b.id==='all'?'Copy my entry':'Copy';b.textContent=t;b.classList.add('ok');setTimeout(function(){b.textContent=o;b.classList.remove('ok')},1500)}
function copy(text,b,sel){try{navigator.clipboard.writeText(text).then(function(){flash(b,'Copied')},function(){sel&&sel();b.textContent='Selected'})}catch(e){sel&&sel();b.textContent='Selected'}}
document.querySelectorAll('button.cp').forEach(function(b){b.addEventListener('click',function(){var p=b.previousElementSibling;copy(p.innerText,b,function(){var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r)})})});
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('cc-dia-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('cc-dia-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>\n<script type="module">const h=self.claude?.hot,$=i=>document.getElementById(i),v=e=>/checkbox|radio/.test(e.type)?e.checked:e.value,was={},t={},L=new Promise(r=>addEventListener('DOMContentLoaded',r)).then(()=>document.querySelectorAll('input,textarea,select').forEach(e=>{if(/^[cr]|-o/.test(e.type)||!/[^a-z](file|select-m.*|pass(wd|words?|code|phrase|port)?|pwd|[a-z]*(secret|token)|(api|private)[\\W_]*keys?|cc(n.*)?|(credit|debit)?card(n.*)?|cv[vc]|security[\\W_]*(code|num.*)|ssn|iban|pin(code)?|t?otp|(account|routing)[\\W_]*n(um(ber)?|o)|one-time)[^a-z]/i.test(['',e.type,e.id,e.name,e.autocomplete,e.ariaLabel,e.placeholder,e.labels?.[0]?.textContent,''].join().replace(/[A-Z]+/g,c=>' '+c)))was[e.id]=v(e)}));let n=0;for(const x of['keydown','pointerdown'])addEventListener(x,e=>e.isTrusted&&(n=0),true);addEventListener('input',e=>{t[e.target.id]=1;h?.snapshot(()=>({_:Object.keys(t).filter(i=>i in was&&$(i)).map(i=>[i,was[i],v($(i))]),n:n+1}))},true);h?.ready(async d=>{await L;if((n=d.n|0)<9)d._?.forEach(([i,a,b])=>{const e=$(i),c=e&&v(e);if(e&&was[i]===a&&c!==b)if(b===!!b)e.click();else if(e.value=b,e.value!==b)e.value=c;else for(const x of['input','change'])e.dispatchEvent(new Event(x,{bubbles:true}))})})</script></body></html>''')
open('PILOT-cc-diamond.html','w').write('\n'.join(o))
print('ok')
