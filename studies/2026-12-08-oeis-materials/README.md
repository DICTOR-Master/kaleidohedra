# OEIS checks of the overnight materials (DICTO 8 Dec 2026). With Claude (Anthropic). scripts/seqs.py (FINAL ok), OEIS searched 8 Dec.
- Cubic perovskite B-O framework: B site 1,6,6,30,18,78,38,150 = A066714 (ReO3 net, Re atom); O site = A066394 (ReO3, O). KNOWN (validation).
- 2H perovskite B-O net: isolated face-sharing chains (1,6,2,6,2,...): one-dimensional, not a candidate.
- 6H perovskite (hexagonal BaTiO3) B-O net: B 1,6,4,18,15,72,27,90 and O 1,2,8,6,30,24,96,30: NOT FOUND. Caveat: 6H has two B sites
  (corner- and face-sharing) and two O sites; the sampled sequences must be split by site class before any entry (seqs.py printed one per type).
- MoS2 single layer (Mo-S bonds): Mo site 1,6,6,18,12,30,18,42,24 matches A298026 (Dual(3.6.3.6) tiling, hexavalent node): check whether the
  graphs are isomorphic or the terms merely agree; S site 1,3,13,9,24,15,36,21,48 NOT FOUND (the two S of one prism column are not bonded
  to each other but share their 3 Mo, unlike the rhombille's trivalent nodes).
- Graphite: covalent net = honeycomb (classical, in the OEIS). Clathrate water nets (zeolite MEP, MTN): likely in the OEIS (zeolite series);
  the foam has unequal edge lengths, so bonds must come from the Voronoi edges, not one distance: not yet computed.
Candidates: 6H perovskite sites (after splitting), MoS2 S site (after the graph check), 8H SiC x 4 (checked).

## The three checked (scripts/check3.py, FINAL ok; OEIS searched 8 Dec)
- MoS2 Mo site = A298026 to n = 30 (Dual(3.6.3.6), hexavalent node): KNOWN. MoS2 S site 1,3,13,9,24,15,... differs from A298028
  (trivalent node: 1,3,12,9,24,15,...) ONLY at n = 2 (the other S of the same prism column, reached through a shared Mo): a one-term variant,
  NOT a worthwhile entry.
- 6H perovskite (hexagonal BaTiO3) B-O net, split into site classes (30 sampled per type; ratio 1 : 2 for B as expected):
  B corner-sharing 1,6,6,30,12,42,32,150,54,174; B face-sharing 1,6,4,18,15,72,27,90,51,216; O (two classes) 1,2,10,8,36,19,76,40,156,65
  and 1,2,8,6,30,24,96,30,102,72: ALL FOUR NOT FOUND. Candidates, after: a larger patch / second method to n = 100+ (one sample differed at
  n = 10, an edge effect), the empirical g.f., and the B-O bond picture stated (Ti-O octahedra, corner- and face-sharing).
