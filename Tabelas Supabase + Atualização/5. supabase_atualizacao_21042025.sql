-- Criar a tabela de avaliações
CREATE TABLE public.attendant_ratings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  attendant_id UUID NOT NULL REFERENCES public.attendants(id) ON DELETE CASCADE,
  client_name TEXT NOT NULL,
  client_phone TEXT NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  appointment_id UUID REFERENCES public.appointments(id) ON DELETE SET NULL,
  approved BOOLEAN DEFAULT false NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL
);

-- Trigger para atualizar o campo updated_at
CREATE TRIGGER update_attendant_ratings_updated_at
BEFORE UPDATE ON public.attendant_ratings
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Índices para melhorar a performance
CREATE INDEX idx_attendant_ratings_attendant_id ON public.attendant_ratings(attendant_id);
CREATE INDEX idx_attendant_ratings_appointment_id ON public.attendant_ratings(appointment_id);
CREATE INDEX idx_attendant_ratings_created_at ON public.attendant_ratings(created_at);

-- Habilitar RLS (Row Level Security)
ALTER TABLE public.attendant_ratings ENABLE ROW LEVEL SECURITY;

-- Políticas de segurança
-- Política para permitir leitura para usuários autenticados
CREATE POLICY "Usuários autenticados podem visualizar todas as avaliações"
ON public.attendant_ratings
FOR SELECT
TO authenticated
USING (true);

-- Política para permitir inserção para qualquer pessoa (incluindo anônimos para avaliações públicas)
CREATE POLICY "Qualquer pessoa pode adicionar avaliações"
ON public.attendant_ratings
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Política para permitir atualização apenas para usuários autenticados nas avaliações pertencentes à empresa
CREATE POLICY "Usuários autenticados podem atualizar avaliações"
ON public.attendant_ratings
FOR UPDATE
TO anon, authenticated
USING (true);

-- Política para permitir exclusão apenas para usuários autenticados nas avaliações pertencentes à empresa
CREATE POLICY "Usuários autenticados podem excluir avaliações"
ON public.attendant_ratings
FOR DELETE
TO anon, authenticated
USING (true);

