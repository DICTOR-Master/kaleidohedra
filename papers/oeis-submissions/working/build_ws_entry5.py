import html
E=html.escape
models={a:open(a+'.txt').read().strip() for a in ['A008264','A301299','A008253']}
# key, label, required?, what-it-is, paste options (each a complete text), background-only text
F=[('name', 'Name', True, 'A one-line title saying what the numbers count. Choose one (the first follows the wording of your 6H entry, A403066).', ['Coordination sequence of an atom of a cubic (c) bilayer of the 6H polytype of diamond (6H-SiC network, stacking ABCACB) whose three interlayer bonds go to the neighbouring cubic bilayer.', 'Coordination sequence for the cubic-layer atoms of the 6H (ABCACB) stacking of diamond that are bonded to the other cubic layer.'], ''),
('data', 'Data', True, 'The terms, starting at n = 0 (n = 0..50 fit the 280-character limit).', ['1,4,12,24,43,67,96,130,169,213,264,319,380,445,516,591,673,760,852,949,1051,1158,1272,1390,1514,1642,1776,1914,2059,2209,2364,2524,2689,2859,3036,3217,3404,3595,3792,3993,4201,4414,4632,4855,5083,5316,5556,5800,6050,6304,6564'], ''),
('offset', 'Offset', True, 'The index of the first term.', ['0,2'], ''),
('comments', 'Comments', False, 'Optional. Your own words; facts you could use are below.', [], 'Facts you could use, all checked: (1) In the period ABCACB the bilayers at positions 1, 2, 4, 5 are cubic and each lies next to one hexagonal (A) bilayer; each cubic atom has its three interlayer bonds either towards the other cubic bilayer (this sequence) or towards the hexagonal bilayer (the companion entry, Entry 4). (2) The numbers of closed walks (A002895) and of closed non-backtracking walks (A400949) of every length at this atom are those of diamond (#102, Theorem 1).'),
('references', 'References', False, 'Optional.', ['M. O\'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.'], ''),
('links', 'Links', False, 'Optional.', ['M. O\'Keeffe, <a href="https://doi.org/10.1021/cm00014a025">Topological and geometrical characterization of sites in silicon carbide polytypes</a>, Chem. Mater. 3 (1991), 332-335.', 'DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).'], ''),
('formula', 'Formula', False, 'Optional. Checked against the computed terms to n = 200.', ['Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 7*x^4 + 5*x^5 + 5*x^6 + 5*x^7 + 5*x^8 + 5*x^9 + 7*x^10 + 4*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)).'], ''),
('example', 'Example', False, 'Optional.', ['a(3) = 24 as in diamond, while the other cubic atoms of the same bilayer (Entry 4) have a(3) = 25.'], ''),
('program', 'Program', False, 'Optional. The program of your 4H entry (A403005), unchanged, with this last line.', ['(Python) # coordseq() as in A403005\nprint(coordseq(\'ABCACB\', 1, 1, 50))'], ''),
('xref', 'Crossrefs', False, 'Optional.', ['Cf. A002895, A008253, A008264, A400949, A403005, A403066.'], ''),
('keyword', 'Keywords', True, 'Required.', ['nonn,easy'], '')]

o=[]
o.append('''<title>OEIS Worksheet: 6H cubic atoms bonded to the other cubic layer</title>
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
<h1>OEIS worksheet: Entry 5, the 6H cubic-layer atoms bonded to the other cubic layer</h1>
<p class="status">Terms checked two independent ways to n = 200 (your 4H program; a fresh geometric count with exact coordinates); the four cubic atoms bonded to the other cubic bilayer give one sequence and the four bonded to the hexagonal bilayer (Entry 4) give a different one (negative control); OEIS searched 7 Dec 2026: no match (study 2026-12-07-oeis-entry4-6H, entry5_checks.py). Model entries to look at: A403066 (your 6H hexagonal entry), A403005 (4H), A008253 (diamond).</p>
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
notes={'A008264':'lonsdaleite (2H): the all-hexagonal sister; its Formula shows the residue-class form.','A301299':'one site type of a net with two: how to name a site type, and how an empirical g.f. is worded.','A008253':'diamond (3C): the all-cubic sister.'}
for a in ['A008264','A301299','A008253']:
    o.append(f'<details><summary>{a}: {E(notes[a])}</summary><pre style="margin-top:8px">{E(models[a])}</pre><p><a href="https://oeis.org/{a}" target="_blank" rel="noopener">Open {a} on the OEIS</a></p></details>')
o.append('''</main>
<script>
function flash(b,t){var o=b.id==='all'?'Copy my entry':'Copy';b.textContent=t;b.classList.add('ok');setTimeout(function(){b.textContent=o;b.classList.remove('ok')},1500)}
function copy(text,b,sel){try{navigator.clipboard.writeText(text).then(function(){flash(b,'Copied')},function(){sel&&sel();b.textContent='Selected'})}catch(e){sel&&sel();b.textContent='Selected'}}
document.querySelectorAll('button.cp').forEach(function(b){b.addEventListener('click',function(){var p=b.previousElementSibling;copy(p.innerText,b,function(){var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r)})})});
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('entry5-6H-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('entry5-6H-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>''')
open('entry5-6H.html','w').write('\n'.join(o))
print('ok')
