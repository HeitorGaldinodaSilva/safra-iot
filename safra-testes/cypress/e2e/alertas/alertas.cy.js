import { PAGINAS } from "../../support/seletores";
describe("Alertas do Produtor (UC06, HU06, CA06)", () => {
  beforeEach(() => cy.login("produtor"));
  const abrir = () => { cy.visit(PAGINAS.produtor); cy.contains(/alertas/i).click(); };
  it("CT30 - tela de alertas carrega", () => { abrir(); cy.contains(/alerta/i); });
  it("CT31 - leitura fora do limite gera alerta com valor", () => { cy.mockLeitura("leitura-alta"); abrir(); cy.contains(/45/); });
  it("CT32 - leitura normal não gera alerta de clima crítico", () => { cy.mockLeitura("leitura-normal"); abrir(); cy.contains(/temperatura (alta|elevada)|calor extremo/i).should("not.exist"); });
});
