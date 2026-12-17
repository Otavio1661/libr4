#!/bin/sh
# Usado nos PROJETOS (nao na lib): baixa um pacote da libr4, confere o SHA256 e copia para o projeto.
# Uso: atualizar-libr4.sh <versao> <perfil> <destino>
#   ex.: atualizar-libr4.sh 2.1.2 casamento public/vendor/libr4
# Precisa de GITLAB_TOKEN (read_api) com acesso ao grupo pacotesr4, curl e tar.
set -eu
VERSAO="${1:?versao}"; PERFIL="${2:?perfil (full, casamento...)}"; DEST="${3:?pasta destino}"
: "${GITLAB_TOKEN:?defina GITLAB_TOKEN}"
BASE="https://gitlab.com/api/v4/projects/pacotesr4%2Flibr4/packages/generic/libr4/$VERSAO"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
ARQ="libr4-$PERFIL-$VERSAO.tar.gz"
curl -fsS -H "PRIVATE-TOKEN: $GITLAB_TOKEN" -o "$TMP/$ARQ" "$BASE/$ARQ"
curl -fsS -H "PRIVATE-TOKEN: $GITLAB_TOKEN" -o "$TMP/SUMS" "$BASE/SHA256SUMS-$VERSAO"
( cd "$TMP" && grep " $ARQ\$" SUMS | sha256sum -c - )
mkdir -p "$DEST"; tar -C "$DEST" -xzf "$TMP/$ARQ"
echo "$VERSAO ($PERFIL)" > "$DEST/VERSAO"
echo "libr4 $VERSAO ($PERFIL) instalada em $DEST"
