#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ACCOUNT_ID="${CLOUDFLARE_ACCOUNT_ID:-7346971262a1d447bd4210e2961aa74b}"
BUCKET="${RTPLUS_R2_BUCKET:-rtplus-releases}"
VERSION="${1:-0.1.0}"
BIN_PATH="${RTPLUS_BIN:-/home/jlhernandez/Proyectos/rtplus/target/release/rtplus}"
TARGET="x86_64-unknown-linux-gnu"
ARCHIVE="rtplus-${VERSION}-${TARGET}.tar.gz"

if [ ! -x "$BIN_PATH" ]; then
  echo "ERROR: no existe el binario ejecutable en $BIN_PATH" >&2
  exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

cp "$BIN_PATH" "$STAGE/rtplus"
chmod 0755 "$STAGE/rtplus"
tar -C "$STAGE" -czf "$STAGE/$ARCHIVE" rtplus

(
  cd "$STAGE"
  sha256sum "$ARCHIVE" > SHA256SUMS
)

printf '%s\n' "$VERSION" > "$STAGE/latest"

echo "==> Subiendo release v${VERSION} al bucket R2 '${BUCKET}'..."
CLOUDFLARE_ACCOUNT_ID="$ACCOUNT_ID" WRANGLER_HIDE_BANNER=true npx wrangler r2 object put "${BUCKET}/v${VERSION}/${ARCHIVE}" \
  --file="$STAGE/$ARCHIVE" --content-type="application/gzip" --remote

CLOUDFLARE_ACCOUNT_ID="$ACCOUNT_ID" WRANGLER_HIDE_BANNER=true npx wrangler r2 object put "${BUCKET}/v${VERSION}/SHA256SUMS" \
  --file="$STAGE/SHA256SUMS" --content-type="text/plain; charset=utf-8" --remote

CLOUDFLARE_ACCOUNT_ID="$ACCOUNT_ID" WRANGLER_HIDE_BANNER=true npx wrangler r2 object put "${BUCKET}/latest" \
  --file="$STAGE/latest" --content-type="text/plain; charset=utf-8" --remote

CLOUDFLARE_ACCOUNT_ID="$ACCOUNT_ID" WRANGLER_HIDE_BANNER=true npx wrangler r2 object put "${BUCKET}/install.sh" \
  --file="$ROOT_DIR/scripts/install.sh" --content-type="text/x-shellscript; charset=utf-8" --remote

echo "==> Release v${VERSION} publicado en R2 (${BUCKET})."
