import { PAGINAS } from "../../support/seletores";
describe("Tempo desde a última leitura (HU10, CA10)", () => {
  it("CT15 - o contador atualiza sem recarregar a página", () => {
    cy.login("analista"); cy.clock(Date.now(), ["setInterval", "setTimeout", "Date"]);
    cy.mockLeitura("leitura-normal", 1); cy.visit(PAGINAS.analista);
    cy.contains(/dados/i).click(); cy.get("body").invoke("text").then((antes) => {
      cy.tick(5 * 60 * 1000); cy.get("body").invoke("text").should("not.eq", antes);
    });
  });
});
