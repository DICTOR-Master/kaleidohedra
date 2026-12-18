#!/usr/bin/env python3
"""Draft one corrected version of a released paper (claims sweep, Dec 2026).

usage: make_version.py SPEC.json
SPEC: {"dir": paper folder (holds paper.src.html of the live version and figures/),
       "out": subfolder name for the new version, e.g. "v3",
       "old_line": exact version-line text to replace, "new_line": its replacement,
       "concept_doi": "10.5281/zenodo.N", "version": "3", "short_title": "...", "pdf": "DRAFT-....pdf",
       "reps": [[old, new], ...]  each old must occur exactly once,
       "vline_before": exact text before which the permanent "Version N corrects" paragraph goes,
       "vline": the permanent paragraph (HTML),
       "box_after": exact text after which the red status box goes, "box": status box text}
Writes DIR/OUT/paper.src.html (with __DOI__) and paper.html, copies figures, prints the DRAFT on the render
machine and fetches it back to DIR/OUT/. Prints nothing to git; the caller commits the source only.
"""
import json, os, shutil, subprocess, sys

spec = json.load(open(sys.argv[1]))
d = os.path.expanduser(spec["dir"]); out = os.path.join(d, spec["out"]); os.makedirs(out, exist_ok=True)
s = open(os.path.join(d, "paper.src.html")).read()
# ERRATA GUARD (18 Dec: #67 v3 and #69 v3 went out without the 12 Nov Laves erratum logged in a study README): every
# erratum line naming this paper, in the Concordance or a study README, must be listed in spec["errata_done"].
import re as _re, glob as _glob
_m = _re.search(r"#(\d+)", spec["old_line"]); _num = _m.group(1) if _m else None
if _num:
    _hits = []
    _srcs = [os.path.expanduser("~/k-research/papers/dicto-concordance/concordance.json")] + _glob.glob(os.path.expanduser("~/k-research/studies/*/README.md"))
    for _f in _srcs:
        for _ln in open(_f, errors="ignore"):
            if _re.search(r"rratum", _ln) and _re.search(r"#" + _num + r"\b", _ln):
                _hits.append(os.path.relpath(_f, os.path.expanduser("~/k-research")))
                break
    _todo = [h for h in _hits if h not in spec.get("errata_done", [])]
    if _todo:
        sys.exit("REFUSED: erratum notes name paper #" + _num + " in " + ", ".join(_todo) + "; apply them and list the files in errata_done")
for a, b in [[spec["old_line"], spec["new_line"]]] + spec["reps"]:
    n = s.count(a)
    if n != 1:
        sys.exit(f"REFUSED: {n} matches for: {a[:90]}")
    s = s.replace(a, b)
a = spec["vline_before"]
if s.count(a) != 1:
    sys.exit(f"REFUSED: version-line anchor matches {s.count(a)} times")
s = s.replace(a, spec["vline"] + "\n" + a)
open(os.path.join(out, "paper.src.html"), "w").write(s)
h = s.replace("__DOI__", f"DICTO DOI: {spec['concept_doi']} (all versions)")
a = spec["box_after"]
if h.count(a) != 1:
    sys.exit("REFUSED: status-box anchor not unique")
h = h.replace(a, a + '\n<div class="status">' + spec["box"] + "</div>")
for bad in ("football", "flat-ended"):
    if bad in h.lower():
        sys.exit(f"REFUSED: banned word {bad}")
open(os.path.join(out, "paper.html"), "w").write(h)
if os.path.isdir(os.path.join(d, "figures")):
    shutil.copytree(os.path.join(d, "figures"), os.path.join(out, "figures"), dirs_exist_ok=True)
H = os.environ["RENDER_HOST"]; P = os.environ["PRINT_DIR"]  # render machine and its print folder, from the environment
tag = "corr-" + os.path.basename(d.rstrip("/")) + "-" + spec["out"]
run = lambda c: subprocess.run(c, shell=True, check=True)
run(f"ssh {H} 'mkdir -p {P}/{tag}'")
run(f"rsync -a --exclude '*.pdf' {out}/ {H}:{P}/{tag}/")
run(f"""ssh {H} "cd {P} && node print.mjs {tag} {spec['pdf']} '{spec['short_title']}' '{spec['concept_doi']}' {spec['version']}" """)
run(f"rsync -a {H}:{P}/{tag}/{spec['pdf']} {out}/")
print("OK", os.path.join(out, spec["pdf"]))
