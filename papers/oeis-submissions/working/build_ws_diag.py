import html
E=html.escape
models={a:open(a+'.txt').read().strip() for a in ['A124505','A108973','A005864']}
# key, label, required?, what-it-is, paste options (each a complete text), background-only text
F=[('name', 'Name', True, 'A one-line title. Two wordings; choose, mix or write your own.', ['Largest number of vectors of length n with entries +-1 whose pairwise dot products are all -1.', 'Maximum number of vertices of the n-cube {-1,1}^n whose pairwise dot products are all -1.'], ''),
('data', 'Data', True, 'n = 1..114, 257 characters (limit 260). Checked against the formula and, for n = 1..9, by exhaustive search.', ['2,1,4,1,2,1,8,1,2,1,12,1,2,1,16,1,2,1,20,1,2,1,24,1,2,1,28,1,2,1,32,1,2,1,36,1,2,1,40,1,2,1,44,1,2,1,48,1,2,1,52,1,2,1,56,1,2,1,60,1,2,1,64,1,2,1,68,1,2,1,72,1,2,1,76,1,2,1,80,1,2,1,84,1,2,1,88,1,2,1,92,1,2,1,96,1,2,1,100,1,2,1,104,1,2,1,108,1,2,1,112,1,2,1'], ''),
('offset', 'Offset', True, 'The index of the first term.', ['1'], ''),
('comments', 'Comments', False, 'Yours to write (OEIS asks for human-written comments). The facts, with sources, are below; the model entries at the end show the style.', [], 'Same objects as A124505, different question: A124505 counts the regular simplices of full size n+1 in the n-cube (0 when there are none); this is the largest such set in every dimension, so it is 2 for n = 4k+1 where A124505 is 0. The two agree only on when the maximum reaches n+1. Even n: the dot product of two +-1 vectors has the parity of n, so it is never -1 (proved in Lean). n = 4k+1: the required Hamming distance (n+1)/2 is odd, and the three distances among any three binary words add up to an even number, so three cannot be pairwise at odd distance; two always work. n = 4k+3: the rows of a normalised Hadamard matrix of order n+1, without the all-ones column, give n+1 vectors (Sylvester 1867, Hadamard 1893, Paley 1933; regular simplices in the cube and Hadamard matrices: Schoenberg 1937); n+1 is the most, because the dot-product matrix (n+1)I - J of m such vectors has the eigenvalue n+1-m, which cannot be negative. Hadamard matrices are known for every order below 668 (668 is the smallest open order; Kharaghani and Tayfeh-Rezaie 2005; order 764: Djokovic 2007), so every term is certain up to n = 663, and the first open term is a(667) = 668 exactly if a Hadamard matrix of order 668 exists; a(n) = n+1 for all n = 4k+3 is the Hadamard conjecture. Origin: diamond nodes along the body diagonals of the cube (DICTO, TO-pyrochlore study, 14 Dec 2026). Credit: every case is classical; the entry tabulates them and claims no new theorem.'),
('references', 'References', False, 'Exact citations, each checked at the source on 14 Dec. Paste the ones you want.', ['J. J. Sylvester, Thoughts on inverse orthogonal matrices, simultaneous sign-successions, and tessellated pavements in two or more colours, Phil. Mag. 34 (1867), 461-475.', 'J. Hadamard, Résolution d\'une question relative aux déterminants, Bull. Sci. Math. (2) 17 (1893), 240-246.', 'F. J. MacWilliams and N. J. A. Sloane, The Theory of Error-Correcting Codes, North-Holland, 1977 (Hadamard codes).', 'K. J. Horadam, Hadamard Matrices and Their Applications, Princeton University Press, 2007.'], ''),
('links', 'Links', False, 'Choose any. The link to our paper is added when it has its DICTO DOI (it has none yet).', ['R. E. A. C. Paley, <a href="https://doi.org/10.1002/sapm1933121311">On orthogonal matrices</a>, J. Math. Phys. 12 (1933), 311-320.', 'I. J. Schoenberg, <a href="https://doi.org/10.1112/jlms/s1-12.45.48">Regular simplices and quadratic forms</a>, J. London Math. Soc. 12 (1937), 48-55.', 'D. Z. Djokovic, <a href="https://arxiv.org/abs/math/0703312">Hadamard matrices of order 764 exist</a>, arXiv:math/0703312 [math.CO], 2007.', 'Wikipedia, <a href="https://en.wikipedia.org/wiki/Hadamard_matrix">Hadamard matrix</a>.'], 'Kharaghani and Tayfeh-Rezaie, A Hadamard matrix of order 428, J. Combin. Des. 13 (2005), 435-440: after it, 668 is the smallest order with no known Hadamard matrix.'),
('formula', 'Formula', False, 'Two wordings; each statement proved (see the background under Comments).', ['a(n) = 1 for even n; a(n) = 2 for n == 1 (mod 4); for n == 3 (mod 4), a(n) = n+1 if a Hadamard matrix of order n+1 exists, which is known for all n < 667.', 'For n < 667: a(n) = 1 if n is even, 2 if n == 1 (mod 4), and n+1 if n == 3 (mod 4). a(n) = n+1 for every n == 3 (mod 4) if and only if the Hadamard conjecture is true.'], ''),
('example', 'Example', False, 'Two worked cases; use one or both.', ['a(3) = 4: (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1); these alternate corners of the cube form a regular tetrahedron.', 'a(5) = 2: (1,1,1,1,1) and (1,-1,-1,-1,1) have dot product -1, and no third vector exists.'], ''),
('program', 'Program', False, 'Both run and checked against the data; the brute force agrees for n = 1..9.', ['(PARI) a(n) = if(n%2==0, 1, if(n%4==1, 2, n+1)) \\\\ valid for n < 667', '(Python)\ndef a(n): return 1 if n % 2 == 0 else (2 if n % 4 == 1 else n + 1)  # valid for n < 667'], ''),
('xref', 'Crossrefs', False, 'Two wordings, each A-number checked.', ['Cf. A005864, A108973, A124505.', 'Cf. A124505 (number of such simplices of full size n+1), A108973, A005864.'], ''),
('keyword', 'Keywords', True, 'nonn: no negative terms; easy: closed form from classical results.', ['nonn,easy', 'nonn'], '')]


