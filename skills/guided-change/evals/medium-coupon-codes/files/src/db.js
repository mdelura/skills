const Database = require('better-sqlite3');
const fs = require('fs');
const path = require('path');

const db = new Database(process.env.DB_PATH || 'shop.db');

function migrate() {
  const dir = path.join(__dirname, '..', 'migrations');
  for (const file of fs.readdirSync(dir).sort()) {
    db.exec(fs.readFileSync(path.join(dir, file), 'utf8'));
  }
}

module.exports = { db, migrate };
