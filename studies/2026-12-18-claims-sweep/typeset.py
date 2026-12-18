"""Typeset sweep batch reports (plain text from the readers) as one HTML page for print.mjs.
usage: typeset.py OUT.html "Title" "intro html" batchfile...  """
import sys,re,html
out,title,intro=sys.argv[1:4]; files=sys.argv[4:]
rows=[];cur=None;papers=[]
for f in files:
    for line in open(f):
        s=line.strip()
        m=re.match(r'^(\d{3})\s{2,}(.+?)\s+\((10\.5281/zenodo\.\d+)[^)]*\)\s*$',s)
        if m: cur=[m.group(1),m.group(2),m.group(3),[]]; papers.append(cur); continue
        if cur and s.count(' | ')>=3:
            parts=[p.strip() for p in s.split(' | ')]
            cur[3].append(parts[:5]+['']*(5-len(parts[:5])))
        elif cur and s.lower()=='none': cur[3].append(['none','','','',''])
def kcls(k):
    k=k.upper()
    return 'new' if k.startswith('NEW') else 'obs' if k.startswith('OBS') else 'flt' if k.startswith('FLOAT') else 'exa' if k.startswith('EXACT') else 'unc'
h=[f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><title>{html.escape(title)}</title>
<link rel="stylesheet" href="../paper.css"><style>
table{{border-collapse:collapse;font-size:8pt;width:100%;margin:1mm 0 4mm}} td,th{{border-bottom:1px solid #ddd;padding:0.8mm 1.2mm;vertical-align:top;text-align:left}}
th{{background:#f4efe2}} td.k{{white-space:nowrap;font-weight:bold}} .obs{{color:#8a1c1c}} .flt{{color:#a35a00}} .exa{{color:#1c4f8a}} .unc{{color:#555}} .new{{color:#5b2a86}}
h3{{margin:4mm 0 0;font-size:10pt}} .status{{border:2px solid #a00;border-radius:2mm;padding:2mm 3mm;margin:3mm 0;font-size:9pt;background:#fff6f6}}
</style></head><body><img class="watermark" src="../dicto-logo.png" alt=""><img class="logo" src="../dicto-logo.png" alt="DICTO">
<h1>{html.escape(title)}</h1>{intro}''']
for no,t,doi,rs in papers:
    h.append(f'<h3>{int(no)}. {html.escape(t)} <span style="font-weight:normal;font-size:8pt">doi:{doi}</span></h3>')
    if not rs or rs[0][0]=='none': h.append('<p>No unproved claims listed.</p>'); continue
    h.append('<table><tr><th>Support</th><th>Where</th><th>Claim</th><th>What the paper gives</th><th>Marked as checked only?</th></tr>')
    for k,w,c,sup,mk in rs:
        h.append(f'<tr><td class="k {kcls(k)}">{html.escape(k)}</td><td>{html.escape(w)}</td><td>{html.escape(c)}</td><td>{html.escape(sup)}</td><td>{html.escape(mk)}</td></tr>')
    h.append('</table>')
h.append('</body></html>')
open(out,'w').write('\n'.join(h))
print(len(papers),'papers',sum(len(p[3]) for p in papers),'rows')
