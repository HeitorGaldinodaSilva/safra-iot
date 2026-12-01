// Único lugar para ajustar seletores/rotas caso a tela mude.
export const PAGINAS = {
  login: "/Frontend/Login/login.html",
  produtor: "/Frontend/Produtor/produtor.html",
  analista: "/Frontend/Analista/Analista.html",
  adm: "/Frontend/ADM/adm.html",
};
export const LOGIN = { email: "#email", senha: "#senha", botao: () => cy.contains("button", /entrar/i) };
// Rotas que a tela chama (intercept). Ajuste se o frontend usar outra.
export const ROTAS = {
  ultima: "**/api/leituras/ultima*",
  leituras: "**/api/leituras?*",
  clima: "**/produtor/clima*",
  alertas: "**/produtor/alertas*",
  lavouras: "**/produtor/lavouras*",
  lotes: "**/produtor/exportacao*",
  modelos: "**/analista/modelos*",
  usuarios: "**/usuarios*",
};
