#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cacert curl jq nix
# shellcheck shell=bash
# AnyDesk sometimes re-uploads a release tarball under the same version, which
# breaks nixpkgs' pinned hash. This compares nixpkgs' hash with what upstream
# serves now and writes pin.json: the overlay (overlays/default.nix) applies
# the override only while pin.json's version equals nixpkgs' anydesk version.
set -eu -o pipefail

cd "$(dirname "$0")"
flake=$(cd ../.. && pwd)

ev() {
  nix eval --raw --impure --expr \
    "(import (builtins.getFlake \"$flake\").inputs.nixpkgs { system = \"x86_64-linux\"; }).anydesk$1"
}

version=$(ev .version)
nixpkgs_hash=$(ev .src.outputHash)
url="https://download.anydesk.com/linux/anydesk-${version}-amd64.tar.gz"
upstream_hash=$(nix store prefetch-file "$url" --json | jq -r .hash)

if [[ $nixpkgs_hash == "$upstream_hash" ]]; then
  echo "anydesk $version: nixpkgs hash matches upstream, override off"
  echo '{ "version": "", "hash": "" }' > pin.json
else
  echo "anydesk $version: nixpkgs $nixpkgs_hash != upstream $upstream_hash, override on"
  jq -n --arg v "$version" --arg h "$upstream_hash" '{ version: $v, hash: $h }' > pin.json
fi
