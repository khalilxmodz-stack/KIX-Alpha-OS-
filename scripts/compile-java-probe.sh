#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
SOURCE="${ROOT_DIR}/br2-external/package/kix-jni/src/org/kix/KixNativeProbe.java"
OUTPUT_DIR="${ROOT_DIR}/br2-external/package/kix-jni/src"

if ! command -v javac >/dev/null 2>&1; then
    echo "KIX: javac is required on the build host to compile the Java 8 JNI probe." >&2
    exit 1
fi

mkdir -p "${OUTPUT_DIR}"
javac --release 8 -encoding UTF-8 -d "${OUTPUT_DIR}" "${SOURCE}"

CLASS_FILE="${OUTPUT_DIR}/org/kix/KixNativeProbe.class"
if [ ! -s "${CLASS_FILE}" ]; then
    echo "KIX: Java 8 classfile was not generated." >&2
    exit 1
fi

echo "KIX: generated Java 8 JNI probe classfile."
