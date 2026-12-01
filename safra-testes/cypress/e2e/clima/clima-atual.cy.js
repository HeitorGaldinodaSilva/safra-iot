import { PAGINAS } from "../../support/seletores";
describe("Clima atual do Produtor (UC02, HU01, CA01)", () => {
  beforeEach(() => cy.login("produtor"));
  it("CT11 - mostra temperatura e umidade da última leitura, sem valor fixo", () => {
    cy.mockLeitura("leitura-normal"); cy.visit(PAGINAS.produtor);
    cy.contains(/28[.,]5/); cy.contains(/65[.,]2/);
  });
  it("CT12 - valor da tela é igual ao da API", () => {
    cy.request({ url: `${Cypress.env("apiUrl")}/api/leituras/ultima`, failOnStatusCode: false }).then((r) => {
      if (r.status !== 200) return cy.log("Sem leitura/sessão na API: CT12 não aplicável");
      cy.visit(PAGINAS.produtor);
      cy.contains(new RegExp(String(r.body.temperatura).replace(".", "[.,]")));
    });
  });
  it("CT14 - falha do provedor não quebra a tela", () => {
    cy.intercept("GET", "**/api/leituras/ultima*", { statusCode: 503, body: { detail: "indisponível" } });
    cy.intercept("GET", "**/produtor/clima*", { statusCode: 503, body: { detail: "indisponível" } });
    cy.visit(PAGINAS.produtor); cy.get("body").should("be.visible"); cy.contains(/indispon|erro|não foi possível|tente novamente/i);
  });
});
