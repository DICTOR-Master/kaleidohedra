#!/bin/bash
cd ~/k-research/studies/2026-12-04-gap-R14-L4 || exit 1
taskset -c 20-23 ${PYTHON:-python3} scripts/screen.py 200 && grep -q "control Goi: \[(0.99706" logs/screen-out.txt 2>/dev/null; \
${PYTHON:-python3} -c "
import json; d = json.load(open('data/screen.json'))
g = d['goi_control']; ok = all(abs(r['t1'] - 0.99707) < 1e-5 and r['corners'] == 108 for r in g) and len(d['families']) == 23
print('FINAL ok' if ok else 'FINAL FAIL')"
