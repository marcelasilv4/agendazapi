-- Arquivo de permissões para o banco de dados AGENDAPRO
-- Este arquivo contém todas as configurações de permissões e políticas de segurança
-- Criado em: $(date)

-- Habilitar Row Level Security para todas as tabelas
DO $$
DECLARE
  t text;
BEGIN
  FOR t IN
    SELECT tablename FROM pg_catalog.pg_tables WHERE schemaname = 'public'
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', t);
  END LOOP;
END
$$;

-- Conceder permissões completas a todos os perfis para todas as tabelas
GRANT ALL ON ALL TABLES IN SCHEMA public TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO postgres, anon, authenticated, service_role;

-- Políticas RLS padrão para todas as tabelas
DO $$
DECLARE
  t text;
BEGIN
  FOR t IN
    SELECT tablename FROM pg_catalog.pg_tables WHERE schemaname = 'public'
  LOOP
    -- Política para SELECT
    EXECUTE format('
      DROP POLICY IF EXISTS "Acesso público para leitura de %I" ON public.%I;
      CREATE POLICY "Acesso público para leitura de %I" 
      ON public.%I 
      FOR SELECT 
      TO public 
      USING (true);
    ', t, t, t, t);
    
    -- Política para INSERT
    EXECUTE format('
      DROP POLICY IF EXISTS "Acesso público para criação de %I" ON public.%I;
      CREATE POLICY "Acesso público para criação de %I" 
      ON public.%I 
      FOR INSERT 
      TO public 
      WITH CHECK (true);
    ', t, t, t, t);
    
    -- Política para UPDATE
    EXECUTE format('
      DROP POLICY IF EXISTS "Acesso público para atualização de %I" ON public.%I;
      CREATE POLICY "Acesso público para atualização de %I" 
      ON public.%I 
      FOR UPDATE 
      TO public 
      USING (true) 
      WITH CHECK (true);
    ', t, t, t, t);
    
    -- Política para DELETE
    EXECUTE format('
      DROP POLICY IF EXISTS "Acesso público para exclusão de %I" ON public.%I;
      CREATE POLICY "Acesso público para exclusão de %I" 
      ON public.%I 
      FOR DELETE 
      TO public 
      USING (true);
    ', t, t, t, t);
  END LOOP;
END
$$;

-- Políticas especiais para a tabela users (controle de acesso baseado em função)
DROP POLICY IF EXISTS "users_login_policy" ON public.users;
CREATE POLICY "users_login_policy" ON public.users FOR SELECT TO anon USING (true);

DROP POLICY IF EXISTS "users_policy" ON public.users;
CREATE POLICY "users_policy" ON public.users FOR ALL TO authenticated 
USING (
  (auth.uid() = id) OR 
  (EXISTS (SELECT 1 FROM users u WHERE u.id = auth.uid() AND u.role = 'admin'))
);

-- Função de verificação para administradores
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean AS $$
BEGIN
  RETURN (
    SELECT EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Função de verificação para proprietários de recursos
CREATE OR REPLACE FUNCTION public.is_owner(resource_user_id uuid)
RETURNS boolean AS $$
BEGIN
  RETURN auth.uid() = resource_user_id OR public.is_admin();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Políticas específicas para recursos com owner (user_id)
DO $$
DECLARE
  t text;
BEGIN
  FOR t IN
    SELECT c.table_name
    FROM information_schema.columns c
    JOIN information_schema.tables t ON c.table_name = t.table_name
    WHERE c.column_name = 'user_id' 
    AND t.table_schema = 'public'
    AND t.table_type = 'BASE TABLE'
  LOOP
    -- Sobrescrever política para atualizações baseadas em proprietário
    EXECUTE format('
      DROP POLICY IF EXISTS "Políticas baseadas em proprietário para %I" ON public.%I;
      CREATE POLICY "Políticas baseadas em proprietário para %I" 
      ON public.%I 
      FOR ALL
      TO authenticated 
      USING (
        public.is_owner(user_id) OR public.is_admin()
      ) 
      WITH CHECK (
        public.is_owner(user_id) OR public.is_admin()
      );
    ', t, t, t, t);
  END LOOP;
END
$$;

-- Políticas específicas para licenças (maior restrição)
DROP POLICY IF EXISTS "Restringir modificação de licenças para administradores" ON public.licenses;
CREATE POLICY "Restringir modificação de licenças para administradores"
  ON public.licenses
  FOR ALL
  TO authenticated
  USING (
    (SELECT role FROM auth.users WHERE id = auth.uid()) = 'admin'
  );

-- Índices de segurança para tabelas críticas
CREATE INDEX IF NOT EXISTS idx_users_role ON public.users(role);
CREATE INDEX IF NOT EXISTS idx_licenses_is_active ON public.licenses(is_active); 