import html
E=html.escape
models={a:open(a+'.txt').read().strip() for a in ['A008264','A301299','A008253']}
# key, label, required?, what-it-is, paste options (each a complete text), background-only text
F=[('name', 'Name', True, 'A one-line title saying what the numbers count. Choose one (the first follows the wording of your 4H entry).', ['Coordination sequence for the atoms of the hexagonal layers of the 6H (ABCACB) stacking of the tetrahedral (diamond-type) network.', 'Coordination sequence of an atom of a hexagonal (h) bilayer of the 6H polytype of diamond (6H-SiC network, stacking ABCACB).'], None), ('data', 'Data', True, 'The terms, separated by commas: n = 0..50, 51 terms, 275 characters with ", " (under the 280 the editors kept for your 4H entry).', ['1,4,12,24,42,64,92,127,168,213,264,319,380,445,516,591,672,757,848,946,1050,1158,1272,1390,1514,1642,1776,1914,2058,2206,2360,2521,2688,2859,3036,3217,3404,3595,3792,3993,4200,4411,4628,4852,5082,5316,5556,5800,6050,6304,6564'], None), ('offset', 'Offset', True, 'Where the counting starts. Paste exactly.', ['0,2'], None), ('comments', 'Comments', False, 'Extra explanation. The OEIS does not allow AI-written comments, so there is nothing ready to paste here: write it yourself (your 4H comment is a good model), or leave it empty.', [], 'Facts you could use, all checked: (1) The network: close-packed bilayers stacked ABCACB repeated, each atom bonded to the atom straight above or below it in its bilayer and to three atoms of the neighbouring bilayer. (2) The two A bilayers of the period are the hexagonal ones (both neighbours of each are in the same position: B and B, then C and C); all four of their atoms (lower and upper) have this sequence. (3) The other eight atoms (the four cubic bilayers) have two other sequences, four atoms each, beginning 1, 4, 12, 25, 43, 66, ... and 1, 4, 12, 24, 43, 67, ... (Entries 4 and 5, not yet submitted). (4) The closed walks (A002895) and closed non-backtracking walks (A400949) at these atoms are those of diamond, at every length: the comment on A400949 already says this for every stacking, naming 6H, with #102 as the proof, so your comment can simply point to A400949. (5) This sequence first differs from diamond (A008253) at n = 7: 127 against 124.'), ('references', 'References', False, 'Leave EMPTY: the source has a link, so it goes under Links only (a work goes in References or Links, never both).', [], None), ('links', 'Links', False, 'Leave EMPTY: your comment points to A400949 for the walks, and A400949 already links #102. No released paper prints this sequence itself (as with your 4H entry).', [], None), ('formula', 'Formula', False, 'Formulas fitted to the terms and checked to n = 200 (not proved, so marked "Empirical", as on your 4H entry). Choose one or more lines.', ['Empirical: a(n) = 2*a(n-1) - a(n-2) + a(n-12) - 2*a(n-13) + a(n-14) for n >= 15.', 'Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 6*x^4 + 4*x^5 + 6*x^6 + 7*x^7 + 6*x^8 + 4*x^9 + 6*x^10 + 4*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)).', 'Empirical: a(12*m+k) = 378*m^2 + 63*k*m + c(k) for 0 <= k <= 11 and n = 12*m+k >= 1, with c = [2, 4, 12, 24, 42, 64, 92, 127, 168, 213, 264, 319].'], 'All three were checked against the computed terms to n = 200; the g.f. is reduced (no common factor). Growth: a(n) ~ 21*n^2/8, the same as lonsdaleite (A008264) and your 4H entry; diamond grows as 5*n^2/2.'), ('example', 'Example', False, 'A small case worked out. Choose one.', ['a(5) = 64, as in diamond, against 66 at the hexagonal atoms of 4H and 67 in lonsdaleite.', 'a(7) = 127: diamond has 124, lonsdaleite and the hexagonal atoms of 4H have 130.'], None), ('program', 'Program', False, 'Computer code that prints the terms. Both have been run and print exactly the Data. Choose one or both.', ["(Python)\ndef coordseq(stack, k0, u0, N):\n    # tetrahedral (SiC-type) net on the periodic stacking `stack` of close-packed bilayers.\n    # Atom (k,x,y,u): bilayer k, in-plane point (x*a1+y*a2)/3, u = 0 lower / 1 upper atom.\n    p = len(stack); L = ['ABC'.index(c) for c in stack]\n    D = [(1,1), (-2,1), (1,-2)]          # the 3 shortest vectors from a point of A to B\n    eps = lambda k: 1 if (L[(k+1)%p]-L[k%p]) % 3 == 1 else -1\n    def nbrs(v):\n        k, x, y, u = v\n        if u: e = eps(k);  return [(k,x,y,0)] + [(k+1,x+e*a,y+e*b,0) for a,b in D]\n        e = eps(k-1);      return [(k,x,y,1)] + [(k-1,x-e*a,y-e*b,1) for a,b in D]\n    v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [1]\n    for _ in range(N):\n        front = {w for v in front for w in nbrs(v) if w not in seen}\n        seen |= front; out.append(len(front))\n    return out\nprint(coordseq('ABCACB', 0, 0, 50))", '(PARI) Vec((1+2*x+5*x^2+4*x^3+6*x^4+4*x^5+6*x^6+7*x^7+6*x^8+4*x^9+6*x^10+4*x^11+5*x^12+2*x^13+x^14)/((1-x)^2*(1-x^12))+O(x^51))'], 'The Python program is the one of your 4H entry, unchanged, with the last line for 6H: it builds the network itself, so it is not empirical. The PARI line expands the empirical g.f.; if you use it, the editors may want "(from the empirical g.f.)".'), ('xref', 'Crossrefs', False, 'Related sequences. A403005 is your 4H entry (still a draft; the number stays). Choose one.', ['Cf. A002895, A008253, A008264, A400949, A403005.', 'Cf. A008253 (diamond, 3C), A008264 (lonsdaleite, 2H), A403005 (hexagonal atoms of 4H), A002895, A400949.'], None), ('keyword', 'Keywords', True, 'Short tags. Paste exactly (as on your 4H entry).', ['nonn,easy'], None)]
o=[]
o.append('''<title>OEIS Worksheet: 6H hexagonal atoms</title>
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
<h1>OEIS worksheet: Entry 3, the hexagonal-layer atoms of the 6H stacking</h1>
<p class="status">Terms checked two independent ways to n = 200 (your 4H program; a fresh geometric count with exact coordinates), the four hexagonal atoms give one sequence, and a negative control gives the 4H terms instead (studies/2026-12-02-oeis-entry3-6H, FINAL ok). OEIS searched 2 Dec 2026: not found. No released paper prints this sequence (as with 4H); for the walks your comment points to A400949, which already links #102. Open now: your 4H entry and A403003, so this would be the third (the limit you set).</p>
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
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('entry3-6H-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('entry3-6H-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>''')
open('entry3-6H.html','w').write('\n'.join(o))
print('ok')
