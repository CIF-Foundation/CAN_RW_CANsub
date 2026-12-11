#!/bin/sh
# Build lv-cansub .deb from Installers/lv_cansub_deb using dpkg-deb.
#
# Stages under /tmp before packaging so DEBIAN permissions can be set correctly
# (dpkg-deb rejects 0777 on Windows/WSL drvfs mounts where chmod is ignored).
#
# Usage (from repo or Installers):
#   bash Installers/build_deb.sh
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)
PKG_ROOT="${SCRIPT_DIR}/lv_cansub_deb"
CODEC_DIR="${REPO_ROOT}/src/CANsub/c_client/c_functions"
CODEC_H="${CODEC_DIR}/cansub_codec.h"
HEX=$(sed -n 's/^#define CSB_VERSION[[:space:]]*0x\([0-9A-Fa-f][0-9A-Fa-f]*\).*/\1/p' "${CODEC_H}" | head -n 1)
if [ -z "${HEX}" ]; then
  echo "Error: CSB_VERSION not found in ${CODEC_H}" >&2
  exit 1
fi
VER_NUM=$(printf '%d' "0x${HEX}")
MAJOR=$(( (VER_NUM >> 16) & 255 ))
MINOR=$(( (VER_NUM >> 8) & 255 ))
PATCH=$(( VER_NUM & 255 ))
VERSION="${MAJOR}.${MINOR}.${PATCH}"
SO_NAME="libcansub_codec.so.${VERSION}"
CERT_SOURCE="${REPO_ROOT}/src/CANsub/common/cansub_root_cert.crt"
if [ -n "${SO_SOURCE:-}" ]; then
  SO_FILE="${SO_SOURCE}"
elif [ -f "${CODEC_DIR}/libcansub_codec.so" ]; then
  SO_FILE="${CODEC_DIR}/libcansub_codec.so"
elif [ -f "${PKG_ROOT}/usr/lib/cif/${SO_NAME}" ]; then
  SO_FILE="${PKG_ROOT}/usr/lib/cif/${SO_NAME}"
else
  SO_FILE="${CODEC_DIR}/libcansub_codec.so"
fi

if [ ! -f "${SO_FILE}" ]; then
  echo "Error: Shared library not found at ${SO_FILE}" >&2
  echo "Build it with: cd src/CANsub/c_client/c_functions && make" >&2
  exit 1
fi
if [ ! -f "${CERT_SOURCE}" ]; then
  echo "Error: Certificate not found at ${CERT_SOURCE}" >&2
  exit 1
fi

if [ ! -d "${PKG_ROOT}/DEBIAN" ]; then
  echo "Error: package root not found at ${PKG_ROOT}" >&2
  exit 1
fi

PKG_VERSION="${VERSION}"

STAGING=$(mktemp -d)
cleanup() {
  rm -rf "${STAGING}"
}
trap cleanup EXIT

echo "Staging package tree..."
cp -a "${PKG_ROOT}/." "${STAGING}/"
mkdir -p "${STAGING}/usr/lib/cif"
cp -L "${SO_FILE}" "${STAGING}/usr/lib/cif/${SO_NAME}"
cp -L "${CERT_SOURCE}" "${STAGING}/usr/lib/cif/cansub_root_cert.crt"
sed -i "s/^Version: .*/Version: ${VERSION}/" "${STAGING}/DEBIAN/control"
cd "${STAGING}"

find . -name '.gitkeep' -type f -delete

chmod 755 DEBIAN
chmod 644 DEBIAN/control
for script in DEBIAN/preinst DEBIAN/postinst DEBIAN/prerm DEBIAN/postrm; do
  if [ -f "${script}" ]; then
    chmod 755 "${script}"
  fi
done

OUTPUT_DIR="${SCRIPT_DIR}/output"
mkdir -p "${OUTPUT_DIR}"
BUILT="${SCRIPT_DIR}/lv-cansub.${PKG_VERSION}.deb"
echo "Building ${BUILT}..."
dpkg-deb --build --root-owner-group . "${BUILT}"
OUTPUT="${OUTPUT_DIR}/lv-cansub.${PKG_VERSION}.deb"
mv -f "${BUILT}" "${OUTPUT}"

echo "Successfully created ${OUTPUT}"
