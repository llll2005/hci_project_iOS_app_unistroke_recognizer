-- Data/schema.sql
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS sessions (
  id TEXT PRIMARY KEY,
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS samples (
  id TEXT PRIMARY KEY,
  session_id TEXT REFERENCES sessions(id) ON DELETE SET NULL,
  created_at INTEGER NOT NULL,
  raw_json BLOB NOT NULL         -- 原始向量筆劃 JSON (Sample)
);

CREATE TABLE IF NOT EXISTS recognitions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sample_id TEXT NOT NULL REFERENCES samples(id) ON DELETE CASCADE,
  model_name TEXT NOT NULL,
  topk_json BLOB NOT NULL,       -- [Candidate] JSON（含 tokenToStroke）
  chosen_index INTEGER,          -- 使用者當下選了第幾個
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS corrections (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sample_id TEXT NOT NULL REFERENCES samples(id) ON DELETE CASCADE,
  user_latex TEXT NOT NULL,
  token_json BLOB,               -- 使用者手動 token 序列（可選）
  mapping_json BLOB,             -- token↔stroke 對應（可選）
  note TEXT,
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS exports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  created_at INTEGER NOT NULL,
  file_path TEXT NOT NULL,       -- 匯出 zip 的沙盒路徑
  count_samples INTEGER NOT NULL
);

-- 模型與字典版本管理
CREATE TABLE IF NOT EXISTS models (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  version TEXT NOT NULL,
  backend TEXT NOT NULL,         -- "coreml" 或 "tflite"
  installed_at INTEGER NOT NULL,
  UNIQUE(name, version, backend)
);
