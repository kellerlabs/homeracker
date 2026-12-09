#!/bin/bash
# Times preview (PNG export) and render (STL export) of a parts file and appends a row to an evaluation table.
# Usage: bench.sh <label> <table.md> <parts.scad> [openscad -D overrides...]
set -euo pipefail

readonly label="$1"
readonly table="$2"
readonly file="$3"
shift 3

repo="$(git rev-parse --show-toplevel)"
openscad="${repo}/bin/openscad/openscad"
if [[ -x "${openscad}.com" ]]; then openscad="${openscad}.com"; fi
readonly openscad
export OPENSCADPATH="${repo}/bin/openscad/libraries"
out="$(dirname "${table}")"
readonly out

elapsed() {
  local start end
  start=$(date +%s%N)
  "$@" > "${out}/bench_last.log" 2>&1 || { cat "${out}/bench_last.log"; exit 1; }
  # an aborted CSG normalization previews an empty scene, which would time as fast
  if grep -q "normalization resulted in an empty tree" "${out}/bench_last.log"; then
    cat "${out}/bench_last.log" >&2
    exit 1
  fi
  end=$(date +%s%N)
  awk "BEGIN { printf \"%.1f\", (${end} - ${start}) / 1e9 }"
}

[[ -f "${table}" ]] || printf '| Datapoint | Preview | Render |\n|---|---|---|\n' > "${table}"
preview=$(elapsed "${openscad}" "${file}" "$@" -o "${out}/bench.png" --imgsize=800,600 --viewall --autocenter)
render=$(elapsed "${openscad}" "${file}" "$@" -o "${out}/bench.stl")
printf '| %s | %ss | %ss |\n' "${label}" "${preview}" "${render}" | tee -a "${table}"
