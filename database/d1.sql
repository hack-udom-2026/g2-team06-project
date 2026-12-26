-- Cloudflare D1 (SQLite) schema used by the YALA ACTIVE API
-- The Worker runs CREATE TABLE IF NOT EXISTS itself before the first query,
-- so this file is only a reference/backup of the same schema.

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  salt TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  name TEXT NOT NULL DEFAULT '',
  birth_date TEXT,
  weight REAL,
  height REAL,
  goal TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
  token TEXT PRIMARY KEY,
  refresh_token TEXT NOT NULL UNIQUE,
  user_id TEXT NOT NULL,
  expires_at INTEGER NOT NULL,
  refresh_expires_at INTEGER NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS exercises (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,
  date TEXT NOT NULL,
  minutes INTEGER NOT NULL,
  distance_km REAL,
  steps INTEGER,
  note TEXT NOT NULL DEFAULT '',
  route TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS exercises_user_date_idx
  ON exercises (user_id, date DESC);

CREATE TABLE IF NOT EXISTS activities (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  owner_key TEXT NOT NULL,
  title TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS activities_owner_idx
  ON activities (owner_key, id);

CREATE TABLE IF NOT EXISTS site_files (
  path TEXT PRIMARY KEY,
  kind TEXT NOT NULL,
  title TEXT NOT NULL DEFAULT '',
  content TEXT NOT NULL,
  content_type TEXT NOT NULL DEFAULT '',
  synced_at TEXT NOT NULL
);
