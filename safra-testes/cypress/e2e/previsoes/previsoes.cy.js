import { PAGINAS } from "../../support/seletores";
describe("Previsões e modelos (UC08, HU09, CA09)", () => {
  it("CT38 - previsão traz rótulo Real ou Simulado e data de cálculo", () => {
    cy.login("analista"); cy.visit(PAGINAS.analista); cy.contains(/previs[õo]es/i).click();
    cy.contains(/real|simulado/i); cy.contains(/calculad|atualizad|\d{2}\/\d{2}\/\d{4}/i);
  });
});
