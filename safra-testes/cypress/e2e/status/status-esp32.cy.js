import { PAGINAS } from "../../support/seletores";
describe("Status do ESP32 (UC03, HU03, CA03)", () => {
  beforeEach(() => cy.login("adm"));
  it("CT16 - ESP32 aparece Online com leitura recente", () => { cy.mockLeitura("leitura-normal", 1); cy.visit(PAGINAS.adm); cy.contains(/online/i); });
  it("CT17 - ESP32 aparece Offline com leitura antiga", () => { cy.mockLeitura("leitura-antiga", 60); cy.visit(PAGINAS.adm); cy.contains(/offline/i); });
});
