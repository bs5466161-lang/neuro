-- NEURO Local SQLite / Room Schema

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  display_name TEXT NOT NULL DEFAULT 'User',
  preferred_language TEXT NOT NULL DEFAULT 'auto',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS conversations (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS messages (
  id TEXT PRIMARY KEY,
  conversation_id TEXT NOT NULL,
  role TEXT NOT NULL,
  content TEXT NOT NULL,
  language TEXT NOT NULL DEFAULT 'en',
  created_at TEXT NOT NULL,
  FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS memories (
  id TEXT PRIMARY KEY,
  category TEXT NOT NULL,
  memory_key TEXT NOT NULL,
  memory_value TEXT NOT NULL,
  source TEXT NOT NULL DEFAULT 'explicit',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS contacts_aliases (
  id TEXT PRIMARY KEY,
  alias TEXT NOT NULL,
  contact_reference TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS automations (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  trigger_type TEXT NOT NULL,
  trigger_config TEXT NOT NULL,
  action_config TEXT NOT NULL,
  enabled INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS action_history (
  id TEXT PRIMARY KEY,
  tool_name TEXT NOT NULL,
  risk_level TEXT NOT NULL,
  arguments_summary TEXT NOT NULL,
  execution_status TEXT NOT NULL,
  confirmation_status TEXT NOT NULL,
  result_summary TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS permission_status (
  id TEXT PRIMARY KEY,
  permission_name TEXT NOT NULL UNIQUE,
  enabled INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS ai_settings (
  id TEXT PRIMARY KEY,
  provider TEXT NOT NULL DEFAULT 'qwen_local',
  model TEXT NOT NULL DEFAULT 'qwen2.5:7b',
  cloud_enabled INTEGER NOT NULL DEFAULT 0,
  local_enabled INTEGER NOT NULL DEFAULT 1,
  updated_at TEXT NOT NULL
);
