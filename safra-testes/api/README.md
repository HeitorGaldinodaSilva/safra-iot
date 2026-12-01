# API – Postman + Newman
- `Safra_API.postman_collection.json`: pastas 01_Auth, 02_2FA, 03_Leituras, 04_Usuarios, 05_Modelos_Colheita, 06_Produtor, 07_Seguranca.
- `Safra_API_dados.postman_collection.json`: CT23 (faixas) e CT24 (device_id) com `dados/*.csv`.
- `local.postman_environment.json`: variáveis (URLs, chave do ESP32, usuários). **Não vai no ZIP de entrega.**
- Os logins (pasta 01) guardam `token_produtor`, `token_analista` e `token_adm` no environment; as demais pastas os usam. Rode sempre a coleção inteira, na ordem.
- Validações: status HTTP, corpo e estrutura do JSON, autenticação (401), autorização (403), regras de negócio e cenários positivos/negativos.
- Relatórios em `relatorios/`.
