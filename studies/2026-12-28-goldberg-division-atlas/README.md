# The Goldberg concordance and division atlas (from 28 Dec 2026)

DICTO 28 Dec 2026: Goldberg's constructions do not exist in isolation: he worked only from paper models he already had (cutting,
joining, trimming), so all his papers are one connected study; what is solved should settle what is open, connections make the proofs,
and "if all divisions of parent solids are known there is probably little else to find". A new final paper on Goldberg will connect
his constructions and proofs across all his papers, built from a concordance of Goldberg that we also use to work through his papers.

- goldberg-concordance.json (scripts/concordance.py): one record per symbol: part, construction, parent and fraction, printed row,
  Lean space-filling theorem (by name), siblings (same parent). First version: 194 symbols, 76 with a parsed parent, 110 printed rows,
  109 Lean theorems by name. To fill: Parts II-III parents, the 1979 paper (13+ faces), drawing-fit status, the parent records'
  own links (e.g. "rectangular cell 12-II" -> 12-II).
- scripts/atlas.py, run_atlas.sh (job atlas001): every division of each parent known to Part V's exact engine (halves, quarters,
  sixths, thirds), matched against every printed row (scripts/targets.py: 122 rows, 8- to 12-).
