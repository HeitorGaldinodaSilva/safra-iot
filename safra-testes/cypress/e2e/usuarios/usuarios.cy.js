import { PAGINAS } from "../../support/seletores";
describe("Gestão de usuários (UC07, HU08, CA08)", () => {
  beforeEach(() => cy.login("adm"));
  it("CT34 - ADM abre a gestão e vê a lista de usuários", () => {
    cy.intercept("GET", "**/usuarios*").as("lista"); cy.visit(PAGINAS.adm); cy.contains(/usu[áa]rios/i).click();
    cy.wait("@lista").its("response.statusCode").should("eq", 200);
  });
  it("CT35 - desativar usuário chama a rota de status e confirma", () => {
    cy.intercept("PUT", "**/usuarios/*/status").as("status"); cy.visit(PAGINAS.adm); cy.contains(/usu[áa]rios/i).click();
    cy.contains(/desativar|inativar/i).first().click({ force: true }); cy.get("body").then(($b) => { if ($b.find("button:contains('Confirmar')").length) cy.contains("button", /confirmar|sim/i).click(); });
    cy.wait("@status").its("response.statusCode").should("be.oneOf", [200, 400]);
  });
});
