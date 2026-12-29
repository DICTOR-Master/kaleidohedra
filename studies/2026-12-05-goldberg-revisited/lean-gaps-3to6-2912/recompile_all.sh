#!/bin/bash
# Lean gaps Parts III-VI (29 Dec 2026): compile every file in order, one at a time (each under 5 minutes), logs in logs/.
# Usage: ./recompile_all.sh [first file to compile, default all]. With Claude (Anthropic).
cd "$(dirname "$0")"; mkdir -p logs
A="goldberg-revisited-part7-lean"
L="Gaps36Dirichlet:gp6-tenX Gaps36Cell13:gp6-tenX Gaps36Axioms1:gp6-tenX Gaps36FaceRat:$A Gaps36HeptaFacesA:$A Gaps36HeptaFacesB:$A Gaps36HeptaFacesC:$A Gaps36HeptaFacesD:$A Gaps36HeptaFacesE:$A Gaps36HeptaFacesF:$A Gaps36HeptaTable:$A Gaps36PentPrism:$A Gaps36CutRat:$A Gaps36CutsP4:$A Gaps36Graph:$A Gaps36NormalForms:$A Gaps36FedA:$A Gaps36FedB:$A Gaps36FedC:$A Gaps36FedD:$A Gaps36Controls:$A Gaps36Axioms2:$A Gaps36P3Bridge:p3-7x Gaps36Axioms3:p3-7x"
go=${1:-}; for x in $L; do f=${x%%:*}; lib=${x##*:}
  if [ -n "$go" ] && [ "$f" != "$go" ]; then continue; fi; go=
  ./compile.sh $f $lib 400 > logs/$f.log 2>&1; echo "$f $(tail -1 logs/$f.log)"; done
