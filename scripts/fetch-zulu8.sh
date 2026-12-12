#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <rootfs-overlay>/opt/kix/java" >&2
    exit 2
fi

DEST_DIR=$1
ARCHIVE_NAME="zulu8.98.0.201-ca-jre8.0.514-linux_i686.tar.gz"
API_URL="https://api.azul.com/metadata/v1/zulu/packages/?java_version=8.0.514&os=linux&archive_type=tar.gz&java_package_type=jre&release_status=ga&availability_types=CA&page=1&page_size=100"

for command in curl jq tar sha256sum; do
    command -v "$command" >/dev/null 2>&1 || {
        echo "KIX: required host command not found: $command" >&2
        exit 1
    }
done

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT HUP INT TERM

METADATA="$WORK_DIR/zulu-metadata.json"
ARCHIVE="$WORK_DIR/$ARCHIVE_NAME"
EXTRACT_DIR="$WORK_DIR/unpacked"

echo "KIX: locating the pinned 32-bit Zulu JRE package..."
curl --fail --location --silent --show-error "$API_URL" -o "$METADATA"

PACKAGE=$(jq -cer --arg name "$ARCHIVE_NAME" '
    [.[] | select(.name == $name)][0]
    | select(.download_url != null and .sha256_hash != null)
' "$METADATA")

DOWNLOAD_URL=$(printf '%s' "$PACKAGE" | jq -r '.download_url')
EXPECTED_SHA256=$(printf '%s' "$PACKAGE" | jq -r '.sha256_hash')

case "$EXPECTED_SHA256" in
    *[!0-9a-fA-F]*|'')
        echo "KIX: Azul metadata did not return a valid SHA-256 checksum." >&2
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

echo "KIX: verified and staged Azul Zulu Java 8 x86 JRE."
echo "KIX: runtime directory: $DEST_DIR"
