import html
E=html.escape
models={a:open(a+'.txt').read().strip() for a in ['A008867','A007877','A403005']}
F=[('name','Name',True,'A one-line title. ASCII only on the OEIS (Hagg without the umlaut).',['Triangle read by rows: T(n,k) is the Hagg sum between bilayers k and n (0 <= k < n) of the 4H (ABAC) stacking of close-packed layers.','Triangle read by rows: T(n,k) = |S(n) - S(k)|, 0 <= k < n, where S(m) is the sum of the first m Hagg signs of the 4H (ABAC) stacking.'],''),
('data','Data',True,'Rows n = 1..12, 232 characters with ", ".',['1,0,1,1,2,1,0,1,0,1,1,0,1,2,1,0,1,0,1,0,1,1,2,1,0,1,2,1,0,1,0,1,0,1,0,1,1,0,1,2,1,0,1,2,1,0,1,0,1,0,1,0,1,0,1,1,2,1,0,1,2,1,0,1,2,1,0,1,0,1,0,1,0,1,0,1,0,1'],''),
('offset','Offset',True,'First row index, then the position of the first term > 1.',['1,5'],''),
('comments','Comments',False,'Yours to write (OEIS policy). The facts to choose from are below; the model entries at the end show the style.',[],"For you to write in your own words (OEIS policy). Facts, each checked: (1) Close-packed layers sit in three positions A, B, C; the 4H stacking repeats ABAC. Hagg's notation (1943) gives each step between neighbouring layers a sign: + if the positions go on A->B->C, - otherwise; 4H reads + - - + repeated. (2) The Hagg sum between two layers (your name, 2026) is the size of the sum of the signs between them; T(n,k) is the Hagg sum between bilayers k and n. (3) In the tetrahedral (diamond-type, SiC-type) network on this stacking, an atom's coordination sequence depends only on its Hagg sums to the other layers (the Hagg sum rule, your rule paper); the count in a far layer is A008867's truncated triangular number. (4) Read outward from one bilayer (k fixed, n = k+1, k+2, ...): the cubic bilayers (k even) give 1, 0, 1, 0, ...; the hexagonal ones (k odd) 1, 2, 1, 0, .... The middle cubic bilayers of 8H give the same 1, 2, 1, 0, ..., which is why their atoms and the 4H hexagonal atoms share the coordination sequence A403005. (5) Over all bilayers, the Hagg sums tell every stacking of period <= 12 apart (a stacking and its upside-down copy counted as one). Checked two ways (running sums of the signs; net cyclic steps read from the letters), n < 50; OEIS searched 18 Dec 2026: not found."),
('references','References',False,'Only works opened and checked. Hagg 1943 itself was not seen: cite the IUCr nomenclature report that presents his notation (read), as a link.',[],'Planned: the IUCr report (Bailey et al., Acta Cryst. A40 (1984), 499), link with its DOI once looked up and opened.'),
('links','Links',False,'Added when the rule paper has its DICTO DOI. Until then leave empty.',[],'Planned: DICTO, The Hagg Sum: A Counting Rule for ..., Zenodo (2026), DOI to come; and the IUCr report above.'),
('formula','Formula',False,'Proved: T is |S(n) - S(k)| by definition, and the signs repeat + - - +. Choose one, or both on two lines.',['T(n,k) = |S(n) - S(k)|, where S(m) = Sum_{j=0..m-1} e(j) and e(j) = 1, -1, -1, 1 for j == 0, 1, 2, 3 (mod 4).','T(n,k) = A000035(n-k) for even k and A007877(n-k) for odd k.'],''),
('example','Example',False,'Optional; the first rows as a triangle, or one case.',['Triangle begins:\n  1;\n  0, 1;\n  1, 2, 1;\n  0, 1, 0, 1;\n  1, 0, 1, 2, 1;\n  ...','T(3,1) = 2: between bilayers 1 and 3 the steps B->A and A->C both have sign -, and |(-1) + (-1)| = 2.'],''),
('program','Program',False,'Prints the Data. Read the line-by-line note before submitting (OEIS policy: you must understand the program).',['(Python)\ndef hagg(N):  # rows n = 1..N\n    s = [0]\n    for j in range(N): s.append(s[-1] + [1, -1, -1, 1][j % 4])\n    return [abs(s[n] - s[k]) for n in range(1, N + 1) for k in range(n)]\nprint(hagg(12))'],'Line by line: [1, -1, -1, 1] are the Hagg signs of the steps A->B, B->A, A->C, C->A of ABAC (+ when the letters go on A->B->C); s is their running sum, s[m] the sum of the first m signs; the Hagg sum between bilayers k and n is the size of the sum of the signs between them, abs(s[n] - s[k]); the last line lists the rows n = 1..12. Checked 18 Dec: prints exactly the Data.'),
('xref','Crossrefs',False,'Choose one.',['Cf. A000035, A007877, A008867, A403005, A403317.','Cf. A403005 (coordination sequence of the hexagonal atoms), A008867, A000035, A007877, A403317.'],''),
('keyword','Keywords',True,'Required.',['nonn,tabl,easy','nonn,tabl'],'')]
o=[]
o.append('''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>OEIS Worksheet: DRAFT Hagg sums of 4H</title>
<meta name="claude:search" content="A copy-and-paste worksheet for one proposed OEIS sequence, the triangle of Hagg sums between the layers of the 4H stacking. Each field of the OEIS submission form has ready texts with Copy buttons and a box to write in; model entries are shown at the end. Single-column form, plain and quiet.">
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
<h1>OEIS worksheet (DRAFT, held): Hagg sums between the bilayers of the 4H (ABAC) stacking</h1>
<p class="status">DRAFT, 18 December 2026; held until the rule paper is released (DICTO, "1 c"). Data computed two independent ways, n &lt; 50; formula and program checked to print the Data; OEIS searched 18 Dec 2026: not found. No A-number yet.</p>
<p><b>Before submitting:</b> the rule paper has its DOI (Links); a place is free among your 3 open submissions; the OEIS is searched again; the IUCr report's DOI is looked up and opened.</p>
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
o.append('''<h2>Counts beside the Hagg sums (for you, not for pasting)</h2><p class="what">The count is the number of atoms at each distance; it always grows. The Hagg sums are small numbers made from the + and - signs. The rule links them: count = cubic diamond's count + extra, and the extra is worked out from the Hagg sums alone. Below, for the two kinds of atom of 4H, every row checks (exact check ws_4h_side_by_side.py, n up to 60, FINAL ok).</p>
<div class="card"><p class="sub">4H, hexagonal atom (its count is A403005)</p><p class="bg">Hagg sums going up, crossing by crossing: 1, 2, 1, 0, 1, 2, 1, 0, ...; going down the same.</p>
<pre>n    count   cubic diamond   extra
0      1        1             0
1      4        4             0
2     12       12             0
3     24       24             0
4     42       42             0
5     66       64             2
6     96       92             4
7    130      124             6
8    170      162             8
9    214      204            10
10   264      252            12</pre></div>
<div class="card"><p class="sub">4H, cubic atom (its count is A008264, the same as lonsdaleite)</p><p class="bg">Hagg sums going up: 1, 0, 1, 0, ...; going down the same.</p>
<pre>n    count   cubic diamond   extra
0      1        1             0
1      4        4             0
2     12       12             0
3     25       24             1
4     44       42             2
5     67       64             3
6     96       92             4
7    130      124             6
8    170      162             8
9    214      204            10
10   264      252            12</pre></div>
<p class="what">Where the Hagg sums stay small (signs cancelling), the extra is large; cubic diamond, all signs +, has Hagg sums 1, 2, 3, ... and no extra at all.</p>''')
o.append('<h2>Model entries to look at</h2><p class="what">Existing entries of the same kind, in full as the OEIS shows them. The letters mean: %N name, %S data, %F formula, %H links, %o program, %Y crossrefs, %K keywords, %O offset.</p>')
notes={'A008867':'a triangle read by rows (tabl): how name, offset and example are set out; its numbers are the layer counts of the rule.','A007877':'the periodic sequence 0, 1, 2, 1: the hexagonal bilayers of 4H read outward.','A403005':'your 4H entry: the coordination sequence these sums explain.'}
for a in ['A008867','A007877','A403005']:
    o.append(f'<details><summary>{a}: {E(notes[a])}</summary><pre style="margin-top:8px">{E(models[a])}</pre><p><a href="https://oeis.org/{a}" target="_blank" rel="noopener">Open {a} on the OEIS</a></p></details>')
o.append('''</main>
<script>
function flash(b,t){var o=b.id==='all'?'Copy my entry':'Copy';b.textContent=t;b.classList.add('ok');setTimeout(function(){b.textContent=o;b.classList.remove('ok')},1500)}
function copy(text,b,sel){try{navigator.clipboard.writeText(text).then(function(){flash(b,'Copied')},function(){sel&&sel();b.textContent='Selected'})}catch(e){sel&&sel();b.textContent='Selected'}}
document.querySelectorAll('button.cp').forEach(function(b){b.addEventListener('click',function(){var p=b.previousElementSibling;copy(p.innerText,b,function(){var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r)})})});
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('hagg-4h-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('hagg-4h-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>\n<script type="module">const h=self.claude?.hot,$=i=>document.getElementById(i),v=e=>/checkbox|radio/.test(e.type)?e.checked:e.value,was={},t={},L=new Promise(r=>addEventListener('DOMContentLoaded',r)).then(()=>document.querySelectorAll('input,textarea,select').forEach(e=>{if(/^[cr]|-o/.test(e.type)||!/[^a-z](file|select-m.*|pass(wd|words?|code|phrase|port)?|pwd|[a-z]*(secret|token)|(api|private)[\\W_]*keys?|cc(n.*)?|(credit|debit)?card(n.*)?|cv[vc]|security[\\W_]*(code|num.*)|ssn|iban|pin(code)?|t?otp|(account|routing)[\\W_]*n(um(ber)?|o)|one-time)[^a-z]/i.test(['',e.type,e.id,e.name,e.autocomplete,e.ariaLabel,e.placeholder,e.labels?.[0]?.textContent,''].join().replace(/[A-Z]+/g,c=>' '+c)))was[e.id]=v(e)}));let n=0;for(const x of['keydown','pointerdown'])addEventListener(x,e=>e.isTrusted&&(n=0),true);addEventListener('input',e=>{t[e.target.id]=1;h?.snapshot(()=>({_:Object.keys(t).filter(i=>i in was&&$(i)).map(i=>[i,was[i],v($(i))]),n:n+1}))},true);h?.ready(async d=>{await L;if((n=d.n|0)<9)d._?.forEach(([i,a,b])=>{const e=$(i),c=e&&v(e);if(e&&was[i]===a&&c!==b)if(b===!!b)e.click();else if(e.value=b,e.value!==b)e.value=c;else for(const x of['input','change'])e.dispatchEvent(new Event(x,{bubbles:true}))})})</script></body></html>''')
open('DRAFT-hagg-4h.html','w').write('\n'.join(o))
print('ok')
