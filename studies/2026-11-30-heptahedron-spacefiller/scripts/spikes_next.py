# Do the window pieces of the d-shell build (their tips stick out past its hull) clash with shell d+1, or fit around it? (1 Dec 2026,
# DICTO "do the spikes interfere with the next layer or do they fill around"; with Claude (Anthropic)). Inputs: dumps of the d fill and
# the d+1 fill (fill_windows*.py DUMP=). For each window piece of d: exact LP overlap depth with every piece of the d+1 build, and
# whether the same piece (same vertices) is among the d+1 window pieces. Usage: spikes_next.py dump_d.pkl dump_d1.pkl
import sys, pickle, numpy as np
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
a, b = pickle.load(open(sys.argv[1], 'rb')), pickle.load(open(sys.argv[2], 'rb'))
key = lambda g: tuple(np.round(np.sort(np.round(g, 6), 0).ravel(), 5))
newb = [g for g in b['build'] if key(g) not in {key(x) for x in a['build']}]       # shell d+1 pieces
fill1 = {key(g) for g in b['fill']}; clash = 0; kept = 0; worst = 0.0
for g in a['fill']:
    c = g.mean(0); o = max([ov(g, h) for h in newb if np.linalg.norm(h.mean(0) - c) < 2 * np.ptp(g, 0).max()] or [0.0])
    worst = max(worst, o); clash += o > 1e-7; kept += key(g) in fill1
print(f"{len(a['fill'])} window pieces at d, {len(newb)} new shell pieces at d+1: clash with shell d+1 {clash} (deepest {worst:.2e}); "
      f"same piece also a window piece at d+1: {kept}; became part of the build at d+1: {sum(key(g) in {key(x) for x in b['build']} for g in a['fill'])}")
print("FINAL ok" if len(a['fill']) > 0 else "FINAL FAIL (no window pieces)")
