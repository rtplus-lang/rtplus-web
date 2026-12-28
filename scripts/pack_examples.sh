#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECTS_DIR="$ROOT_DIR/examples-projects"
OUT_DIR="$ROOT_DIR/public/examples"

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR"/*.zip

for proj_dir in "$PROJECTS_DIR"/*; do
  [ -d "$proj_dir" ] || continue
  slug="$(basename "$proj_dir")"
  pkg_name="${slug//-/_}"
  pkg_name="rtplus_${pkg_name}"

  cat > "$proj_dir/rt.toml" <<EOF
[package]
name = "${pkg_name}"
version = "0.1.0"
template = "app"

[build]
entry = "src/main.rt"
out_dir = "dist"
js = true

[check]
strict = true

[dev]
port = 8080

[css]
theme = "dark"

[security]
csp = "strict"
EOF

  cat > "$proj_dir/index.html" <<EOF
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>${slug} — RT+ Demo</title>
</head>
<body>
  <div id="app"></div>
  <script type="module" src="./dist/main.start.js"></script>
</body>
</html>
EOF

  cat > "$proj_dir/README.md" <<EOF
# ${slug} (RT+ 0.1.1)

Proyecto de ejemplo listo para ejecutar en tu PC con [RT+](https://rtplus.dev).

## Requisitos
Instala RT+ si aún no lo tienes:
\`\`\`bash
curl -fsSL https://releases.rtplus.dev/install.sh | sh
\`\`\`

## Comandos rápidos
\`\`\`bash
rtplus check --strict src/main.rt
rtplus test src/main.rt
rtplus dev
\`\`\`
Abre \`http://127.0.0.1:8080\` en tu navegador.
EOF

  echo "==> Verificando y probando $slug..."
  (
    cd "$proj_dir"
    rtplus check --strict src/main.rt
    rtplus test src/main.rt
  )

  staging="$(mktemp -d)"
  pkg_root="rtplus-${slug}"
  mkdir -p "$staging/$pkg_root/src"
  cp "$proj_dir/rt.toml" "$staging/$pkg_root/"
  cp "$proj_dir/index.html" "$staging/$pkg_root/"
  cp "$proj_dir/README.md" "$staging/$pkg_root/"
  cp "$proj_dir/src/main.rt" "$staging/$pkg_root/src/"

  (
    cd "$staging"
    zip -rq "$OUT_DIR/rtplus-${slug}.zip" "$pkg_root"
  )
  rm -rf "$staging"
  echo "   empaquetado -> public/examples/rtplus-${slug}.zip"
done

echo "==> Todos los ejemplos empaquetados y verificados en public/examples/."
