// CT48 - confere se as senhas do banco estão com hash (bcrypt/argon2/scrypt) e não em texto puro.
require("dotenv").config({ path: process.env.BACKEND_ENV || "../Backend/.env" });
const mysql = require("mysql2/promise");
const HASH = /^(\$2[aby]\$|\$argon2|scrypt\$|pbkdf2)/;
(async () => {
  const c = await mysql.createConnection({ host: process.env.DB_HOST, port: process.env.DB_PORT, user: process.env.DB_USER, password: process.env.DB_PASSWORD, database: process.env.DB_NAME });
  const [rows] = await c.query("SELECT id, senha FROM usuario");
  const puras = rows.filter((r) => !HASH.test(String(r.senha)));
  console.log(`CT48 - usuários: ${rows.length}; senhas sem hash: ${puras.length}`);
  await c.end();
  if (puras.length) { console.error("REPROVADO: há senhas em texto puro (ids: " + puras.map((r) => r.id).join(", ") + ")"); process.exit(1); }
  console.log("APROVADO");
})().catch((e) => { console.error("BLOQUEADO:", e.message); process.exit(2); });
