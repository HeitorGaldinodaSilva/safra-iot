import { PAGINAS } from "../../support/seletores";
describe("Lavouras do Produtor (UC09)", () => {
  beforeEach(() => cy.login("produtor"));
  it("CT41 - tela de lavouras carrega os talhões da API", () => {
    cy.intercept("GET", "**/produtor/lavouras*").as("lav"); cy.visit(PAGINAS.produtor); cy.contains(/lavouras/i).click();
    cy.wait("@lav").its("response.statusCode").should("eq", 200);
  });
  it("CT42 - exclusão chama DELETE e recebe 204", () => {
    cy.intercept("DELETE", "**/produtor/lavouras/*", { statusCode: 204 }).as("del");
    cy.visit(PAGINAS.produtor); cy.contains(/lavouras/i).click(); cy.contains(/excluir|remover/i).first().click({ force: true });
    cy.get("body").then(($b) => { if ($b.find("button:contains('Excluir')").length > 1) cy.contains("button", /^excluir$/i).last().click(); });
    cy.wait("@del").its("response.statusCode").should("eq", 204);
  });
});
