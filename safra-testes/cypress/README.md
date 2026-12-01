# Cypress
Specs por funcionalidade em `e2e/` (login, rbac, clima, status, alertas, relatorios, usuarios, previsoes, lavouras, exportacao), massa em `fixtures/`, comandos em `support/` (`cy.login(perfil)`, `cy.mockLeitura(fixture, minutosAtras)`), seletores centralizados em `support/seletores.js`. Evidências em `evidencias/`.
Executar: `npx cypress open` (interativo) ou `npm run test:ui`.
