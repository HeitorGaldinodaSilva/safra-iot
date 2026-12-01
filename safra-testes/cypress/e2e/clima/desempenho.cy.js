import { PAGINAS } from "../../support/seletores";
describe("Desempenho (RNF06, CA01)", () => {
  it("CT50 - tela inicial do Produtor carrega em até 3 s", () => {
    cy.login("produtor");
    cy.visit(PAGINAS.produtor, { onBeforeLoad: (w) => (w.__t0 = w.performance.now()) });
    cy.window().then((w) => { const nav = w.performance.getEntriesByType("navigation")[0]; expect(nav.loadEventEnd, "loadEventEnd (ms)").to.be.lessThan(3000); });
  });
});
