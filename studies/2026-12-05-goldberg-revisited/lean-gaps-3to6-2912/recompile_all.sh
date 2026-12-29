#!/bin/bash
# Lean gaps Parts III-VI (29 Dec 2026): compile every file in order, one at a time (each under 5 minutes), logs in logs/.
# Usage: ./recompile_all.sh [first file to compile, default all]. With Claude (Anthropic).
cd "$(dirname "$0")"; mkdir -p logs
A="goldberg-revisited-part7-lean"
L="Gaps36Dirichlet:gp5-mem Gaps36Cell13:gp5-mem Gaps36Axioms1:gp5-mem Gaps36CutBase6:gp5-mem Gaps36Cell13Id:gp5-mem Gaps36Cell13Id0:gp5-mem Gaps36Axioms4:gp5-mem Gaps36FaceRat:$A Gaps36HeptaFacesA:$A Gaps36HeptaFacesB:$A Gaps36HeptaFacesC:$A Gaps36HeptaFacesD:$A Gaps36HeptaFacesE:$A Gaps36HeptaFacesF:$A Gaps36HeptaTable:$A Gaps36PentPrism:$A Gaps36PentPrism2:$A Gaps36CutRat:$A Gaps36CutsP4:$A Gaps36Graph:$A Gaps36NormalForms:$A Gaps36NormalForms2:$A Gaps36FedA:$A Gaps36FedB:$A Gaps36FedC:$A Gaps36FedD:$A Gaps36FedE:$A Gaps36FedF:$A Gaps36Graph2:$A Gaps36FedG:$A Gaps36Controls:$A Gaps36Axioms2:$A Gaps36Axioms5:$A Gaps36P3Bridge:p3-7x Gaps36Axioms3:p3-7x"
go=${1:-}; for x in $L; do f=${x%%:*}; lib=${x##*:}
  if [ -n "$go" ] && [ "$f" != "$go" ]; then continue; fi; go=
  ./compile.sh $f $lib 400 > logs/$f.log 2>&1; echo "$f $(tail -1 logs/$f.log)"; done
# the members of the 13-I family without an entry solid: Dirichlet and Cell13 again, against the Part VII library, in build7
for f in Gaps36Dirichlet Gaps36Cell13 Gaps36Cell14a Gaps36Cell14b Gaps36Cell12a Gaps36Cell12b Gaps36Axioms6; do
  BUILD=build7 ./compile.sh $f $A 400 > logs/$f.build7.log 2>&1; echo "$f (build7) $(tail -1 logs/$f.build7.log)"; done
# the 13-I family, five regions for every (a, h) (29 Dec 2026): hull lemma, near points, the five regions, controls, the 14-VIII shape check
L13="Gaps36HullLocal Gaps36C13Near"
for r in 1 2 3 4 5; do L13="$L13 Gaps36C13R${r}A"; for b in 1 2 3 4; do [ -f Gaps36C13R${r}B$b.lean ] && L13="$L13 Gaps36C13R${r}B$b"; done; L13="$L13 Gaps36C13R$r"; done
for f in $L13 Gaps36C13Regions Gaps36C13Ctrl Gaps36C13Shape14 Gaps36C13Axioms; do
  BUILD=build7 ./compile.sh $f $A 400 > logs/$f.build7.log 2>&1; echo "$f (build7) $(tail -1 logs/$f.build7.log)"; done
