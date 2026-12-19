#!/usr/bin/env bash
set -euo pipefail

outdir="${1:-/tmp/opencode/rust-kernel-prior-art-cache}"
mkdir -p "$outdir"

repos=(
  ferrix-os/ferrix
  lxe/ferrite
  lxe/ferrite-userland
  topkernel/Rux
  zinnia-os/zinnia
  zinnia-os/bootstrap
  asterinas/asterinas
  petitstrawberry/Scarlet
  justapps-it/justOS
  Starry-OS/StarryOS
  sae-os/saeos
  DragonOS-Community/DragonOS
  Kontsnor/KontsnorOS
  Kocurowy96/OchraOS
  tnuproject/freetnu
  hexagonal-sun/moss-kernel
  nuta/kerla
  nuta/ftl
  redox-os/redox
  DimitriFourny/vibeOS
  Asmodeus14/Nyx
  Lyncredible/lynux
  tamnd/rukernel
  RodolfoBonis/FluOS
  macorredor270/iron-os
  NicolasBecasAzagra/Rabbit
  quinnjr/qunix
  project-trames/trames-runtime
  aryansrao/CottonOS
)

printf 'project\trepo\tstars\tlicense\tpushed\tarchived\tbranch\thome\n'
for repo in "${repos[@]}"; do
  meta=$(curl -sS -m 20 -H 'User-Agent: rust-kernel-prior-art-refresh' "https://api.github.com/repos/$repo" || true)
  if ! printf '%s' "$meta" | jq -e '.full_name' >/dev/null 2>&1; then
    printf '%s\t%s\t?\t?\t?\t?\t?\t?\n' "$(basename "$repo")" "$repo"
    file="$outdir/${repo//\//_}.README.md"
    curl -sSL -m 20 -H 'User-Agent: rust-kernel-prior-art-refresh' \
      "https://raw.githubusercontent.com/$repo/HEAD/README.md" -o "$file" || true
    continue
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$(basename "$repo")" \
    "$repo" \
    "$(printf '%s' "$meta" | jq -r '.stargazers_count')" \
    "$(printf '%s' "$meta" | jq -r '.license.spdx_id // "-"')" \
    "$(printf '%s' "$meta" | jq -r '.pushed_at[:10]')" \
    "$(printf '%s' "$meta" | jq -r '.archived')" \
    "$(printf '%s' "$meta" | jq -r '.default_branch')" \
    "$(printf '%s' "$meta" | jq -r '.homepage // "-"')"
  branch=$(printf '%s' "$meta" | jq -r '.default_branch')
  file="$outdir/${repo//\//_}.README.md"
  curl -sSL -m 20 -H 'User-Agent: rust-kernel-prior-art-refresh' \
    "https://raw.githubusercontent.com/$repo/$branch/README.md" -o "$file" || true
done

echo
echo "READMEs cached in $outdir"
echo "Note: GitHub unauthenticated API limit is 60 requests/hour; raw README fetches do not count against it."
