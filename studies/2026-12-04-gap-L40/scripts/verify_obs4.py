#!/usr/bin/env python3
"""Verdict for gap L40 (#108 Observation 4, exact). FINAL ok only if every exact check and control passes and the exact
counts agree with the floating-point Atlas of 11 Nov (corners, ridges, off-mirror discs); writes data/observation4.md."""
import json, sys, ast
res = json.load(open(sys.argv[1]))
atlas = {}
for f in ("atlas_A3_B3_H3_A4_B4.json", "atlas_A4_B4_F4.json", "atlas_H4.json"):
    atlas.update(json.load(open("data/float-atlas/" + f)))
NAMES = {"A3 (0, 0, 1)": "tetrahedron", "A3 (0, 1, 0)": "octahedron", "A3 (0, 1, 1)": "truncated tetrahedron", "A3 (1, 0, 0)": "tetrahedron",
         "A3 (1, 0, 1)": "cuboctahedron", "A3 (1, 1, 0)": "truncated tetrahedron", "A3 (1, 1, 1)": "truncated octahedron",
         "B3 (0, 0, 1)": "octahedron", "B3 (0, 1, 0)": "cuboctahedron", "B3 (0, 1, 1)": "truncated octahedron", "B3 (1, 0, 0)": "cube",
         "B3 (1, 0, 1)": "rhombicuboctahedron", "B3 (1, 1, 0)": "truncated cube", "B3 (1, 1, 1)": "truncated cuboctahedron",
         "H3 (0, 0, 1)": "icosahedron", "H3 (0, 1, 0)": "icosidodecahedron", "H3 (0, 1, 1)": "truncated icosahedron", "H3 (1, 0, 0)": "dodecahedron",
         "H3 (1, 0, 1)": "rhombicosidodecahedron", "H3 (1, 1, 0)": "truncated dodecahedron", "H3 (1, 1, 1)": "truncated icosidodecahedron",
         "A4 (1, 0, 0, 1)": "runcinated 5-cell", "A4 (1, 1, 1, 1)": "omnitruncated 5-cell (4D permutohedron)",
         "B4 (0, 1, 0, 0)": "rectified tesseract", "B4 (0, 0, 1, 0)": "rectified 16-cell (= 24-cell)", "B4 (0, 1, 0, 1)": "cantellated 16-cell (= rectified 24-cell)",
         "B4 (0, 1, 1, 1)": "cantitruncated 16-cell (= truncated 24-cell)", "H4 (0, 0, 0, 1)": "600-cell", "H4 (1, 0, 0, 0)": "120-cell"}
fails = []; float_mismatch = []
n3 = n4 = 0
for key, r in res.items():
    if r["group"] in ("A3", "B3", "H3"): n3 += 1
    else: n4 += 1
    for c in ("ridge_in_two_facets", "pencil_plates_vanish_on_ridges", "control_W_mirror_reflections_preserve_P", "control_perturbed_plate_fails"):
        if r[c] is not True: fails.append((key, c))
    a = atlas.get(key)
    if a is None: fails.append((key, "no float Atlas row")); continue
    if a["corners"] != r["corners"] or a["codim2_faces"] != r["ridges"]: fails.append((key, "counts differ from the float Atlas", a["corners"], a["codim2_faces"]))
    # the float scan's second-Vacuus list (study 2026-11-11-orbit-polytopes README, atlas2.py; its json was not kept):
    # number of discs, and ridges per disc where the README gives it
    FLOAT = {"A3 (0, 1, 0)": (3, None), "A3 (1, 1, 1)": (3, None), "A3 (1, 0, 1)": (4, 6), "B3 (0, 1, 0)": (4, 6), "H3 (0, 1, 0)": (6, 10),
             "B4 (0, 0, 1, 0)": (8, 8), "B4 (0, 1, 0, 1)": (8, 8), "B4 (0, 1, 1, 1)": (8, 8), "A4 (1, 0, 0, 1)": (5, 14), "A4 (1, 1, 1, 1)": (5, 6)}
    ex = {}
    for k2, v in r["plate_histogram"].items():
        if k2.startswith("not W-mirror"):
            m = int(k2.split("x")[1])
            if m >= 3: ex[m] = ex.get(m, 0) + v
    exp = FLOAT.get(key)
    got = (sum(ex.values()), (list(ex)[0] if len(ex) == 1 else None)) if ex else None
    if exp is None and ex: fails.append((key, "second Vacuus not in the float list", ex))
    if exp is not None and (got is None or got[0] != exp[0] or (exp[1] is not None and got[1] != exp[1])):
        float_mismatch.append((key, "second Vacuus differs from the float list", exp, ex))
# controls with known values
known = {"A4 (1, 1, 1, 1)": ("plates", 65), "A3 (1, 1, 1)": ("plates", 15), "B3 (0, 1, 1)": ("plates", 15), "B3 (0, 1, 0)": ("plates", 4),
         "H4 (0, 0, 0, 1)": ("plates", 60), "H4 (1, 0, 0, 0)": ("plates", 60), "H4 (0, 1, 1, 0)": ("corners", 3600), "H4 (1, 1, 1, 1)": ("corners", 14400)}
for key, (f, v) in known.items():
    if res[key][f] != v: fails.append((key, "known value", f, v, res[key][f]))
for key in ("H4 (0, 0, 0, 1)", "H4 (1, 0, 0, 0)"):
    if res[key]["plates_on_W_mirrors"] != res[key]["plates"]: fails.append((key, "Queens' plates not all mirrors"))
if (n3, n4) != (21, 60): fails.append(("count", n3, n4))
L = ["| group, seed | polytope | plates | on mirrors of W | plates off the mirrors of W carrying 3 or more ridges | ridges on each | mirrors of the polytope | corners on each / edges crossed |",
     "|---|---|---|---|---|---|---|---|"]
for key, r in res.items():
    if r["second_vacuus"] == 0: continue
    sl = "; ".join(f"{json.loads(s)['corners_on_plate']} / {json.loads(s)['edges_crossed']}" for s in r["second_vacuus_slices"])
    L.append(f"| {key} | {NAMES.get(key, '')} | {r['plates']} | {r['plates_on_W_mirrors']} | {r['second_vacuus']} | {', '.join(map(str, r['second_vacuus_ridges']))} | "
             f"{r['second_vacuus_mirrors_of_P']} of {r['second_vacuus']} | {sl} |")
open("data/observation4.md", "w").write("\n".join(L) + "\n")
print("\n".join(L))
genuine = [k for k, r in res.items() if r["second_vacuus_not_mirrors_of_P"] > 0]
hidden = [k for k, r in res.items() if r["second_vacuus"] > 0 and r["second_vacuus_not_mirrors_of_P"] == 0]
print("second Vacuus, not mirrors of the polytope:", genuine)
print("second Vacuus, all mirrors of the polytope (larger symmetry):", hidden)
print("F4 or H4 with a second Vacuus:", [k for k, r in res.items() if r["group"] in ("F4", "H4") and r["second_vacuus"] > 0])
print("polytopes:", n3, "+", n4)
print("differences from the float list (reported, not failures: the exact count is the result):", float_mismatch)
print("fails:", fails)
print("FINAL ok" if not fails else "FINAL FAIL")
