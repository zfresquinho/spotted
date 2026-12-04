// Pool de ligações MySQL partilhado por todos os models
const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  port: Number(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'spotted',
  waitForConnections: true,
  connectionLimit: 10,
  dateStrings: true,
  decimalNumbers: true,   // latitude, médias… chegam como número e não como texto
  ssl: process.env.DB_SSL === 'true'
    ? { ca: fs.readFileSync(path.join(__dirname, '../../ca.pem')) }
    : undefined,
});

module.exports = pool;
