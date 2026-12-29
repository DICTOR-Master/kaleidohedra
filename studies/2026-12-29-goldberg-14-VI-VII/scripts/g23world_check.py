"""The world module's own checks (goldberg_1979._full: formula corners = the study's corners, row, certificate) for 14-II and
14-III only: their two members, their four controls (must fail) and the range grids. Run in ~/goldberg-world-gen with
PYTHONPATH=study/scripts:ref1979:ref5:ref3 (the full --controls exceeds the 160 s limit). With Claude (Anthropic)."""
import sys, time
import goldberg_1979 as W
R = W.R; E = W.E; ok = True; t0 = time.time(); part = sys.argv[1]
if part == 'members':
    for k in ('14-II', '14-III'):
        for rep in E[k]['reps']:
            r = W._full(k, E[k]['build'], E[k]['cert'], rep); ok &= r is None; print(k, rep, 'passes' if r is None else 'FAILS ' + r, flush=True)
    for name, key, build, cert, rep in W.CONTROLS:
        if key not in ('14-II', '14-III'): continue
        try: r = W._full(key, build, cert, rep)
        except Exception as ex: r = 'raises: %s' % str(ex)[:80]
        ok &= r is not None; print('control', name, ('fails as it must: ' + r) if r else 'PASSES, BAD', flush=True)
else:
    G = [('14-II', (R(q, 10), nu)) for q in range(1, 10) for nu in (R(1, 2), R(3, 2))] if part == '14-II' else \
        [('14-III', (c, k)) for c in (R(1, 20), R(1, 10), R(1, 6), R(1, 4), R(3, 10), R(8, 25)) for k in (R(1, 2), R(4, 5))]
    for key, rep in G:
        r = W._full(key, E[key]['build'], E[key]['cert'], rep); ok &= r is None
        if r: print(key, rep, 'FAILS', r, flush=True)
    print(part, 'grid', len(G), 'members', flush=True)
print('%.0f s' % (time.time() - t0), 'FINAL', 'ok' if ok else 'FAIL')
