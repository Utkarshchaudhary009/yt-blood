#!/bin/sh
set -eu

REPO="Utkarshchaudhary009/yt-blood"
VERSION="${YT_BLOOD_VERSION:-nightly}"
INSTALL_DIR="${YT_BLOOD_INSTALL_DIR:-$HOME/.local/bin}"

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Linux) os_name="linux" ;;
  Darwin) os_name="macos" ;;
  *)
    echo "error: unsupported OS '$OS' (supported: Linux, Darwin)" >&2
    exit 1
    ;;
esac

case "$ARCH" in
  x86_64|amd64) arch_name="x86_64" ;;
  arm64|aarch64) arch_name="arm64" ;;
  *)
    echo "error: unsupported architecture '$ARCH' (supported: x86_64, arm64)" >&2
    exit 1
    ;;
esac

TARGET="${os_name}-${arch_name}"
case "$TARGET" in
  linux-x86_64|macos-arm64) ;;
  *)
    echo "error: no prebuilt standalone binary for '$TARGET' yet; build from source with Blood." >&2
    exit 1
    ;;
esac

ARCHIVE="yt-blood-${TARGET}.tar.gz"
BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

echo "Downloading ${ARCHIVE} (${VERSION})..."
curl -fsSL "${BASE_URL}/${ARCHIVE}" -o "${TMP_DIR}/${ARCHIVE}"
curl -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"

if command -v sha256sum >/dev/null 2>&1; then
  (cd "$TMP_DIR" && grep "  ${ARCHIVE}\$" SHA256SUMS.txt | sha256sum -c -)
elif command -v shasum >/dev/null 2>&1; then
  (cd "$TMP_DIR" && grep "  ${ARCHIVE}\$" SHA256SUMS.txt | shasum -a 256 -c -)
else
  echo "error: need sha256sum or shasum to verify download checksum" >&2
  exit 1
fi

tar -C "$TMP_DIR" -xzf "${TMP_DIR}/${ARCHIVE}"
mkdir -p "$INSTALL_DIR"
install -m 0755 "${TMP_DIR}/yt-blood-${TARGET}/yt-blood" "${INSTALL_DIR}/yt-blood"

echo "Installed ${INSTALL_DIR}/yt-blood ($("${INSTALL_DIR}/yt-blood" --version))"
case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    echo "note: add '${INSTALL_DIR}' to your PATH to run 'yt-blood' directly." >&2
    ;;
esac
