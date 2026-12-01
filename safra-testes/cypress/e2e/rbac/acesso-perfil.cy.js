import { PAGINAS } from "../../support/seletores";
describe("Perfil não abre a tela de outro (UC10, CT07, CA04)", () => {
  it("Produtor tentando abrir a tela do ADM não permanece nela", () => {
    cy.login("produtor"); cy.visit(PAGINAS.adm); cy.wait(2000);
    cy.url().should("not.include", "/ADM/adm.html");
  });
  it("Produtor tentando abrir a tela do Analista não permanece nela", () => {
    cy.login("produtor"); cy.visit(PAGINAS.analista); cy.wait(2000);
    cy.url().should("not.include", "/Analista/Analista.html");
  });
});
