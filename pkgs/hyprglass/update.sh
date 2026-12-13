#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cacert curl jq nix gnused
# shellcheck shell=bash
# Bump hyprglass to the latest release built for the Hyprland of the pinned
# nixpkgs (a plugin only works on the exact Hyprland release it targets; each
# GitHub release says "Hyprland compatibility: `X.Y.Z`" in its notes). The
# match is on the release line (X.Y): the plugin pauses on 0.56 vs 0.57, not on
# patch releases.
set -eu -o pipefail

cd "$(dirname "$0")"
flake=$(cd ../.. && pwd)

hyprland=$(nix eval --raw --impure --expr \
  "(import (builtins.getFlake \"$flake\").inputs.nixpkgs { system = \"x86_64-linux\"; }).hyprland.version")

line=${hyprland%.*}
tag=$(curl -fsS "https://api.github.com/repos/hyprnux/hyprglass/releases?per_page=30" \
  | jq -r --arg l "$line" '[.[] | select(.body | contains("compatibility**: `" + $l + "."))][0].tag_name // empty')
[[ -n $tag ]] || { echo "no hyprglass release targets Hyprland $line.x yet" >&2; exit 1; }

version=${tag#v}
current=$(sed -n 's/^  version = "\(.*\)";/\1/p' default.nix)
echo "hyprglass (Hyprland $hyprland): $current -> $version"
[[ $version != "$current" ]] || exit 0

rev=$(curl -fsS "https://api.github.com/repos/hyprnux/hyprglass/commits/$tag" | jq -r .sha)
hash=$(nix flake prefetch "github:hyprnux/hyprglass/$tag" --json | jq -r .hash)

sed -i \
  -e "s|^  version = \".*\";|  version = \"$version\";|" \
  -e "s|rev = \"[0-9a-f]\{40\}\";.*|rev = \"$rev\"; # $tag (Hyprland $hyprland)|" \
  -e "s|^    hash = \".*\";|    hash = \"$hash\";|" \
  -e "s|HYPRGLASS_VERSION=[0-9.]*|HYPRGLASS_VERSION=$version|" \
  default.nix
