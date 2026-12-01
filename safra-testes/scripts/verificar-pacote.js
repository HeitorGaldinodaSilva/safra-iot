// CT49 - confere se a pasta a ser entregue não contém segredos nem lixo de ambiente.
// Uso: node scripts/verificar-pacote.js [pasta]   (padrão: .. = raiz do projeto)
const fs = require("fs"), path = require("path");
const raiz = path.resolve(process.argv[2] || "..");
const ARQ = [/^\.env$/, /^\.estado-otp\.json$/, /^cypress\.env\.json$/, /^local\.postman_environment\.json$/];
const DIR = new Set(["node_modules", ".venv", "venv", "__pycache__"]);
const segredos = [], lixo = [];
(function andar(d) {
  for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name), rel = path.relative(raiz, p).split(path.sep).join("/");
    if (e.isDirectory()) {
      if (e.name === ".git") continue;
      if (DIR.has(e.name)) { lixo.push(rel + "/"); continue; }   // lista a pasta uma vez, sem entrar
      andar(p);
    } else if (ARQ.some((r) => r.test(e.name))) segredos.push(rel);
  }
})(raiz);
console.log(`CT49 - pasta verificada: ${raiz}`);
console.log(`Arquivos com segredos: ${segredos.length}`); segredos.forEach((x) => console.log("  [SEGREDO] " + x));
console.log(`Pastas que não devem ir no pacote: ${lixo.length}`); lixo.forEach((x) => console.log("  [PASTA]   " + x));
if (segredos.length) { console.error("REPROVADO: há segredos no pacote (Q08/Q17)."); process.exit(1); }
console.log(lixo.length ? "APROVADO COM AVISO: remova as pastas acima do ZIP." : "APROVADO");