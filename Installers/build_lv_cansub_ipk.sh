#!/usr/bin/env bash
# End-to-end build for the lv_cansub_ipk LabVIEW RT package.
#
# Workflow:
#   1. Copy the checked-in IPK template into a staging directory
#   2. Normalize text files to LF line endings for Linux/RT
#   3. Create the .ipk archive with opkg-build and move it to Installers/output/
#
# The shared library is libcansub_codec.so from src/CANsub/c_client/c_functions
# (make). The package stores it as libcansub_codec.so.<version>, with version
# taken from CSB_VERSION in cansub_codec.h. Set SO_SOURCE to copy from another
# path. The certificate is taken from src/CANsub/common/cansub_root_cert.crt.
#
# Uses Installers/opkg-utils/opkg-build when opkg-build is not installed system-wide.
# Requires binutils (ar), tar, gzip, and python3.
#
# Usage:
#   bash Installers/build_lv_cansub_ipk.sh
#
# Override the shared library source path:
#   SO_SOURCE=/path/to/libcansub_codec.so bash Installers/build_lv_cansub_ipk.sh
#
# On Windows, prefer Installers/build_lv_cansub_ipk.bat which invokes this
# script through WSL.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
IPK_TEMPLATE="${SCRIPT_DIR}/lv_cansub_ipk"
STAGING_DIR="${SCRIPT_DIR}/staging/lv_cansub_ipk"
OUTPUT_DIR="${SCRIPT_DIR}/output"
BUILD_IPK="${SCRIPT_DIR}/build_ipk.sh"
CODEC_DIR="${REPO_ROOT}/src/CANsub/c_client/c_functions"
CODEC_H="${CODEC_DIR}/cansub_codec.h"
HEX="$(sed -n 's/^#define CSB_VERSION[[:space:]]*0x\([0-9A-Fa-f][0-9A-Fa-f]*\).*/\1/p' "${CODEC_H}" | head -n 1)"
if [[ -z "${HEX}" ]]; then
  echo "Error: CSB_VERSION not found in ${CODEC_H}" >&2
  exit 1
fi
VER_NUM=$((16#${HEX}))
VERSION="$(( (VER_NUM >> 16) & 255 )).$(( (VER_NUM >> 8) & 255 )).$(( VER_NUM & 255 ))"
SO_NAME="libcansub_codec.so.${VERSION}"
CERT_NAME="cansub_root_cert.crt"
TEMPLATE_SO="${IPK_TEMPLATE}/usr/lib/cif/${SO_NAME}"
STAGING_LIB_DIR="${STAGING_DIR}/usr/lib/cif"
STAGING_SO="${STAGING_LIB_DIR}/${SO_NAME}"
BUILT_SO="${CODEC_DIR}/libcansub_codec.so"
CERT_SOURCE="${REPO_ROOT}/src/CANsub/common/${CERT_NAME}"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required for line-ending normalization" >&2
  exit 1
fi

if ! command -v ar >/dev/null 2>&1; then
  echo "Error: ar not found. Install binutils (e.g. apt install binutils)." >&2
  exit 1
fi

BUNDLED_OPKG_BUILD="${SCRIPT_DIR}/opkg-utils/opkg-build"
if ! command -v opkg-build >/dev/null 2>&1 && [[ ! -f "${BUNDLED_OPKG_BUILD}" ]]; then
  echo "Error: opkg-build not found and bundled script missing at ${BUNDLED_OPKG_BUILD}" >&2
  exit 1
fi

if [[ ! -d "${IPK_TEMPLATE}" ]]; then
  echo "Error: IPK template not found at ${IPK_TEMPLATE}" >&2
  exit 1
fi

if [[ -n "${SO_SOURCE:-}" ]]; then
  if [[ ! -f "${SO_SOURCE}" ]]; then
    echo "Error: SO_SOURCE is set but file not found: ${SO_SOURCE}" >&2
    exit 1
  fi
elif [[ ! -f "${TEMPLATE_SO}" ]]; then
  if [[ -f "${BUILT_SO}" ]]; then
    SO_SOURCE="${BUILT_SO}"
    echo "Using shared library from codec build: ${SO_SOURCE}" >&2
  else
    echo "Error: Shared library not found at ${TEMPLATE_SO}" >&2
    echo "Build it, or pass SO_SOURCE:" >&2
    echo "  cd src/CANsub/c_client/c_functions && make" >&2
    echo "  SO_SOURCE=${BUILT_SO} bash $0" >&2
    exit 1
  fi
fi

if [[ ! -f "${CERT_SOURCE}" ]]; then
  echo "Error: Certificate not found at ${CERT_SOURCE}" >&2
  exit 1
fi

echo "Staging IPK template..."
rm -rf "${SCRIPT_DIR}/staging"
mkdir -p "${STAGING_DIR}"
cp -a "${IPK_TEMPLATE}/." "${STAGING_DIR}/"

mkdir -p "${STAGING_LIB_DIR}"
if [[ -n "${SO_SOURCE:-}" ]]; then
  echo "Copying ${SO_SOURCE}..."
  cp -L "${SO_SOURCE}" "${STAGING_SO}"
fi
echo "Copying ${CERT_SOURCE}..."
cp -L "${CERT_SOURCE}" "${STAGING_LIB_DIR}/${CERT_NAME}"

# Package version tracks CSB_VERSION in cansub_codec.h.
sed -i "s/^Version: .*/Version: ${VERSION}/" "${STAGING_DIR}/CONTROL/control"

if [[ ! -f "${STAGING_SO}" ]]; then
  echo "Error: Staged shared library not found at ${STAGING_SO}" >&2
  exit 1
fi

echo "Normalizing line endings to LF..."
python3 "${SCRIPT_DIR}/normalize_ipk_line_endings.py" "${STAGING_DIR}"

echo "Building IPK..."
OUTPUT_PARENT="$(dirname "${STAGING_DIR}")"
IPK_PATH="$(
  bash "${BUILD_IPK}" "${STAGING_DIR}" "${OUTPUT_PARENT}"
)"

mkdir -p "${OUTPUT_DIR}"
FINAL_IPK="${OUTPUT_DIR}/$(basename "${IPK_PATH}")"
mv -f "${IPK_PATH}" "${FINAL_IPK}"

echo "Successfully created ${FINAL_IPK}"