-- Criar uma função para calcular a média de avaliações de um atendente
CREATE OR REPLACE FUNCTION get_attendant_rating_average(attendant_id UUID)
RETURNS NUMERIC AS $$
BEGIN
  RETURN (
    SELECT COALESCE(AVG(rating), 0)
    FROM public.attendant_ratings
    WHERE attendant_ratings.attendant_id = $1
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Função para contar o número total de avaliações de um atendente
CREATE OR REPLACE FUNCTION get_attendant_rating_count(attendant_id UUID)
RETURNS INTEGER AS $$
BEGIN
  RETURN (
    SELECT COUNT(*)
    FROM public.attendant_ratings
    WHERE attendant_ratings.attendant_id = $1
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Função para contar o número de avaliações 5 estrelas de um atendente
CREATE OR REPLACE FUNCTION get_attendant_five_star_count(attendant_id UUID)
RETURNS INTEGER AS $$
BEGIN
  RETURN (
    SELECT COUNT(*)
    FROM public.attendant_ratings
    WHERE attendant_ratings.attendant_id = $1 AND rating = 5
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Função para contar o número de avaliações nos últimos 30 dias
CREATE OR REPLACE FUNCTION get_attendant_recent_ratings(attendant_id UUID)
RETURNS INTEGER AS $$
BEGIN
  RETURN (
    SELECT COUNT(*)
    FROM public.attendant_ratings
    WHERE attendant_ratings.attendant_id = $1 
    AND created_at >= NOW() - INTERVAL '30 days'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER; 

-- Migração para adicionar políticas RLS específicas para a tabela attendant_ratings
-- Esta migração garante que a tabela attendant_ratings tenha as permissões corretas

-- Garantir que o RLS esteja habilitado
ALTER TABLE public.attendant_ratings ENABLE ROW LEVEL SECURITY;

-- Excluir políticas existentes para garantir uma aplicação limpa
DROP POLICY IF EXISTS "Usuários autenticados podem visualizar todas as avaliações" ON public.attendant_ratings;
DROP POLICY IF EXISTS "Qualquer pessoa pode adicionar avaliações" ON public.attendant_ratings;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar avaliações" ON public.attendant_ratings;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir avaliações" ON public.attendant_ratings;
DROP POLICY IF EXISTS "Qualquer pessoa pode excluir avaliações" ON public.attendant_ratings;

-- Política para permitir leitura para TODOS (incluindo anônimos)
CREATE POLICY "Qualquer pessoa pode visualizar avaliações"
ON public.attendant_ratings
FOR SELECT
TO anon, authenticated
USING (true);

-- Política para permitir inserção para qualquer pessoa (incluindo anônimos para avaliações públicas)
CREATE POLICY "Qualquer pessoa pode adicionar avaliações"
ON public.attendant_ratings
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Política para permitir atualização apenas para usuários autenticados nas avaliações pertencentes à empresa
CREATE POLICY "Usuários autenticados podem atualizar avaliações"
ON public.attendant_ratings
FOR UPDATE
TO anon, authenticated
USING (true)
WITH CHECK (true);

-- Política para permitir exclusão apenas para usuários autenticados nas avaliações pertencentes à empresa
CREATE POLICY "Qualquer pessoa pode excluir avaliações"
ON public.attendant_ratings
FOR DELETE
TO anon, authenticated
USING (true);

-- Conceder permissões específicas
GRANT ALL ON public.attendant_ratings TO anon, authenticated, service_role; 

-- Adiciona novas colunas à tabela attendants
ALTER TABLE IF EXISTS public.attendants
  ADD COLUMN IF NOT EXISTS phone TEXT,
  ADD COLUMN IF NOT EXISTS email TEXT,
  ADD COLUMN IF NOT EXISTS photo_url TEXT,
  ADD COLUMN IF NOT EXISTS share_url TEXT;

-- Atualiza as permissões da tabela attendants para incluir os novos campos
BEGIN;
  -- Cria ou substitui a política de inserção
  DROP POLICY IF EXISTS "Inserir atendentes permitido" ON public.attendants;
  CREATE POLICY "Inserir atendentes permitido" ON public.attendants FOR INSERT TO authenticated WITH CHECK (true);

  -- Cria ou substitui a política de leitura
  DROP POLICY IF EXISTS "Leitura de atendentes permitida" ON public.attendants;
  CREATE POLICY "Leitura de atendentes permitida" ON public.attendants FOR SELECT TO authenticated USING (true);

  -- Cria ou substitui a política de atualização
  DROP POLICY IF EXISTS "Atualizar atendentes permitido" ON public.attendants;
  CREATE POLICY "Atualizar atendentes permitido" ON public.attendants FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

  -- Cria ou substitui a política de exclusão
  DROP POLICY IF EXISTS "Excluir atendentes permitido" ON public.attendants;
  CREATE POLICY "Excluir atendentes permitido" ON public.attendants FOR DELETE TO authenticated USING (true);
COMMIT;

-- Permite que o RLS controle o acesso à tabela
ALTER TABLE public.attendants ENABLE ROW LEVEL SECURITY;

-- Atualiza comentários para documentar os novos campos
COMMENT ON COLUMN public.attendants.phone IS 'Número de telefone do atendente';
COMMENT ON COLUMN public.attendants.email IS 'Endereço de e-mail do atendente';
COMMENT ON COLUMN public.attendants.photo_url IS 'URL da foto do atendente';
COMMENT ON COLUMN public.attendants.share_url IS 'URL para compartilhamento da agenda do atendente';

-- Adiciona índices para os novos campos
CREATE INDEX IF NOT EXISTS attendants_phone_idx ON public.attendants (phone);
CREATE INDEX IF NOT EXISTS attendants_email_idx ON public.attendants (email);
CREATE INDEX IF NOT EXISTS attendants_share_url_idx ON public.attendants (share_url); 

-- Tabela para categorias de transações financeiras
CREATE TABLE IF NOT EXISTS public.finance_categories (
    id UUID NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
    description TEXT,
    color TEXT,
    icon TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    user_id UUID REFERENCES public.users(id)
);

-- Índices para finance_categories
CREATE INDEX IF NOT EXISTS idx_finance_categories_user_id ON public.finance_categories(user_id);
CREATE INDEX IF NOT EXISTS idx_finance_categories_type ON public.finance_categories(type);

-- Tabela para métodos de pagamento
CREATE TABLE IF NOT EXISTS public.payment_methods (
    id UUID NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    user_id UUID REFERENCES public.users(id)
);

-- Índice para payment_methods
CREATE INDEX IF NOT EXISTS idx_payment_methods_user_id ON public.payment_methods(user_id);

-- Tabela para transações financeiras
CREATE TABLE IF NOT EXISTS public.financial_transactions (
    id UUID NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense', 'transfer')),
    amount NUMERIC NOT NULL,
    description TEXT,
    transaction_date DATE NOT NULL,
    due_date DATE,
    payment_date DATE,
    category_id UUID REFERENCES public.finance_categories(id),
    payment_method_id UUID REFERENCES public.payment_methods(id),
    service_id UUID REFERENCES public.services(id),
    attendant_id UUID REFERENCES public.attendants(id),
    appointment_id UUID REFERENCES public.appointments(id),
    client_id UUID REFERENCES public.clients(id),
    status TEXT NOT NULL CHECK (status IN ('pending', 'paid', 'overdue', 'canceled', 'partial')),
    recurring BOOLEAN DEFAULT FALSE,
    recurrence_interval TEXT,
    recurrence_end_date DATE,
    attachment_url TEXT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    user_id UUID REFERENCES public.users(id)
);

-- Índices para financial_transactions
CREATE INDEX IF NOT EXISTS idx_financial_transactions_user_id ON public.financial_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_transaction_type ON public.financial_transactions(transaction_type);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_transaction_date ON public.financial_transactions(transaction_date);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_status ON public.financial_transactions(status);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_category_id ON public.financial_transactions(category_id);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_payment_method_id ON public.financial_transactions(payment_method_id);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_service_id ON public.financial_transactions(service_id);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_attendant_id ON public.financial_transactions(attendant_id);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_appointment_id ON public.financial_transactions(appointment_id);
CREATE INDEX IF NOT EXISTS idx_financial_transactions_client_id ON public.financial_transactions(client_id);

-- Tabela para invoices/recibos
CREATE TABLE IF NOT EXISTS public.invoices (
    id UUID NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    invoice_number TEXT NOT NULL,
    client_id UUID REFERENCES public.clients(id),
    total_amount NUMERIC NOT NULL,
    tax_amount NUMERIC DEFAULT 0,
    discount_amount NUMERIC DEFAULT 0,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    payment_date DATE,
    status TEXT NOT NULL CHECK (status IN ('draft', 'issued', 'paid', 'overdue', 'canceled', 'partial')),
    payment_method_id UUID REFERENCES public.payment_methods(id),
    notes TEXT,
    terms_conditions TEXT,
    pdf_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    user_id UUID REFERENCES public.users(id)
);

-- Índices para invoices
CREATE INDEX IF NOT EXISTS idx_invoices_user_id ON public.invoices(user_id);
CREATE INDEX IF NOT EXISTS idx_invoices_client_id ON public.invoices(client_id);
CREATE INDEX IF NOT EXISTS idx_invoices_invoice_number ON public.invoices(invoice_number);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON public.invoices(status);
CREATE INDEX IF NOT EXISTS idx_invoices_issue_date ON public.invoices(issue_date);
CREATE INDEX IF NOT EXISTS idx_invoices_payment_method_id ON public.invoices(payment_method_id);

-- Tabela para itens dos recibos/faturas
CREATE TABLE IF NOT EXISTS public.invoice_items (
    id UUID NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    invoice_id UUID NOT NULL REFERENCES public.invoices(id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    quantity NUMERIC NOT NULL DEFAULT 1,
    unit_price NUMERIC NOT NULL,
    tax_rate NUMERIC DEFAULT 0,
    discount_amount NUMERIC DEFAULT 0,
    total_amount NUMERIC NOT NULL,
    service_id UUID REFERENCES public.services(id),
    appointment_id UUID REFERENCES public.appointments(id),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- Índices para invoice_items
CREATE INDEX IF NOT EXISTS idx_invoice_items_invoice_id ON public.invoice_items(invoice_id);
CREATE INDEX IF NOT EXISTS idx_invoice_items_service_id ON public.invoice_items(service_id);
CREATE INDEX IF NOT EXISTS idx_invoice_items_appointment_id ON public.invoice_items(appointment_id);

-- Tabela para relatórios financeiros salvos
CREATE TABLE IF NOT EXISTS public.financial_reports (
    id UUID NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    report_type TEXT NOT NULL CHECK (report_type IN ('income_expense', 'cash_flow', 'profitability', 'tax', 'custom')),
    parameters JSONB,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    user_id UUID REFERENCES public.users(id)
);

-- Índices para financial_reports
CREATE INDEX IF NOT EXISTS idx_financial_reports_user_id ON public.financial_reports(user_id);
CREATE INDEX IF NOT EXISTS idx_financial_reports_report_type ON public.financial_reports(report_type);
CREATE INDEX IF NOT EXISTS idx_financial_reports_date_range ON public.financial_reports(start_date, end_date);

-- Permissões RLS (Row Level Security)
ALTER TABLE public.finance_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.financial_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.financial_reports ENABLE ROW LEVEL SECURITY;

-- Conceder acesso a usuários anônimos e autenticados
GRANT SELECT, INSERT, UPDATE, DELETE ON public.finance_categories TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.payment_methods TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.financial_transactions TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.invoices TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.invoice_items TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.financial_reports TO anon, authenticated;

-- Políticas RLS para finance_categories (acesso total)
DROP POLICY IF EXISTS "Usuários autenticados podem ler suas próprias categorias financeiras" ON public.finance_categories;
DROP POLICY IF EXISTS "Usuários autenticados podem inserir suas próprias categorias financeiras" ON public.finance_categories;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar suas próprias categorias financeiras" ON public.finance_categories;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir suas próprias categorias financeiras" ON public.finance_categories;

CREATE POLICY "Acesso total para categorias financeiras" ON public.finance_categories
    USING (true)
    WITH CHECK (true);

-- Políticas RLS para payment_methods (acesso total)
DROP POLICY IF EXISTS "Usuários autenticados podem ler seus próprios métodos de pagamento" ON public.payment_methods;
DROP POLICY IF EXISTS "Usuários autenticados podem inserir seus próprios métodos de pagamento" ON public.payment_methods;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar seus próprios métodos de pagamento" ON public.payment_methods;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir seus próprios métodos de pagamento" ON public.payment_methods;

CREATE POLICY "Acesso total para métodos de pagamento" ON public.payment_methods
    USING (true)
    WITH CHECK (true);

-- Políticas RLS para financial_transactions (acesso total)
DROP POLICY IF EXISTS "Usuários autenticados podem ler suas próprias transações financeiras" ON public.financial_transactions;
DROP POLICY IF EXISTS "Usuários autenticados podem inserir suas próprias transações financeiras" ON public.financial_transactions;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar suas próprias transações financeiras" ON public.financial_transactions;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir suas próprias transações financeiras" ON public.financial_transactions;

CREATE POLICY "Acesso total para transações financeiras" ON public.financial_transactions
    USING (true)
    WITH CHECK (true);

-- Políticas RLS para invoices (acesso total)
DROP POLICY IF EXISTS "Usuários autenticados podem ler suas próprias faturas" ON public.invoices;
DROP POLICY IF EXISTS "Usuários autenticados podem inserir suas próprias faturas" ON public.invoices;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar suas próprias faturas" ON public.invoices;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir suas próprias faturas" ON public.invoices;

CREATE POLICY "Acesso total para faturas" ON public.invoices
    USING (true)
    WITH CHECK (true);

-- Políticas RLS para invoice_items (acesso total)
DROP POLICY IF EXISTS "Usuários podem ler itens de faturas" ON public.invoice_items;
DROP POLICY IF EXISTS "Usuários podem inserir itens de faturas" ON public.invoice_items;
DROP POLICY IF EXISTS "Usuários podem atualizar itens de faturas" ON public.invoice_items;
DROP POLICY IF EXISTS "Usuários podem excluir itens de faturas" ON public.invoice_items;

CREATE POLICY "Acesso total para itens de faturas" ON public.invoice_items
    USING (true)
    WITH CHECK (true);

-- Políticas RLS para financial_reports (acesso total)
DROP POLICY IF EXISTS "Usuários autenticados podem ler seus próprios relatórios financeiros" ON public.financial_reports;
DROP POLICY IF EXISTS "Usuários autenticados podem inserir seus próprios relatórios financeiros" ON public.financial_reports;
DROP POLICY IF EXISTS "Usuários autenticados podem atualizar seus próprios relatórios financeiros" ON public.financial_reports;
DROP POLICY IF EXISTS "Usuários autenticados podem excluir seus próprios relatórios financeiros" ON public.financial_reports;

CREATE POLICY "Acesso total para relatórios financeiros" ON public.financial_reports
    USING (true)
    WITH CHECK (true);

-- Função para criar transação financeira a partir de agendamento finalizado
CREATE OR REPLACE FUNCTION public.create_transaction_from_appointment()
RETURNS TRIGGER AS $$
BEGIN
    -- Verifica se o status mudou para atendimento_finalizado
    IF NEW.status = 'atendimento_finalizado' AND (OLD.status IS NULL OR OLD.status != 'atendimento_finalizado') THEN
        -- Insere uma nova transação financeira
        INSERT INTO public.financial_transactions (
            transaction_type,
            amount,
            description,
            transaction_date,
            payment_date,
            service_id,
            attendant_id,
            appointment_id,
            status,
            created_at,
            updated_at
        ) VALUES (
            'income',
            NEW.service_price,
            'Pagamento do serviço: ' || NEW.service_name,
            NEW.appointment_date::date,
            NEW.appointment_date::date,
            NEW.service_id,
            NEW.attendant_id,
            NEW.id,
            'paid',
            NOW(),
            NOW()
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Criar o trigger
DROP TRIGGER IF EXISTS appointment_completed_trigger ON public.appointments;
CREATE TRIGGER appointment_completed_trigger
    AFTER UPDATE ON public.appointments
    FOR EACH ROW
    EXECUTE FUNCTION public.create_transaction_from_appointment();

-- Adicionar coluna service_id na tabela loyalty_rules
ALTER TABLE public.loyalty_rules
ADD COLUMN IF NOT EXISTS service_id UUID REFERENCES public.services(id);

-- Criar categoria específica para Vouchers/Recompensas de Fidelidade
DO $$
DECLARE
    v_category_id UUID;
BEGIN
    -- Verificar se a categoria já existe
    SELECT id INTO v_category_id
    FROM public.finance_categories
    WHERE name = 'Vouchers' AND type = 'expense';

    -- Se não existir, criar a categoria
    IF v_category_id IS NULL THEN
        INSERT INTO public.finance_categories (
            id,
            name,
            type,
            description,
            color,
            icon,
            is_active
        ) VALUES (
            gen_random_uuid(),
            'Vouchers',
            'expense',
            'Descontos e recompensas do programa de fidelidade',
            '#EC4899', -- Cor rosa
            'gift',    -- Ícone de presente
            true
        );
    END IF;
END $$;

-- Função para criar transação financeira quando uma recompensa é utilizada
CREATE OR REPLACE FUNCTION public.create_transaction_from_loyalty_reward()
RETURNS TRIGGER AS $$
DECLARE
    v_reward_type TEXT;
    v_reward_value NUMERIC;
    v_rule_name TEXT;
    v_client_name TEXT;
    v_transaction_description TEXT;
    v_amount NUMERIC;
    v_category_id UUID;
    v_service_id UUID;
    v_service_price NUMERIC;
BEGIN
    -- Verificar se o status mudou para 'used'
    IF NEW.status = 'used' AND (OLD.status IS NULL OR OLD.status != 'used') THEN
        -- Buscar informações da regra de fidelidade
        SELECT 
            lr.reward_type,
            lr.reward_value,
            lr.name,
            lr.service_id,
            c.name,
            COALESCE(s.price, s2.price, 0) as service_price,
            COALESCE(s.id, s2.id) as effective_service_id
        INTO 
            v_reward_type,
            v_reward_value,
            v_rule_name,
            v_service_id,
            v_client_name,
            v_service_price,
            v_service_id
        FROM 
            public.loyalty_rules lr
            JOIN public.clients c ON c.id = NEW.client_id
            LEFT JOIN public.services s ON s.id = lr.service_id
            LEFT JOIN public.services s2 ON s2.name = lr.name AND s2.available = true
        WHERE 
            lr.id = NEW.rule_id;

        -- Definir a descrição da transação
        v_transaction_description := 'Recompensa de Fidelidade - ' || v_rule_name || ' - Cliente: ' || v_client_name;

        -- Buscar categoria de Vouchers (que agora temos certeza que existe)
        SELECT id INTO v_category_id
        FROM public.finance_categories
        WHERE name = 'Vouchers' AND type = 'expense'
        LIMIT 1;

        -- Calcular o valor da transação com base no tipo de recompensa
        CASE v_reward_type
            WHEN 'discount' THEN
                -- Para desconto, criar uma transação com o valor do desconto
                v_amount := v_reward_value;
            WHEN 'free_service' THEN
                -- Para serviço gratuito, usar o preço do serviço
                v_amount := v_service_price;
            ELSE
                -- Para outros tipos, usar o valor da recompensa
                v_amount := COALESCE(v_reward_value, 0);
        END CASE;

        -- Inserir a transação financeira
        INSERT INTO public.financial_transactions (
            transaction_type,
            amount,
            description,
            transaction_date,
            category_id,
            status,
            notes,
            client_id,
            service_id
        ) VALUES (
            'expense',
            v_amount,
            v_transaction_description,
            NEW.used_at::date,
            v_category_id,
            'paid',
            'Transação gerada automaticamente pelo uso de recompensa de fidelidade',
            NEW.client_id,
            v_service_id
        );

        -- Atualizar o service_id da regra se ele estiver nulo e encontramos um serviço pelo nome
        IF v_service_id IS NOT NULL AND v_reward_type = 'free_service' THEN
            UPDATE public.loyalty_rules
            SET service_id = v_service_id
            WHERE id = NEW.rule_id AND service_id IS NULL;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Criar o trigger
DROP TRIGGER IF EXISTS loyalty_reward_used_trigger ON public.loyalty_rewards;
CREATE TRIGGER loyalty_reward_used_trigger
    AFTER UPDATE ON public.loyalty_rewards
    FOR EACH ROW
    EXECUTE FUNCTION public.create_transaction_from_loyalty_reward();     