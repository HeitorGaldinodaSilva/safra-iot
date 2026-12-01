#!/usr/bin/env bash
# Monta a pasta "site/" publicada pelo Render (Static Site):
#   - copia o Frontend para site/Frontend (o login redireciona para /Frontend/...)
#   - gera Frontend/config.js com as URLs das APIs (variáveis de ambiente do provedor)
#   - cria site/index.html que leva direto para a tela de login
set -euo pipefail
: "${NODE_API_URL:?defina NODE_API_URL (URL publica da API Node)}"
: "${FASTAPI_URL:?defina FASTAPI_URL (URL publica da API FastAPI)}"

rm -rf site && mkdir -p site
cp -r Frontend site/Frontend
rm -f site/Frontend/Login/img.zip

cat > site/Frontend/config.js <<JS
window.SAFRA_API_NODE = "${NODE_API_URL%/}";
window.SAFRA_API_ANALISTA = "${FASTAPI_URL%/}";
JS

cat > site/index.html <<'HTML'
<!doctype html><meta charset="utf-8"><meta http-equiv="refresh" content="0; url=/Frontend/Login/login.html">
<title>Safra</title><a href="/Frontend/Login/login.html">Entrar no Safra</a>
HTML
echo "site/ gerado (Node=${NODE_API_URL%/} | FastAPI=${FASTAPI_URL%/})"
