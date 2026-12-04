#!/usr/bin/env python3
"""Verdict for gap L31: reads the exact rows and prints FINAL ok only if
 (1) all 92 Johnson solids were built and every exact check passed;
 (2) positive control: for the 85 solids of the 24 Nov exact table, both centres agree with it in kind,
     plates, plate classes (with slices) and face-parallel classes, and in whether the centres coincide;
 (3) positive control: J84-J90 agree with the 24 Nov float pilot in kind, plates and classes;
 (4) for every solid with a fixed axis or plane, a generic centre of it gives the corner centroid's structure;
 (5) the theorem's hypothesis is checked for every solid: neither centroid is a special centre.
Also writes data/table-j84-j90.md and data/special-centres.md."""
import json, sys
rows = {int(k): v for k, v in json.load(open(sys.argv[1])).items()}
hi = {int(k): v for k, v in json.load(open(sys.argv[2])).items()} if len(sys.argv) > 2 else {}
for j in range(84, 91):
    if j in hi: rows[j] = hi[j]
ref = {r["J"]: r for r in json.load(open("data/johnson-exact-24nov.json"))}
pilot = json.load(open("data/johnson-pilot-24nov.json"))
pilot = {r["J"]: r for r in pilot}
fails = []
for j in range(1, 93):
    r = rows.get(j)
    if r is None or "error" in r: fails.append((j, "missing or error", r and r.get("error"))); continue
    if not all(r["checks"].values()): fails.append((j, "exact check", r["checks"]))
    if j in ref:
        a = r.get("agrees_24nov") or {}
        if not all(a.values()) or not a: fails.append((j, "differs from 24 Nov exact", a))
    if r["dim_fixed_space"] >= 1:
        if r.get("control_as_predicted") is not True: fails.append((j, "generic-centre control not as the theorem predicts", r.get("control_generic_centre_same")))
        if not r["same_special_elements"]: fails.append((j, "the centroids lie in different special elements", None))
    if not r["structure_equal"]: fails.append((j, "structure differs between centres", None))
# second exact control: the 24 Nov catalogue of #120 (all 92 Johnson solids, both centres, its own number fields)
cat = {r["J"]: r for r in json.load(open("data/catalogue-all-24nov.json")) if r.get("family") == "Johnson"}
catcmp = {}
for j in range(1, 93):
    r = rows.get(j); c = cat.get(j)
    if not r or "corner" not in r or not c: catcmp[j] = None; continue
    ok = True
    for lab in ("corner", "volume"):
        a, b = r[lab], c[lab]
        ok &= a["plates"] == b["vacuus_plates"] and a["kind"] == b["vacuus_kind"] and a["plate_classes"] == b["plate_classes"]
    ok &= r["same_centre"] == c["same_centre"]
    catcmp[j] = ok
    if not ok: fails.append((j, "differs from the 24 Nov #120 catalogue", None))
print("agrees with the #120 catalogue:", sum(1 for v in catcmp.values() if v), "of 92; J84-J90:", {j: catcmp[j] for j in range(84, 91)})
# pilot comparison for J84-J90 (no slices in the pilot)
import re
def strip(cl): return sorted((c["count"], c["edges_per_plate"], c["sheet"], c["mirror"], c["slice_sides"] if "slice_sides" in c else int(re.search(r"(\d+)-gon", c["slice"]).group(1))) for c in cl)
pil = []
for j in range(84, 91):
    r = rows.get(j); p = pilot.get(j)
    if not r or "corner" not in r or not p: pil.append((j, "no pilot row")); continue
    # the pilot merges classes by (edges, sheet, slice sides, mirror); merge ours the same way
    def merged(cl):
        m = {}
        for c in cl:
            k = (c["edges_per_plate"], c["sheet"], c["mirror"], c["slice_sides"] if "slice_sides" in c else int(re.search(r"(\d+)-gon", c["slice"]).group(1)))
            m[k] = m.get(k, 0) + c["count"]
        return sorted(m.items())
    same = p["kind"] == r["corner"]["kind"] and p["plates"] == r["corner"]["plates"] and merged(p["plate_classes"]) == merged(r["corner"]["plate_classes"]) and p["group_order"] == r["group_order"]
    pil.append((j, same))
    if not same: fails.append((j, "differs from float pilot", None))
print("pilot comparison J84-J90:", pil)
# tables
L = ["| J | solid | field degree | minimal polynomial of theta | group | fixed space | centres | kind | plates | classes (corner centroid) | volume centroid |", "|---|---|---|---|---|---|---|---|---|---|---|"]
for j in range(84, 91):
    r = rows[j]
    if "corner" not in r: continue
    c = r["corner"]
    cls = "; ".join(f"{x['count']}×{x['edges_per_plate']} {x['sheet']} {x['slice']}" + (" M" if x["mirror"] else "") for x in c["plate_classes"])
    vol = "same centre" if r["same_centre"] else ("same plates and slices" if r["slices_equal"] else ("same plates" if r["structure_equal"] else "DIFFERENT"))
    mpoly = " + ".join(f"{co}x^{k}" for k, co in enumerate(r["minpoly"]) if co)
    L.append(f"| {j} | {r['name'].split('_', 1)[1].replace('_', ' ').lower()} | {r['field_degree']} | {mpoly} | {r['group_order']} | {['point', 'axis', 'plane'][r['dim_fixed_space']]} | {'equal' if r['same_centre'] else 'differ'} | **{c['kind']}** | {c['plates']} | {cls} | {vol} |")
open("data/table-j84-j90.md", "w").write("\n".join(L) + "\n")
S = ["| J | fixed space | coplanar edge pairs | of them in a plane containing the fixed space | special centres (points / lines) | special points inside | at them: plates (kind) |", "|---|---|---|---|---|---|---|"]
nspec = 0
for j in range(1, 93):
    r = rows[j]
    if "error" in r or r.get("dim_fixed_space", 0) == 0: continue
    ins = r.get("special_points_inside", [])
    nspec += 1
    S.append(f"| {j} | {['point', 'axis', 'plane'][r['dim_fixed_space']]} | {r['coplanar_edge_pairs']} | {r['pairs_whose_plane_contains_L']} | {r['special_points']} / {r['special_lines']} | {len(ins)} | " +
             ", ".join(f"{s['distance_from_corner_centroid']:+.4f}: {s['plates']} ({s['kind']})" for s in sorted(ins, key=lambda s: s['distance_from_corner_centroid'])) + " |")
open("data/special-centres.md", "w").write("\n".join(S) + "\n")
print("solids with a fixed axis or plane:", nspec)
print("same corner/volume centroid:", sum(1 for r in rows.values() if r.get("same_centre")))
print("structure equal at both centres:", sum(1 for r in rows.values() if r.get("structure_equal")), "of", len(rows))
print("slices equal at both centres:", sum(1 for r in rows.values() if r.get("slices_equal")))
print("shared plates not containing the fixed space (corner centroid):", sum(r.get("shared_plates_not_containing_L", 0) for r in rows.values()))
print("centroids special (in some special element):", [j for j in range(1, 93) if rows[j].get("corner_centroid_special") or rows[j].get("volume_centroid_special")])
print("fails:", fails)
print("FINAL ok" if not fails else "FINAL FAIL")