o=[]
o.append('''<title>OEIS Worksheet: +-1 vectors, dot product -1</title>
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
<h1>OEIS worksheet: largest set of ±1 vectors with pairwise dot product −1</h1>
<p class="status">Data n = 1..114 from the proved formula (all terms certain: every n here is below 667); exhaustive search agrees for n = 1..9; parity law and the five-dimensional impossibility proved in Lean; OEIS searched 14 Dec 2026: not found. A number is given on submission. b-file n = 1..663 ready (b_diag-simplex.txt), for upload after approval.</p>
<p>How to use it: the fields are in the same order as the OEIS submission form. Each field says what it is and whether it is <b>required</b> or <b>optional</b>. Under <b>Ready to paste</b> are complete texts: choose one and press Copy. The box at the bottom of each field is yours to write in. At the end, <b>Copy my entry</b> collects what you wrote.</p>
</header>
''')
for key,lab,req,what,opts,bg in F:
    o.append(f'<div class="card"><div class="top"><span class="lab">{E(lab)}</span><span class="tag {"r" if req else "o"}">{"required" if req else "optional"}</span></div><p class="what">{E(what)}</p>')
    if opts:
        o.append(f'<p class="sub">Ready to paste{" — choose one" if len(opts)>1 and key not in ("program","references","links") else ""}</p>')
        for i,t in enumerate(opts):
            num=f'<span class="n">{i+1}</span>' if len(opts)>1 else ''
            o.append(f'<div class="opt">{num}<pre>{E(t)}</pre><button type="button" class="cp">Copy</button></div>')
    if bg:
        o.append(f'<p class="sub">Background for you (not for pasting)</p><p class="bg">{E(bg)}</p>')
    o.append(f'<textarea id="f-{key}" data-label="{E(lab)}" aria-label="Your {E(lab)}" placeholder="Your {E(lab.lower())} (paste or write here)"></textarea></div>')
o.append('<div class="card"><div class="top"><span class="lab">Your whole entry</span><button type="button" id="all">Copy my entry</button></div><p class="what">Copies every field you filled in, labelled, in form order. Paste it back to me and I check it field by field.</p></div>')
o.append('<h2>Model entries to look at</h2><p class="what">Existing entries of the same kind, in full as the OEIS shows them. The letters mean: %N name, %S data, %F formula, %H links, %o program, %Y crossrefs, %K keywords, %O offset.</p>')
notes={'A124505':'same objects, a count of simplices: look at its Name and its single Comment.','A108973':'the nonzero terms of A124505: how the n = 4k+3 indexing is named.','A005864':'coding function A(n,4): how MacWilliams and Sloane are cited, and its Crossrefs.'}
for a in ['A124505','A108973','A005864']:
    o.append(f'<details><summary>{a}: {E(notes[a])}</summary><pre style="margin-top:8px">{E(models[a])}</pre><p><a href="https://oeis.org/{a}" target="_blank" rel="noopener">Open {a} on the OEIS</a></p></details>')
o.append('''</main>
<script>
function flash(b,t){var o=b.id==='all'?'Copy my entry':'Copy';b.textContent=t;b.classList.add('ok');setTimeout(function(){b.textContent=o;b.classList.remove('ok')},1500)}
function copy(text,b,sel){try{navigator.clipboard.writeText(text).then(function(){flash(b,'Copied')},function(){sel&&sel();b.textContent='Selected'})}catch(e){sel&&sel();b.textContent='Selected'}}
document.querySelectorAll('button.cp').forEach(function(b){b.addEventListener('click',function(){var p=b.previousElementSibling;copy(p.innerText,b,function(){var r=document.createRange();r.selectNodeContents(p);var s=getSelection();s.removeAllRanges();s.addRange(r)})})});
document.querySelectorAll('textarea').forEach(function(t){try{var v=localStorage.getItem('diagsimplex-'+t.id);if(v)t.value=v}catch(e){}t.addEventListener('input',function(){try{localStorage.setItem('diagsimplex-'+t.id,t.value)}catch(e){}})});
document.getElementById('all').addEventListener('click',function(){var s=[];document.querySelectorAll('textarea').forEach(function(t){if(t.value.trim())s.push(t.dataset.label+':\\n'+t.value.trim())});copy(s.join('\\n\\n')||'(nothing written yet)',this)});
</script>''')
open('diag-simplex-ws.html','w').write('\n'.join(o))
print('ok')
