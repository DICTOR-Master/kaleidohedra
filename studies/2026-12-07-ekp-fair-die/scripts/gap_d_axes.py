# Where does the Sunstar's hull cross each axis of the cycle, measured against the ladder bases (log_phi; integer = on the ladder)?
# Also the hull's face distances against the plane bases. With Claude (Anthropic). Float.
import numpy as np
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
RI, RD = np.linalg.norm(I0[0]), np.linalg.norm(D0[0])
AX = {'5f': (ORB['5f'][0], RI), '3f8': (ORB['3f8'][0], RD), '3f12': (ORB['3f12'][0], RD), '2f6': (ORB['2f6'][0], phi), '2f24': (ORB['2f24'][0], phi)}
for name, (ns, b) in AX.items():
    r = sorted(set(np.round([min(Hh[j] / (Hn[j] @ n) for j in range(len(Hn)) if Hn[j] @ n > 1e-12) for n in ns], 9)))
    print(f'axis {name}: hull crossed at radius {r} = {[round(x / b, 9) for x in r]} x base; log_phi {[round(np.log(x / b) / np.log(phi), 6) for x in r]}')
fd = {}
for n, h in zip(np.round(Hn, 9), np.round(Hh, 9)): fd.setdefault(h, set()).add(tuple(n))
for h, ns in sorted(fd.items()):
    n = np.array(next(iter(ns))); kind = next((k for k, (N, base) in ORB.items() if (np.abs(N @ n - 1) < 1e-7).any()), 'other')
    base = ORB[kind][1] if kind != 'other' else float('nan')
    print(f'hull face distance {h}: {len(ns)} faces, direction {kind}' + (f', {h / base:.9f} x plane base (log_phi {np.log(h / base) / np.log(phi):.6f})' if kind != 'other' else ''))
print('FINAL ok' if len(Hh) > 0 else 'FINAL FAIL')
