#!/usr/bin/env sh
set -eu

# Instalador oficial de RT+ (https://rtplus.dev)
# Uso: curl -fsSL https://releases.rtplus.dev/install.sh | sh

BASE_URL="${RTPLUS_RELEASES_URL:-https://releases.rtplus.dev}"
INSTALL_DIR="${RTPLUS_INSTALL_DIR:-$HOME/.local/bin}"
VERSION="${RTPLUS_VERSION:-}"

say() {
    printf '%s\n' "$*"
}

err() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || err "se requiere '$1' instalado para continuar"
}

detect_target() {
    os="$(uname -s)"
    arch="$(uname -m)"

    case "$os" in
        Linux)
            case "$arch" in
                x86_64|amd64)
                    printf 'x86_64-unknown-linux-gnu'
                    ;;
                *)
                    err "arquitectura Linux '$arch' sin binario precompilado todavía. Compila desde fuente con Cargo (https://rtplus.dev/docs/inicio)."
                    ;;
            esac
            ;;
        Darwin)
            case "$arch" in
                arm64|aarch64)
                    printf 'aarch64-apple-darwin'
                    ;;
                x86_64)
                    printf 'x86_64-apple-darwin'
                    ;;
                *)
                    err "arquitectura macOS '$arch' sin binario precompilado todavía."
                    ;;
            esac
            ;;
        *)
            err "sistema '$os' ($arch) sin binario precompilado todavía. Compila desde fuente con Cargo (https://rtplus.dev/docs/inicio)."
            ;;
    esac
}

verify_sha256() {
    file_path="$1"
    sums_path="$2"
    archive_name="$3"

    expected="$(awk -v name="$archive_name" '$2 == name { print $1; exit }' "$sums_path")"
    [ -n "$expected" ] || err "no se encontró suma SHA-256 para $archive_name"

    if command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$file_path" | awk '{ print $1 }')"
    elif command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$file_path" | awk '{ print $1 }')"
    else
        err "no se encontró 'sha256sum' ni 'shasum' para verificar la descarga"
    fi

    [ "$expected" = "$actual" ] || err "falló la verificación SHA-256 ($expected != $actual)"
}

main() {
    need_cmd curl
    need_cmd tar
    need_cmd uname

    if [ -z "$VERSION" ]; then
        VERSION="$(curl -fsSL "${BASE_URL}/latest" | tr -d '[:space:]')"
    fi
    [ -n "$VERSION" ] || err "no se pudo determinar la última versión"

    target="$(detect_target)"
    archive="rtplus-${VERSION}-${target}.tar.gz"
    url_archive="${BASE_URL}/v${VERSION}/${archive}"
    url_sums="${BASE_URL}/v${VERSION}/SHA256SUMS"

    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT INT TERM

    say "==> Descargando RT+ v${VERSION} (${target})..."
    curl -fsSL "$url_archive" -o "${tmpdir}/${archive}"
    curl -fsSL "$url_sums" -o "${tmpdir}/SHA256SUMS"

    say "==> Verificando integridad SHA-256..."
    verify_sha256 "${tmpdir}/${archive}" "${tmpdir}/SHA256SUMS" "$archive"

    tar -xzf "${tmpdir}/${archive}" -C "$tmpdir"
    [ -x "${tmpdir}/rtplus" ] || err "el paquete no contiene el ejecutable 'rtplus'"

    mkdir -p "$INSTALL_DIR"
    cp "${tmpdir}/rtplus" "${INSTALL_DIR}/rtplus"
    chmod 0755 "${INSTALL_DIR}/rtplus"

    say "==> Instalado en ${INSTALL_DIR}/rtplus"
    "${INSTALL_DIR}/rtplus" --version || true

    case ":${PATH}:" in
        *":${INSTALL_DIR}:"*) ;;
        *)
            say ""
            say "Añade esta línea a tu ~/.bashrc o ~/.zshrc para usar 'rtplus' desde cualquier carpeta:"
            say "  export PATH=\"${INSTALL_DIR}:\$PATH\""
            ;;
    esac
}

main "$@"
