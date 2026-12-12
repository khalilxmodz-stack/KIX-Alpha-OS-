#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <rootfs-overlay>/opt/kix/java" >&2
    exit 2
fi

DEST_DIR=$1
API_BASE="https://api.azul.com/metadata/v1/zulu/packages"
API_URL="$API_BASE/?java_version=8&os=linux_glibc&arch=i686&java_package_type=jre&javafx_bundled=false&archive_type=tar.gz&release_status=ga&availability_types=CA&latest=true&page=1&page_size=100"

for command in curl jq tar sha256sum; do
    command -v "$command" >/dev/null 2>&1 || {
        echo "KIX: required host command not found: $command" >&2
        exit 1
    }
done

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT HUP INT TERM

METADATA="$WORK_DIR/zulu-metadata.json"
DETAILS="$WORK_DIR/zulu-package.json"
ARCHIVE="$WORK_DIR/zulu-jre.tar.gz"
EXTRACT_DIR="$WORK_DIR/unpacked"

echo "KIX: asking Azul for the latest GA Java 8 Linux i686 glibc JRE..."
curl --fail --location --silent --show-error "$API_URL" -o "$METADATA"

PACKAGE=$(jq -cer '
    [
      .[]
      | select(.name | endswith("linux_i686.tar.gz"))
      | select(.package_uuid != null)
    ][0] // empty
' "$METADATA") || {
    echo "KIX: Azul returned no Java 8 i686 glibc JRE package." >&2
    echo "KIX: available package names from the response:" >&2
    jq -r '.[].name // empty' "$METADATA" 2>/dev/null | head -n 30 >&2 || true
    exit 1
}

PACKAGE_UUID=$(printf '%s' "$PACKAGE" | jq -er '.package_uuid')
ARCHIVE_NAME=$(printf '%s' "$PACKAGE" | jq -er '.name')

echo "KIX: retrieving details for $ARCHIVE_NAME..."
curl --fail --location --silent --show-error \
    "$API_BASE/$PACKAGE_UUID" -o "$DETAILS"

DETAILS_OBJECT=$(jq -cer 'if type == "array" then .[0] else . end' "$DETAILS")
DOWNLOAD_URL=$(printf '%s' "$DETAILS_OBJECT" | jq -er '.download_url')
EXPECTED_SHA256=$(printf '%s' "$DETAILS_OBJECT" | jq -er '.sha256_hash')

case "$EXPECTED_SHA256" in
    *[!0-9a-fA-F]*|'')
        echo "KIX: Azul package details did not return a valid SHA-256 checksum." >&2
        exit 1
        ;;
esac

if [ "${#EXPECTED_SHA256}" -ne 64 ]; then
    echo "KIX: Azul metadata returned an invalid SHA-256 length." >&2
    exit 1
fi

echo "KIX: downloading $ARCHIVE_NAME..."
curl --fail --location --retry 3 --silent --show-error "$DOWNLOAD_URL" -o "$ARCHIVE"

printf '%s  %s\n' "$EXPECTED_SHA256" "$ARCHIVE" | sha256sum --check --status || {
    echo "KIX: Zulu JRE checksum verification failed." >&2
    exit 1
}

mkdir -p "$EXTRACT_DIR" "$DEST_DIR"
tar -xzf "$ARCHIVE" -C "$EXTRACT_DIR"

JAVA_BIN=$(find "$EXTRACT_DIR" -path '*/bin/java' -type f -print -quit)
if [ -z "$JAVA_BIN" ]; then
    JAVA_BIN=$(find "$EXTRACT_DIR" -path '*/bin/java' -type l -print -quit)
fi
if [ -z "$JAVA_BIN" ]; then
    echo "KIX: the Zulu archive did not contain bin/java." >&2
    exit 1
fi

JAVA_HOME_DIR=$(dirname "$(dirname "$JAVA_BIN")")
if [ ! -s "$JAVA_HOME_DIR/lib/rt.jar" ]; then
    echo "KIX: the extracted package does not look like a Java 8 JRE." >&2
    exit 1
fi

if ! find "$JAVA_HOME_DIR/lib" -name libjvm.so -type f | grep -q .; then
    echo "KIX: the JRE is missing libjvm.so." >&2
    exit 1
fi

rm -rf "$DEST_DIR"
mkdir -p "$DEST_DIR"
cp -a "$JAVA_HOME_DIR"/. "$DEST_DIR"/

if [ ! -x "$DEST_DIR/bin/java" ] || [ ! -s "$DEST_DIR/lib/rt.jar" ]; then
    echo "KIX: Java runtime staging did not complete." >&2
    exit 1
fi

echo "KIX: verified SHA-256 and staged $ARCHIVE_NAME."
echo "KIX: runtime directory: $DEST_DIR"
