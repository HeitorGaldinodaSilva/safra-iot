const { defineConfig } = require("cypress");
module.exports = defineConfig({
  e2e: {
    // Frontend servido pelo Live Server (raiz do projeto). Mude em cypress.env.json se usar outra porta.
    baseUrl: process.env.CYPRESS_BASE_URL || "http://127.0.0.1:5500",
    specPattern: "cypress/e2e/**/*.cy.js",
    supportFile: "cypress/support/e2e.js",
    screenshotsFolder: "cypress/evidencias/screenshots",
    videosFolder: "cypress/evidencias/videos",
    video: true,
    defaultCommandTimeout: 8000,
    env: {
      apiUrl: "http://127.0.0.1:8000",   // FastAPI
      nodeUrl: "http://localhost:3001",  // Node/Express
    },
  },
});
