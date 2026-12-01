import { PAGINAS } from "../../support/seletores";
describe("Lotes de exportação (UC09)", () => {
  it("CT43 - tela de exportação carrega lotes e destinos", () => {
    cy.login("produtor"); cy.intercept("GET", "**/produtor/exportacao*").as("exp");
    cy.visit(PAGINAS.produtor); cy.contains(/exporta/i).click();
    cy.wait("@exp").its("response.statusCode").should("eq", 200);
  });
});
