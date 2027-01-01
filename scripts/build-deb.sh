#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

SOURCE_DIR="${1:?Usage: build-deb.sh SOURCE_DIR VERSION OUTPUT_DIR}"
VERSION="${2:?Usage: build-deb.sh SOURCE_DIR VERSION OUTPUT_DIR}"
OUTPUT_DIR="${3:?Usage: build-deb.sh SOURCE_DIR VERSION OUTPUT_DIR}"

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  printf '❌ Invalid package version: %s\n' "$VERSION" >&2
  exit 1
fi

for PATH_REQUIRED in qwikgit.sh bin lib; do
  if [[ ! -e "$SOURCE_DIR/$PATH_REQUIRED" ]]; then
    printf '❌ Missing source path: %s\n' "$SOURCE_DIR/$PATH_REQUIRED" >&2
    exit 1
  fi
done

PACKAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$PACKAGE_DIR"' EXIT

install -d "$PACKAGE_DIR/usr/lib/qwikgit" "$PACKAGE_DIR/usr/bin"

install -m 0755 "$SOURCE_DIR/qwikgit.sh" "$PACKAGE_DIR/usr/lib/qwikgit/qwikgit.sh"
cp -R "$SOURCE_DIR/bin" "$PACKAGE_DIR/usr/lib/qwikgit/"
cp -R "$SOURCE_DIR/lib" "$PACKAGE_DIR/usr/lib/qwikgit/"

find "$PACKAGE_DIR/usr/lib/qwikgit/bin" "$PACKAGE_DIR/usr/lib/qwikgit/lib" -type f -name '*.sh' -exec chmod 0755 {} +
chmod 0755 "$PACKAGE_DIR/usr/lib/qwikgit/qwikgit.sh"

cat > "$PACKAGE_DIR/usr/bin/qwikgit" <<'BASH'
#!/usr/bin/env bash
exec /usr/lib/qwikgit/qwikgit.sh "$@"
BASH

cat > "$PACKAGE_DIR/usr/bin/qw" <<'BASH'
#!/usr/bin/env bash
exec /usr/bin/qwikgit "$@"
BASH

cat > "$PACKAGE_DIR/usr/bin/qwikgit-magic-setup" <<'BASH'
#!/usr/bin/env bash
exec /usr/lib/qwikgit/magic-setup.sh "$@"
BASH

install -m 0755 "$REPO_DIR/packaging/magic-setup.sh" "$PACKAGE_DIR/usr/lib/qwikgit/magic-setup.sh"
chmod 0755 "$PACKAGE_DIR/usr/bin/"*

sed "s/@VERSION@/$VERSION/g" "$REPO_DIR/packaging/control" > "$PACKAGE_DIR/DEBIAN-control"
install -d "$PACKAGE_DIR/DEBIAN"
mv "$PACKAGE_DIR/DEBIAN-control" "$PACKAGE_DIR/DEBIAN/control"

mkdir -p "$OUTPUT_DIR"
dpkg-deb --root-owner-group --build "$PACKAGE_DIR" "$OUTPUT_DIR/qwikgit_${VERSION}_all.deb"

printf '✅ Built qwikgit_%s_all.deb\n' "$VERSION"
