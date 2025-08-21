-- Criação da tabela evolution_api_typebots
CREATE TABLE IF NOT EXISTS public.evolution_api_typebots (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  typebot_id VARCHAR NOT NULL,
  instance_id UUID NOT NULL REFERENCES public.evolution_api_instances(id) ON DELETE CASCADE,
  instance_name VARCHAR NOT NULL,
  enabled BOOLEAN DEFAULT TRUE,
  url VARCHAR NOT NULL,
  typebot VARCHAR NOT NULL,
  trigger_type VARCHAR NOT NULL CHECK (trigger_type IN ('all', 'keyword')),
  trigger_operator VARCHAR NOT NULL CHECK (trigger_operator IN ('contains', 'equals', 'startsWith', 'endsWith', 'regex')),
  trigger_value VARCHAR NOT NULL,
  expire INTEGER DEFAULT 20,
  keyword_finish VARCHAR DEFAULT '#SAIR',
  delay_message INTEGER DEFAULT 1000,
  unknown_message VARCHAR DEFAULT 'Mensagem não reconhecida',
  listening_from_me BOOLEAN DEFAULT FALSE,
  stop_bot_from_me BOOLEAN DEFAULT FALSE,
  keep_open BOOLEAN DEFAULT FALSE,
  debounce_time INTEGER DEFAULT 10,
  description VARCHAR,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  user_id UUID REFERENCES auth.users(id)
);

-- Índices para melhorar a performance
CREATE INDEX IF NOT EXISTS evolution_api_typebots_instance_id_idx ON public.evolution_api_typebots(instance_id);
CREATE INDEX IF NOT EXISTS evolution_api_typebots_instance_name_idx ON public.evolution_api_typebots(instance_name);
CREATE INDEX IF NOT EXISTS evolution_api_typebots_typebot_id_idx ON public.evolution_api_typebots(typebot_id);
CREATE INDEX IF NOT EXISTS evolution_api_typebots_user_id_idx ON public.evolution_api_typebots(user_id);

-- Trigger para atualizar o campo updated_at
CREATE OR REPLACE FUNCTION update_evolution_api_typebots_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_evolution_api_typebots_updated_at
BEFORE UPDATE ON public.evolution_api_typebots
FOR EACH ROW
EXECUTE FUNCTION update_evolution_api_typebots_updated_at();

-- Políticas de RLS (Row Level Security)
ALTER TABLE public.evolution_api_typebots ENABLE ROW LEVEL SECURITY;

-- Conceder permissões explícitas
GRANT ALL ON evolution_api_typebots TO anon, authenticated, service_role;


-- Políticas para usuários autenticados
CREATE POLICY "Usuários autenticados podem ler todas as pesquisas"
ON evolution_api_typebots FOR SELECT
TO anon, authenticated
USING (true);

CREATE POLICY "Usuários autenticados podem criar pesquisas"
ON evolution_api_typebots FOR INSERT
TO anon, authenticated
WITH CHECK (true);

CREATE POLICY "Usuários autenticados podem atualizar pesquisas"
ON evolution_api_typebots FOR UPDATE
TO anon, authenticated
USING (true);

CREATE POLICY "Usuários autenticados podem excluir pesquisas"
ON evolution_api_typebots FOR DELETE
TO anon, authenticated
USING (true);