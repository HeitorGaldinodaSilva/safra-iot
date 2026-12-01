import { PAGINAS } from "../../support/seletores";
describe("Gráficos de clima (HU02, CA02)", () => {
  beforeEach(() => cy.login("produtor"));
  it("CT13 - gráficos são desenhados e, sem leituras, há mensagem clara", () => {
    cy.visit(PAGINAS.produtor); cy.contains(/relat[óo]rios/i).click(); cy.contains(/clima/i).click();
    cy.get("canvas, svg").should("exist");
  });
  it("CT13b - sem leituras mostra mensagem", () => {
    cy.fixture("vazio").then((v) => cy.intercept("GET", "**/api/leituras?*", { body: v }));
    cy.visit(PAGINAS.produtor); cy.contains(/relat[óo]rios/i).click(); cy.contains(/clima/i).click();
    cy.contains(/sem (dados|leituras)|nenhuma leitura|sem informa/i);
  });
});
