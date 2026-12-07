const { DatabaseSync } = require('node:sqlite');
const path = require('node:path');
const fs = require('node:fs');

const dataDir = path.join(__dirname, '..', '..', 'data');
if (!fs.existsSync(dataDir)) {
  fs.mkdirSync(dataDir, { recursive: true });
}

const dbPath = path.join(dataDir, 'wardis.db');
const db = new DatabaseSync(dbPath);

// Aktifkan dukungan foreign keys di SQLite
db.exec('PRAGMA foreign_keys = ON;');

module.exports = db;
