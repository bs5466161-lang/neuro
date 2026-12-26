-- NEURO Supabase PostgreSQL Schema with Row Level Security (RLS)

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  auth_uid UUID UNIQUE,
  display_name TEXT NOT NULL DEFAULT 'User',
  preferred_language TEXT NOT NULL DEFAULT 'auto',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system', 'tool')),
  content TEXT NOT NULL,
  language TEXT NOT NULL DEFAULT 'en',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS memories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  memory_key TEXT NOT NULL,
  memory_value TEXT NOT NULL,
  source TEXT NOT NULL DEFAULT 'explicit',
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS contacts_aliases (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  alias TEXT NOT NULL,
  contact_reference TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS automations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  trigger_type TEXT NOT NULL,
  trigger_config JSONB NOT NULL DEFAULT '{}'::jsonb,
  action_config JSONB NOT NULL DEFAULT '{}'::jsonb,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- AI Action Audit Log
CREATE TABLE IF NOT EXISTS action_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  tool_name TEXT NOT NULL,
  risk_level TEXT NOT NULL CHECK (risk_level IN ('LOW', 'MEDIUM', 'HIGH')),
  arguments_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  execution_status TEXT NOT NULL,
  confirmation_status TEXT NOT NULL DEFAULT 'not_required',
  result_summary TEXT,
  provider_used TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE memories ENABLE ROW LEVEL SECURITY;
ALTER TABLE contacts_aliases ENABLE ROW LEVEL SECURITY;
ALTER TABLE automations ENABLE ROW LEVEL SECURITY;
ALTER TABLE action_history ENABLE ROW LEVEL SECURITY;

-- Policies (users can only access their own records)
CREATE POLICY "Users own profile" ON users
  FOR ALL USING (auth.uid() = auth_uid);

CREATE POLICY "Users own conversations" ON conversations
  FOR ALL USING (user_id IN (SELECT id FROM users WHERE auth_uid = auth.uid()));

CREATE POLICY "Users own messages" ON messages
  FOR ALL USING (conversation_id IN (
    SELECT c.id FROM conversations c JOIN users u ON c.user_id = u.id WHERE u.auth_uid = auth.uid()
  ));

CREATE POLICY "Users own memories" ON memories
  FOR ALL USING (user_id IN (SELECT id FROM users WHERE auth_uid = auth.uid()));

CREATE POLICY "Users own contact aliases" ON contacts_aliases
  FOR ALL USING (user_id IN (SELECT id FROM users WHERE auth_uid = auth.uid()));

CREATE POLICY "Users own automations" ON automations
  FOR ALL USING (user_id IN (SELECT id FROM users WHERE auth_uid = auth.uid()));

CREATE POLICY "Users own action audit history" ON action_history
  FOR ALL USING (user_id IN (SELECT id FROM users WHERE auth_uid = auth.uid()));
