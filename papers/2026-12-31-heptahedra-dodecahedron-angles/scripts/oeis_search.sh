#!/bin/bash
# OEIS search of 31 Dec 2026 (dodecahedron angles paper; with Claude (Anthropic)): every query of queries.tsv (written by hand from data/) sent to the
# OEIS JSON search with a generic user agent, one query a second; results to oeis_results.tsv (label, terms, matches or "none").
: > oeis_results.tsv
while IFS=$'\t' read -r lab terms; do
  r=$(curl -s -m 30 -A "Mozilla/5.0 (compatible; seq-search)" "https://oeis.org/search?q=${terms}&fmt=json")
  if [ -z "$r" ]; then hits="ERROR"; else
    hits=$(echo "$r" | jq -r 'if . == null then "none" else [.[] | "A" + (.number|tostring|("000000"+.)[-6:]) + " " + (.name|.[0:70])] | join(" | ") end' 2>/dev/null || echo PARSE); fi
  printf "%s\t%s\t%s\n" "$lab" "$terms" "$hits" >> oeis_results.tsv; sleep 1
done < queries.tsv
