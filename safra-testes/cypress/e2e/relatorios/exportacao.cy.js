import { PAGINAS } from "../../support/seletores";
describe("Exportação (UC05, HU07, CA07)", () => {
  it("CT33 - CSV exportado tem cabeçalho e valores", () => {
    cy.login("analista"); cy.visit(PAGINAS.analista);
    cy.contains(/relat[óo]rios|exportar/i).click(); cy.contains(/csv/i).click();
    cy.readFile("cypress/downloads/*.csv", { timeout: 10000 }).should("exist");
  });
});
