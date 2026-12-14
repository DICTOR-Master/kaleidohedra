# TO-pyrochlore network (DICTO's proposal, 14 Dec 2026)

DICTO: "It occurred to me that there is possibly a TO-pyrochlore network, as well as a combined super Octet made of the two."
With Claude (Anthropic).

Possible (scripts/to_pyrochlore.py, exact integers, FINAL ok): his five-TO cluster (one truncated octahedron, four satellites
through alternate hexagons) continued, each satellite taking the opposite alternate set, gives a network in which every TO meets
four others through hexagons, tetrahedrally (a diamond net of TOs); the centres of the shared hexagons form a pyrochlore lattice:
the four hexagons round each TO are the corners of one regular tetrahedron, and every hexagon belongs to two of them (corner
sharing). The TO honeycomb holds two such networks, interpenetrating, joined to each other by squares and the remaining hexagons.
Known and used: the pyrochlore points are the midpoints of the bonds of a diamond net (spinel: diamond A sites, pyrochlore B sites).

Super octet "made of the two": definition awaited from DICTO.

## Reading 2 (DICTO: "2 and or something else"): TO frame and pyrochlore frame on one octet grid, laid together

scripts/super_octet.py (exact integers, one octet strut): the TO honeycomb frame alone has 4 struts at every node (also when only
the TOs of one diamond net are kept: every TO edge is shared by three TOs, one of them always in the net). Adding a pyrochlore of
octet struts gives nodes of 4, 6 and 8 struts, never the 12 of the octet truss: at the strut's own scale the union is not an octet
truss. Adding the pyrochlore of the hexagon centres (each edge two struts, straight through a middle node) gives 2, 4 and 6.
Open: an octet truss at a LARGER scale inside the union; needs DICTO's choice of which points are its nodes.

## The hexagon reading (DICTO: "the scale seeming similar for the hexagon basis of the TO and the known pyrochlore network")

The TO's hexagons and the pyrochlore's hexagonal rings are the same size (side one octet strut) and lie in the same four
orientations. scripts/hex_match.py (exact, every placement of the TO on the octet grid): a TO can lie with at most ONE of its
eight hexagons on a pyrochlore hexagon. Half the placements of the TO honeycomb achieve this for every TO at once: each TO then
shares one hexagon, 9 of its 36 edges and 12 of its 24 corners with the pyrochlore; the other half share nothing.

## Paper plan (DICTO 14 Dec: "a paper on TO-Pyrochlore... reason before code"; "starting off with the node realization of three shared networks")
Arc: one octet node realizes the three networks (octet, pyrochlore, TO; 2026-12-13-octet-node-structures) -> TO honeycomb = four
diamond nets of hexagon links, its hexagons = four pyrochlores, the five-TO cluster as unit -> hexagon match (at most one per TO)
and the super octet (impossible at strut scale, open larger).

## Prior art: sources checked (14 Dec, web search snippets; each to be opened before citing)
- Pyrochlore points = midpoints of diamond bonds; pyrochlore = line graph (medial lattice) of diamond: arXiv 1108.3792 (kagome/
  diamond generalisations), arXiv 2310.17607. Spinel picture classical. -> credit, not ours.
- Diamond sites lie on a bcc grid (all-even / all-odd coordinates in units a/4): standard. -> credit.
- TO honeycomb (bitruncated cubic) = Voronoi of bcc; its hexagons carry the Petrie-Coxeter skew polyhedron {6,4|4} (muoctahedron;
  Coxeter 1937; arXiv 1610.03168 says it consists of the hexagons of the TO tessellation). Nearest known structure: to compare with
  our four-diamond / four-pyrochlore split before any claim.
- Eppstein, "Isometric diamond subgraphs" (Graph Drawing 2009): to open (diamond subgraphs of lattices).
- Space-frame connectors (US 4,869,041; 5,448,868; 4,711,062; 4,792,319): octet only; none builds pyrochlore and TO with one node.
NOT FOUND: the TO honeycomb split into four diamond nets by hexagon links with its hexagon centres as four pyrochlores; a TO-pyrochlore
network; one node building octet + pyrochlore + TO.
