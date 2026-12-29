#!/bin/bash
# OEIS search of the skin sequences (terms only, JSON search; network requests from the interface machine, no computing).
# Study 2026-12-29-close-packing-surfaces (DICTO; with Claude, Anthropic).  Reads ../results/skins.json; writes
# ../results/oeis_raw/*.json (one file per search) and ../results/oeis_summary.txt.  Two searches per sequence: all terms listed
# (k = 1..8) and the terms from k = 2.  Positive control: the squares must return A000290.
cd "$(dirname "$0")/../results" || exit 1
mkdir -p oeis_raw
{
  echo "control squares|1,4,9,16,25,36,49,64"
  jq -r 'to_entries[] | select(.key|startswith("_")|not) | "\(.key) : spheres per skin|\(.value.spheres[:8]|map(tostring)|join(","))"' skins.json
  jq -r 'to_entries[] | select(.key|startswith("_")|not) | select(.value.centre_plus_skins_1_to_k) | "\(.key) : centre + skins 1..k|\(.value.centre_plus_skins_1_to_k[:8]|map(tostring)|join(","))"' skins.json
  jq -r 'to_entries[] | select(.key|startswith("_")|not) | "\(.key) : touching pairs per skin|\(.value.touching_pairs[:8]|map(tostring)|join(","))"' skins.json
} > oeis_queries.txt
: > oeis_summary.txt
n=0
while IFS='|' read -r name terms; do
  for part in all from2; do
    t="$terms"; [ "$part" = from2 ] && t="${terms#*,}"
    n=$((n+1)); f="oeis_raw/$(printf '%03d' $n).json"
    if [ ! -s "$f" ]; then
      curl -s -m 30 -A 'seq-check/1.0' "https://oeis.org/search?fmt=json&q=$t" -o "$f" || echo '"ERROR"' > "$f"
      sleep 1.2
    fi
    hits=$(jq -r 'if type=="array" then (.[:5]|map("A\(.number|tostring|("000000"+.)[-6:]) \(.name[:70])")|join("; ")) elif .==null then "no hits" elif type=="object" then ((.results // [])[:5]|map("A\(.number|tostring|("000000"+.)[-6:]) \(.name[:70])")|join("; ")) else "ERROR" end' "$f" 2>/dev/null || echo ERROR)
    [ -z "$hits" ] && hits="no hits"
    echo "$name | $part | $t -> $hits" >> oeis_summary.txt
  done
done < oeis_queries.txt
echo "DONE $n searches, $(grep -c 'ERROR' oeis_summary.txt) errors"
