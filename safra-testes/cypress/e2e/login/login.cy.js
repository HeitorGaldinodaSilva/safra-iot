import { PAGINAS, LOGIN } from "../../support/seletores";
const entrar = (e, s) => { cy.visit(PAGINAS.login); if (e) cy.get(LOGIN.email).type(e); if (s) cy.get(LOGIN.senha).type(s, { log: false }); LOGIN.botao().click(); };

describe("Login (UC01, HU04, CA04)", () => {
  it("CT01 - login válido do Produtor", () => { entrar(Cypress.env("email_produtor"), Cypress.env("senha_produtor")); cy.url({ timeout: 15000 }).should("include", "produtor.html"); });
  it("CT02 - login válido do Analista", () => { entrar(Cypress.env("email_analista"), Cypress.env("senha_analista")); cy.url({ timeout: 15000 }).should("include", "Analista.html"); });
  it("CT03 - login válido do ADM", () => { entrar(Cypress.env("email_adm"), Cypress.env("senha_adm")); cy.url({ timeout: 15000 }).should("include", "adm.html"); });
  it("CT04 - senha incorreta mostra mensagem e permanece no login", () => {
    cy.intercept("POST", "**/login").as("login");
    entrar(Cypress.env("email_produtor"), "senha-errada-xyz");
    cy.wait("@login").its("response.statusCode").should("eq", 401);
    cy.contains(/senha incorreta/i); cy.url().should("include", "login.html");
  });
  it("CT05 - campos vazios são recusados", () => {
    entrar("", ""); cy.contains(/digite seu e-mail/i); cy.url().should("include", "login.html");
    cy.reload(); entrar("a@b.com", ""); cy.contains(/digite sua senha/i);
  });
});
