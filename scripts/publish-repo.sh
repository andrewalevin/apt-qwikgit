#!/usr/bin/env bash

set -Eeuo pipefail

SITE_DIR="${1:?Usage: publish-repo.sh SITE_DIR}"

: "${APT_GPG_PRIVATE_KEY:?APT_GPG_PRIVATE_KEY is required}"

export GNUPGHOME
GNUPGHOME="$(mktemp -d)"
chmod 0700 "$GNUPGHOME"
trap 'rm -rf "$GNUPGHOME"' EXIT

printf '%s\n' "$APT_GPG_PRIVATE_KEY" | gpg --batch --import

KEY_FINGERPRINT="$(gpg --batch --with-colons --list-secret-keys | awk -F: '$1 == "fpr" { print $10; exit }')"

if [[ -z "$KEY_FINGERPRINT" ]]; then
  printf '❌ No secret GPG key was imported.\n' >&2
  exit 1
fi

DIST_DIR="$SITE_DIR/dists/stable"
PACKAGE_DIR="$DIST_DIR/main/binary-all"

mkdir -p "$PACKAGE_DIR"

apt-ftparchive packages "$SITE_DIR/pool" > "$PACKAGE_DIR/Packages"
gzip -n -9 -c "$PACKAGE_DIR/Packages" > "$PACKAGE_DIR/Packages.gz"

apt-ftparchive \
  -o APT::FTPArchive::Release::Origin="Andrew Alevin" \
  -o APT::FTPArchive::Release::Label="QwikGit" \
  -o APT::FTPArchive::Release::Suite="stable" \
  -o APT::FTPArchive::Release::Codename="stable" \
  -o APT::FTPArchive::Release::Architectures="all" \
  -o APT::FTPArchive::Release::Components="main" \
  release "$DIST_DIR" > "$DIST_DIR/Release"

gpg --batch --yes --export "$KEY_FINGERPRINT" > "$SITE_DIR/key.gpg"

GPG_ARGS=(--batch --yes --pinentry-mode loopback --passphrase "${APT_GPG_PASSPHRASE:-}" --local-user "$KEY_FINGERPRINT")

gpg "${GPG_ARGS[@]}" --clearsign --output "$DIST_DIR/InRelease" "$DIST_DIR/Release"
gpg "${GPG_ARGS[@]}" --detach-sign --output "$DIST_DIR/Release.gpg" "$DIST_DIR/Release"

printf '✅ APT repository metadata generated and signed.\n'
