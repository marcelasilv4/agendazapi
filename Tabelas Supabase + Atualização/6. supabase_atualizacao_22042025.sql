-- Tabela de pesquisas de satisfação
CREATE TABLE satisfaction_surveys (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    question TEXT NOT NULL,
    rating_type VARCHAR(20) NOT NULL CHECK (rating_type IN ('stars', 'emojis')),
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabela para armazenar as respostas das pesquisas
CREATE TABLE survey_responses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    survey_id UUID NOT NULL REFERENCES satisfaction_surveys(id) ON DELETE CASCADE,
    client_id UUID REFERENCES clients(id) ON DELETE SET NULL,
    client_name VARCHAR(255),
    client_phone VARCHAR(50),
    client_email VARCHAR(255),
    appointment_id UUID REFERENCES appointments(id) ON DELETE SET NULL,
    responses JSONB NOT NULL,
    score INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
    feedback TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimização de consultas
CREATE INDEX idx_satisfaction_surveys_active ON satisfaction_surveys(active);
CREATE INDEX idx_survey_responses_survey_id ON survey_responses(survey_id);
CREATE INDEX idx_survey_responses_client_id ON survey_responses(client_id);
CREATE INDEX idx_survey_responses_appointment_id ON survey_responses(appointment_id);
CREATE INDEX idx_survey_responses_score ON survey_responses(score);
CREATE INDEX idx_survey_responses_created_at ON survey_responses(created_at);

-- Trigger para atualizar o campo updated_at automaticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_satisfaction_surveys_updated_at
BEFORE UPDATE ON satisfaction_surveys
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Políticas RLS (Row Level Security) para controle de acesso

-- Habilitar RLS nas tabelas
ALTER TABLE satisfaction_surveys ENABLE ROW LEVEL SECURITY;
ALTER TABLE survey_responses ENABLE ROW LEVEL SECURITY;

-- Políticas para usuários autenticados
CREATE POLICY "Usuários autenticados podem ler todas as pesquisas"
ON satisfaction_surveys FOR SELECT
TO authenticated
USING (true);

CREATE POLICY "Usuários autenticados podem criar pesquisas"
ON satisfaction_surveys FOR INSERT
TO authenticated
WITH CHECK (true);

CREATE POLICY "Usuários autenticados podem atualizar pesquisas"
ON satisfaction_surveys FOR UPDATE
TO authenticated
USING (true);

CREATE POLICY "Usuários autenticados podem excluir pesquisas"
ON satisfaction_surveys FOR DELETE
TO authenticated
USING (true);

-- Política para acesso via header personalizado (solução para desenvolvimento)
CREATE POLICY "Acesso via header de usuário"
ON satisfaction_surveys FOR ALL
USING (
  (current_setting('request.headers.x-user-role', true)::text = 'admin' OR
   current_setting('request.headers.x-user-role', true)::text = 'authenticated' OR
   current_setting('request.headers.x-user-role', true)::text = 'manager')
);

CREATE POLICY "Acesso via header de usuário para respostas"
ON survey_responses FOR ALL
USING (
  (current_setting('request.headers.x-user-role', true)::text = 'admin' OR
   current_setting('request.headers.x-user-role', true)::text = 'authenticated' OR
   current_setting('request.headers.x-user-role', true)::text = 'manager')
);

-- Primeiro, vamos remover todas as políticas existentes
DROP POLICY IF EXISTS "Usuários autenticados podem ler todas as pesquisas" ON satisfaction_surveys;
DROP POLICY IF EXISTS "Usuários autenticados podem criar pesquisas" ON satisfaction_surveys;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar pesquisas" ON satisfaction_surveys;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir pesquisas" ON satisfaction_surveys;
DROP POLICY IF EXISTS "Usuários anônimos podem ler pesquisas ativas" ON satisfaction_surveys;
DROP POLICY IF EXISTS "Acesso via header de usuário" ON satisfaction_surveys;

DROP POLICY IF EXISTS "Usuários autenticados podem ver todas as respostas" ON survey_responses;
DROP POLICY IF EXISTS "Qualquer pessoa pode inserir uma resposta" ON survey_responses;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar respostas" ON survey_responses;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir respostas" ON survey_responses;
DROP POLICY IF EXISTS "Acesso via header de usuário para respostas" ON survey_responses;

-- Garantir que RLS está habilitado
ALTER TABLE satisfaction_surveys ENABLE ROW LEVEL SECURITY;
ALTER TABLE survey_responses ENABLE ROW LEVEL SECURITY;

-- Conceder permissões explícitas
GRANT ALL ON satisfaction_surveys TO anon, authenticated, service_role;
GRANT ALL ON survey_responses TO anon, authenticated, service_role;

-- Políticas para satisfaction_surveys
CREATE POLICY "Acesso total para pesquisas"
ON satisfaction_surveys FOR ALL
TO anon, authenticated
USING (true)
WITH CHECK (true);

-- Políticas para survey_responses
CREATE POLICY "Acesso total para respostas"
ON survey_responses FOR ALL
TO anon, authenticated
USING (true)
WITH CHECK (true); 