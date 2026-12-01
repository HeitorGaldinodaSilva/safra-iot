# Safra – automação de testes (2ª AV)

UI com **Cypress**, API com **Postman + Newman**, mais 2 scripts Node. Cada Caso de Teste (CT) do dossiê aponta para um destes arquivos.

## Pré-requisitos
- Node 18+ e o sistema no ar: **Node** (`cd Backend && node index.js`, porta 3001), **FastAPI** (`cd Backend && uvicorn app.main:app --port 8000`), **MySQL** e o **frontend** (Live Server na raiz do projeto, porta 5500).
- Usuários de teste de cada perfil (Produtor, Analista, ADM) e, se possível, um usuário inativo e um com 2FA.

## Instalação
```bash
cd safra-testes
npm install
copy cypress.env.example.json cypress.env.json     # (Windows)  preencha e-mails, senhas e api_key
```
Abra `api/local.postman_environment.json` e preencha as variáveis (ou importe no Postman).

## Execução
| Comando | O que roda | Evidência gerada |
|---|---|---|
| `npm run test:ui` | Todos os specs Cypress | `cypress/evidencias/` (vídeos e screenshots) |
| `npm run test:api` | Coleção Newman (pastas 01 a 07) | `api/relatorios/newman-html.html` e `newman-junit.xml` |
| `npm run test:api:dados` | CT23 e CT24 com massa de dados (CSV) | `api/relatorios/newman-borda.html`, `newman-deviceid.html` |
| `npm run test:seguranca` | CT48 (hash de senha) e CT49 (pacote sem .env) | saída do terminal (print) |
| `npm run test:otp` / `test:idor` | CT09 e CT46 (scripts de `seguranca/testes`) | `seguranca/evidencias/` |

Se o frontend estiver em outra porta: `set CYPRESS_BASE_URL=http://127.0.0.1:PORTA` antes do comando.

## Ajustes esperados na primeira execução
Os seletores e rotas das telas ficam em `cypress/support/seletores.js`. Alguns specs usam textos da tela (`cy.contains`); se uma tela usar outra palavra, ajuste ali. Falha por seletor **não** é defeito do sistema: confira o vídeo antes de registrar.

## Resultados esperados (previsão pela análise do código)
CT23, CT27, CT38, CT47, CT48 e CT49 devem **reprovar** (defeitos Q14, Q16, Q06, Q02, Q01 e Q08 do dossiê). Os demais devem aprovar; CT06 e CT08–CT10 ficam **bloqueados** se não houver usuário inativo/com 2FA configurado.
