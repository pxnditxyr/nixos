#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cacert curl jq nix gnused --pure
# shellcheck shell=bash
# Bump Brave to the latest published .deb: ./update.sh [stable] [nightly]
# (default: both). Rewrites version + hash of that channel in default.nix.
set -eu -o pipefail

cd "$(dirname "$0")"

# Version comes from the apt index: it only lists releases that ship a .deb,
# unlike GitHub's release list.
latest_version() {
  local repo
  case "$1" in
    stable) repo=release ;;
    nightly) repo=nightly ;;
    *) echo "unknown channel: $1" >&2; exit 1 ;;
  esac
  curl -fsS "https://brave-browser-apt-$repo.s3.brave.com/dists/stable/main/binary-amd64/Packages" |
    awk -v pkg="$(deb_name "$1")" '$1 == "Package:" { m = ($2 == pkg) } m && $1 == "Version:" { print $2 }' |
    sort -V | tail -n 1
}

deb_name() {
  case "$1" in
    stable) echo brave-browser ;;
    nightly) echo brave-browser-nightly ;;
  esac
}

for ch in "${@:-stable nightly}"; do
  for c in $ch; do
    version=$(latest_version "$c")
    [[ -n $version ]] || { echo "$c: no version found" >&2; exit 1; }
    current=$(sed -n "/^    $c = {/,/^    };/s/.*version = \"\(.*\)\";/\1/p" default.nix)
    echo "$c: $current -> $version"
    [[ $version != "$current" ]] || continue
    url="https://github.com/brave/brave-browser/releases/download/v$version/$(deb_name "$c")_${version}_amd64.deb"
    hash=$(nix store prefetch-file "$url" --json | jq -r .hash)
    sed -i "/^    $c = {/,/^    };/{s|version = \".*\";|version = \"$version\";|;s|hash = \".*\";|hash = \"$hash\";|}" default.nix
  done
done
