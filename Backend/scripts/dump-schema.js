require('dotenv').config();
const fs = require('fs');
const path = require('path');
const pool = require('../db');

(async () => {
  const [tabelas] = await pool.query('SHOW TABLES');
  let sql = 'SET FOREIGN_KEY_CHECKS=0;\n\n';
  let n = 0;
  for (const linha of tabelas) {
    const nome = Object.values(linha)[0];
    const [r] = await pool.query('SHOW CREATE TABLE `' + nome + '`');
    const ddl = r[0]['Create Table'];
    if (!ddl) continue; // ignora views
    sql += ddl.replace(/^CREATE TABLE/, 'CREATE TABLE IF NOT EXISTS') + ';\n\n';
    n++;
    console.log(' -', nome);
  }
  sql += 'SET FOREIGN_KEY_CHECKS=1;\n';
  fs.mkdirSync(path.join(__dirname, '..', 'sql'), { recursive: true });
  fs.writeFileSync(path.join(__dirname, '..', 'sql', 'schema-completo.sql'), sql, 'utf8');
  console.log(n + ' tabelas salvas em Backend/sql/schema-completo.sql');
  process.exit(0);
})().catch(e => { console.error('Falhou:', e.message); process.exit(1); });