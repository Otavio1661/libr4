#!/bin/sh
# Atualiza a cópia da lib no site de testes (vitrine): src + dist. Uso: tools/publicar-vitrine.sh [pasta-do-base-projetos]
# Rode depois de `php tools/build.php`. Demos ficam em public/showcase/demos do site.
set -eu
LIB="$(cd "$(dirname "$0")/.." && pwd)"; SITE="${1:-$HOME/dev/base-projetos-src}"
[ -d "$SITE/public/libr4" ] || { echo "não achei $SITE/public/libr4" >&2; exit 1; }
rsync -a --delete --exclude dist "$LIB/src/" "$SITE/public/libr4/"
# carimba cada parts/*.css com o resumo do conteúdo: sem isso CDN e navegador ficam 7 dias com o CSS antigo
for f in "$SITE"/public/libr4/parts/*.css; do
  n="$(basename "$f")"; h="$(md5sum "$f" | cut -c1-10)"
  sed -i -E "s#(parts/$n)(\\?v=[^')]*)?#\\1?v=$h#" "$SITE/public/libr4/libr4.css"
done
rsync -a --delete "$LIB/dist/" "$SITE/public/libr4/dist/"
grep -m1 -o "version: '[^']*'" "$SITE/public/libr4/core.js"
