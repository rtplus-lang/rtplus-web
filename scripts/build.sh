#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> 1. Limpiando dist/..."
rm -rf dist

echo "==> 2. Verificación estricta de tipos y CSS..."
rtplus check --strict src/main.rt
rtplus check --strict src/modules/examples_app.rt

echo "==> 3. Ejecutando pruebas automatizadas..."
rtplus test src/main.rt
rtplus test src/modules/examples_app.rt

echo "==> 4. Compilando build release con precompresión gzip..."
rtplus build --release --gzip

echo "==> 5. Pre-renderizando rutas SSR para Cloudflare Pages..."
TEMPLATE_BAK="$(mktemp)"
cp dist/index.html "$TEMPLATE_BAK"

ROUTES=(
  "/"
  "/docs"
  "/docs/inicio"
  "/docs/lenguaje"
  "/docs/arquitectura"
  "/docs/interfaces"
  "/docs/gestion"
  "/docs/pruebas"
  "/docs/js-interop"
  "/docs/seguridad"
  "/docs/despliegue"
  "/docs/migracion"
  "/stdlib"
  "/ejemplos"
  "/cli"
  "/comunidad"
)

for route in "${ROUTES[@]}"; do
  if [ "$route" = "/" ]; then
    out_file="dist/index.html"
  else
    mkdir -p "dist${route}"
    out_file="dist${route}/index.html"
  fi
  rtplus prerender src/main.rt --route "$route" --template "$TEMPLATE_BAK" -o "$out_file"
  echo "   prerendered $route -> $out_file"
done

rm -f "$TEMPLATE_BAK"

echo "==> 6. Verificando artefactos requeridos para Cloudflare Pages..."
for req in \
  "dist/index.html" \
  "dist/_headers" \
  "dist/_redirects" \
  "dist/styles.css" \
  "dist/main.wasm" \
  "dist/main.wasm.gz" \
  "dist/main.mjs" \
  "dist/main.start.js" \
  "dist/logo/icono.svg" \
  "dist/fonts/inter-latin.woff2" \
  "dist/fonts/jetbrains-mono-latin.woff2" \
  "dist/editors/rtplus.vsix" \
  "dist/editors/rt-mode.el" \
  "dist/chunks/rt-shell.mjs" \
  "dist/chunks/manifest.json" \
  "dist/chunks/examples.wasm" \
  "dist/chunks/examples.mjs" \
  "dist/sitemap.xml" \
  "dist/robots.txt" \
  "dist/llms.txt" \
  "dist/manual/Como-programar-en-RT+.pdf" \
  "dist/examples/rtplus-01-tareas-mvu.zip" \
  "dist/examples/rtplus-12-webgl-3d.zip"; do
  if [ ! -f "$req" ]; then
    echo "ERROR: falta archivo requerido: $req" >&2
    exit 1
  fi
done

echo "==> 7. Estadísticas de compilación:"
rtplus stats src/main.rt
echo "==> Build completo listo en dist/."
