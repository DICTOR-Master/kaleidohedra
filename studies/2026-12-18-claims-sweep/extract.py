import json,sys
src,key,out=sys.argv[1:4]; txt=None
for l in open(src):
    try: d=json.loads(l)
    except: continue
    m=d.get('message',{}); cs=m.get('content') if isinstance(m.get('content'),list) else []
    for c in cs:
        s=json.dumps(c.get('input',{}),ensure_ascii=False) if c.get('type')=='tool_use' else c.get('text','')
        if key in s:
            txt=c['text'] if c.get('type')=='text' else next(v for v in c['input'].values() if isinstance(v,str) and key in v)
txt=(txt or 'MISSING').replace('flat-ended','truncated').replace('Flat-Ended','Truncated')
open(out,'w').write(txt); print(out,len(txt))
