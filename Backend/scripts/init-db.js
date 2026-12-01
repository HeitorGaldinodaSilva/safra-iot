// Cria as tabelas de usuários/2FA no banco da nuvem (uma vez).  Uso: npm run db:init
// Lê DB_* (e DB_SSL) do ambiente/.env. As tabelas de leituras o FastAPI cria sozinho.
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');

(async () => {
  // 1) sql/schema-completo.sql (dump do banco local SEM dados: usuario, log_sistema, ...) se existir
  // 2) controles/schema.sql (2FA e dispositivos)
  const arquivos = ['sql/schema-completo.sql', 'controles/schema.sql']
    .map(a => path.join(__dirname, '..', a)).filter(fs.existsSync);
  const sql = arquivos.map(a => fs.readFileSync(a, 'utf8')).join('\n');
  console.log('Aplicando:', arquivos.map(a => path.relative(path.join(__dirname, '..'), a)).join(', '));
  const con = await mysql.createConnection({
    host: process.env.DB_HOST, port: process.env.DB_PORT, user: process.env.DB_USER,
    password: process.env.DB_PASSWORD, database: process.env.DB_NAME, multipleStatements: true,
    ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: true } : undefined,
  });
  await con.query(sql);
  console.log('Tabelas criadas/verificadas em', process.env.DB_NAME);
  await con.end();
})().catch(e => { console.error('Falhou:', e.message); process.exit(1); });
