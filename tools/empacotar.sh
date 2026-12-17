#!/bin/sh
# Gera os pacotes de uma versao: completo + um por perfil (tools/perfis/*.txt).
# Uso: tools/empacotar.sh <versao> <pasta-de-saida>      (precisa de php)
set -eu
VERSAO="${1:?versao (ex.: 2.1.2)}"; OUT="${2:?pasta de saida}"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"; cd "$RAIZ"
mkdir -p "$OUT"; TMP="$(mktemp -d)"

php tools/build.php --out="$TMP/full" >/dev/null
cp dist/modules/preview.min.js "$TMP/full/preview.min.js"
tar -C "$TMP/full" -czf "$OUT/libr4-full-$VERSAO.tar.gz" .

for p in tools/perfis/*.txt; do
  nome="$(basename "$p" .txt)"; mods="$(tr -d ' \n' < "$p")"
  php tools/build.php --modules="$mods" --out="$TMP/$nome" >/dev/null
  cp dist/modules/preview.min.js "$TMP/$nome/preview.min.js"   # pagina de previa (R4.preview.listen), standalone
  tar -C "$TMP/$nome" -czf "$OUT/libr4-$nome-$VERSAO.tar.gz" .
done
( cd "$OUT" && sha256sum libr4-*-"$VERSAO".tar.gz > "SHA256SUMS-$VERSAO" )
rm -rf "$TMP"; ls -la "$OUT"
