# Daily aiXiv drip (DICTO 12 Nov rule: one a day, oldest first; 25-26 Nov: Lean papers first; 6 Dec: automate, alert on failure).
# Picks the first queued entry (tier 'lean' first, then queue order) that is not held and has no pending note, builds its packet with
# auto_packet.py and runs aixiv_drip.py. On any STOP or failure: writes ~/dicto-alerts/aixiv.txt (shown at every prompt) and stops.
import json, os, subprocess, sys, time
B = os.path.expanduser('~/k-research/papers'); A = os.path.expanduser('~/dicto-alerts/aixiv.txt'); here = f'{B}/aixiv-queue'
def alert(msg):
    open(A, 'a').write(time.strftime('%Y-%m-%d %H:%M ') + 'aiXiv daily drip: ' + msg + '\n'); print(msg); sys.exit(1)
if os.path.exists(A): print('open aiXiv alert; not posting until it is cleared'); sys.exit(0)
q = json.load(open(f'{here}/queue.json'))
c = [e for e in q['queue'] if e['status'] == 'queued' and e['n'] not in q['held'] and not e.get('note')]
# PALOMAR ONLY (DICTO 21 Dec 2026, decision a): post only papers with a registered Palomar entry, in the released version that
# names the ID. An entry is eligible only when it carries 'palomar' (the ID, set after checking the released version names it).
# DICTO 1 Jan 2027 (option 2): the released version need not name the ID; the aiXiv post names it in comments and verification notes
# (auto_packet.py). 'palomar' is set from the registry list once the entry is registered.
# No eligible paper = skip the day (not a failure).
c = [e for e in c if str(e.get('palomar', '')).startswith('PALOMAR-')]
if not c: open(f'{here}/daily.log', 'a').write(time.strftime('== %Y-%m-%d %H:%M\n') + 'no Palomar-ready paper today (rule 21 Dec): skipped\n'); print('no Palomar-ready paper today: skipped'); sys.exit(0)
c.sort(key=lambda e: e.get('tier') != 'lean')
if not c: print('queue empty'); sys.exit(0)
e = c[0]
p = subprocess.run([sys.executable, f'{here}/auto_packet.py', e['n']], capture_output=True, text=True, timeout=600)
if p.returncode: alert(f"#{e['n']} packet: {(p.stdout + p.stderr).strip()[-300:]}")
d = p.stdout.strip().splitlines()[-1]
p = subprocess.run([sys.executable, f'{here}/aixiv_drip.py', e['n'], d, '--no-dry'], capture_output=True, text=True, timeout=1200)
out = (p.stdout + p.stderr).strip(); open(f'{here}/daily.log', 'a').write(time.strftime('== %Y-%m-%d %H:%M\n') + out + '\n')
if 'FINAL ok' not in out.splitlines()[-1:][0] if out else True: alert(f"#{e['n']} drip: {out[-300:]}")
r = subprocess.run(f"cd {os.path.expanduser('~/k-research')} && git add papers/aixiv-queue && git commit -qm 'aiXiv daily: #{e['n']} posted' && git pull -q --rebase --autostash && git push -q", shell=True)
print(f"#{e['n']} posted"); print('FINAL ok' if r.returncode == 0 else 'FINAL FAIL (git)')
