#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

release() {
  curl -fsS "https://www.haproxy.org/download/$1/src/releases.json" |
    jq -e '.latest_release as $version
      | select($version | contains("dev") | not)
      | { version: $version, sha256: .releases[$version].sha256 }'
}

branches=$(git ls-remote --tags https://github.com/haproxy/haproxy 'v*.0' |
  sed -n 's|.*/v\([0-9]*\.[0-9]*\)\.0$|\1|p' | sort -V)
stable=$(release "$(tail -n 1 <<< "$branches")")
lts=$(release "$(grep '[02468]$' <<< "$branches" | tail -n 1)")

jq -n --argjson stable "$stable" --argjson lts "$lts" \
  '{ "haproxy-otel": $stable, "haproxy-lts-otel": $lts }' > releases.json
