import { PAGINAS, LOGIN } from "./seletores";

// Login pela tela, com cache de sessão por perfil (cy.session).
Cypress.Commands.add("login", (perfil) => {
  const email = Cypress.env(`email_${perfil}`), senha = Cypress.env(`senha_${perfil}`);
  cy.session(["safra", perfil], () => {
    cy.visit(PAGINAS.login);
    cy.get(LOGIN.email).clear().type(email);
    cy.get(LOGIN.senha).clear().type(senha, { log: false });
    LOGIN.botao().click();
    cy.url({ timeout: 15000 }).should("not.include", "login.html");
  });
});

// Mock de resposta com leitura do ESP32 (fixtures).
Cypress.Commands.add("mockLeitura", (fixture, minutosAtras = 1) => {
  cy.fixture(fixture).then((l) => {
    l.data_hora = new Date(Date.now() - minutosAtras * 60000).toISOString();
    cy.intercept("GET", "**/api/leituras/ultima*", { statusCode: 200, body: l }).as("ultima");
  });
});
