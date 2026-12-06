# The study's closing check (6 Dec 2026, with Claude (Anthropic)): FINAL ok only if every run of the study ended FINAL ok (the last FINAL
# line of each log counts) and the data file is present. Usage: python3 scripts/c60_final.py (from the study folder).
import os, json
LOGS = ['logs/c60_hepta.log', 'logs/c60shell1.log', 'logs/c60flips.log', 'logs/render_c60.log']
ok = True
for p in LOGS:
    last = [l.strip() for l in open(p) if 'FINAL' in l][-1:] if os.path.exists(p) else []
    good = bool(last) and last[0].endswith('FINAL ok')
    print(('ok   ' if good else 'FAIL ') + p + (f': {last[0]}' if last else ': no FINAL line')); ok &= bool(good)
d = json.load(open('data/c60_heptahedra.json'))
good = abs(d['t'] - 1.324781210784584) < 1e-14 and d['self_isometries'].count('improper') == 1 and d['contacts'] == {'spoke': 60, 'edge': 30}
print(('ok   ' if good else 'FAIL ') + f"data/c60_heptahedra.json: t = {d['t']!r}, self-isometries {d['self_isometries']}, contacts {d['contacts']}"); ok &= good
print('FINAL ok' if ok else 'FINAL FAIL')
