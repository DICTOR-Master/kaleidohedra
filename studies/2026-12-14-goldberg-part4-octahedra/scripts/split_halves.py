"""Part IV (23 Dec 2026): split each P4CJ module over 10,000 lines (the entry's source limit) into a first half `<M>a` (definitions and
the first near-pair theorems) and `<M>` (the rest, importing the first half), at a `set_option` line before a theorem."""
import sys
sizes = []
for m in sys.argv[1:]:
    s = open(m + '.lean').read().split('\n')
    sec = next(i for i, l in enumerate(s) if l.startswith('section '))
    secname = s[sec].split()[1]
    head = s[:sec]
    body_end = max(i for i, l in enumerate(s) if l == f'end {secname}')
    mid = len(s) // 2
    cut = next(i for i in range(mid, body_end) if s[i].startswith('set_option maxHeartbeats') and s[i + 1].startswith('theorem'))
    a = head + s[sec:cut] + [f'end {secname}', '', 'end GoldbergRevisited', '']
    imp = next(i for i, l in enumerate(head) if l.startswith('public import'))
    headb = head[:imp] + [f'public import GoldbergRevisited.{m}a'] + [l for l in head[imp:] if not l.startswith('public import')]
    b = headb + [f'section {secname}', ''] + s[cut:]
    open(m + 'a.lean', 'w').write('\n'.join(a)); open(m + '.lean', 'w').write('\n'.join(b))
    print(m, len(a), len(b)); sizes += [len(a), len(b)]
print('FINAL ok' if sizes and max(sizes) < 10000 else 'FINAL FAIL (a half has 10,000 lines or more)')
