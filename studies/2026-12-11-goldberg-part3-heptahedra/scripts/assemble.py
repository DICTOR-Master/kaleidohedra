# assemble a Lean module from generated certificate files: python3 assemble.py OUT.lean HEADER.txt pfx:name:doc ...
import re, sys
out, hdr = sys.argv[1], open(sys.argv[2]).read()
def corners(txt, pfx):
    line = [l for l in txt.split('\n\n') if l.startswith('def %sCorners' % pfx)][0]
    body = line.split(':=', 1)[1].strip()[1:-1]
    return ', '.join('!₂[%s]' % p for p in re.findall(r'!\[([^\]]*)\]', body))
def check(c, m):
    if m <= 12: return f"theorem {c}_check : {c}.check = true := by decide +kernel\n"
    parts = [f"theorem {c}_rest : ({c}.orthoOK && {c}.normalsOK && {c}.detOK && {c}.tetsIdxOK &&\n    {c}.tetSepOK && {c}.volOK) = true := by decide +kernel\n"]
    for r in range(3):
        parts.append(f"theorem {c}_reach{r} : ({c}.allCorners.all fun u => {c}.allCorners.all fun w =>\n    decide (dotQ ({c}.dual {r}) u - dotQ ({c}.dual {r}) w < (({c}.reach : ℚ) + 1) * {c}.delta)) = true := by\n  decide +kernel\n")
    for i in range(m): parts.append(f"theorem {c}_row{i} : {c}.sepRow ⟨{i}, by decide⟩ = true := by decide +kernel\n")
    rows = ', '.join(f'{c}_row{i}' for i in range(m))
    parts.append(f"/-- **the certificate checks** (assembled from its parts) -/\ntheorem {c}_check : {c}.check = true :=\n  Cert.check_of_parts {c}_rest\n    (Cert.reachOK_of fun r => by fin_cases r; exacts [{c}_reach0, {c}_reach1, {c}_reach2])\n    (fun ⟨i, hi⟩ => by\n      have hi' : i < {m} := hi\n      interval_cases i\n      exacts [{rows}])\n")
    return "\n".join(parts)
body = hdr
for spec in sys.argv[3:]:
    pfx, name, doc = spec.split(':', 2)
    t = open('%scert.lean' % pfx).read()
    m = int(re.search(r'm := (\d+)', t).group(1)); c = pfx + 'Cert'
    body += t + "\n" + check(c, m) + f"""
/-- {doc} -/
def {name} : Set Space :=
  convexHull ℝ {{{corners(t, pfx)}}}

theorem {c}_piece : {c}.piece = {name} := by
  rw [Cert.piece, hullL, {name}]
  congr 1
  simp only [{c}, {pfx}Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem {name}_fillsSpace : FillsSpace {name} :=
  {c}_piece ▸ Cert.fillsSpace {c}_check

"""
body += "end GoldbergRevisited\n"
open(out, 'w').write(body)
