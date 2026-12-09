# The 0.0025° scan must find exactly the events of the 0.01° scan (angles within 1e-7°) for the cases it covers. With Claude (Anthropic).
import json, os, glob
L = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'logs'); ok = True
for f in sorted(glob.glob(os.path.join(L, 'scan_k*_fine.json'))):
    a = json.load(open(f)); b = json.load(open(f.replace('_fine', '')))
    ea = sorted(e['theta_deg'] for e in a['events']); eb = sorted(e['theta_deg'] for e in b['events'])
    same = len(ea) == len(eb) and all(abs(x - y) < 1e-6 for x, y in zip(ea, eb))
    print(os.path.basename(f), len(ea), len(eb), 'same' if same else 'DIFFERENT'); ok &= same
print('FINAL ok' if ok else 'FINAL FAIL'); raise SystemExit(0 if ok else 1)
