#!/bin/bash
# gap R14/L4 step 2: certify the two-orbit crossings of the screen (PYTHON = the interpreter with python-flint).
cd ~/k-research/studies/2026-12-04-gap-R14-L4 || exit 1
rm -f data/certify.json
taskset -c 23 ${PYTHON:-python3} scripts/certify_all.py
