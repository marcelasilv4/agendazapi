-- Verificar se a extensão já existe e, se não, criar
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Verificar se a extensão foi criada com sucesso
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_extension WHERE extname = 'uuid-ossp'
  ) THEN
    RAISE NOTICE 'Extensão uuid-ossp instalada com sucesso!';
  ELSE
    RAISE EXCEPTION 'Falha ao instalar a extensão uuid-ossp!';
  END IF;
END
$$; 

-- Desabilitar restrições de chave estrangeira durante a importação
SET session_replication_role = 'replica';

-- Configurar o fuso horário para 'America/Sao_Paulo'

alter database postgres 
set timezone to 'America/Sao_Paulo';

-- Criar tabelas

-- Users
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    role TEXT DEFAULT 'user',
    avatar TEXT,
    last_login TIMESTAMP WITH TIME ZONE,
    permissions TEXT[]
);

INSERT INTO "public"."users" 
("id", "created_at", "updated_at", "name", "email", "password", "role", "avatar", "last_login", "permissions") 
VALUES 
(
  '00000000-0000-0000-0000-000000000002', 
  '2025-03-27 02:20:32.209+00', 
  '2025-03-31 05:56:59.731+00', 
  'User', 
  'user@user.com', 
  'user@', 
  'user', 
  null, 
  '2025-03-31 05:57:29.357+00', 
  '{"dashboard","agenda"}'
),
(
  '00000000-0000-0000-0000-000000000001', 
  '2025-03-14 02:08:43.597987+00', 
  '2025-03-26 21:03:53.343+00', 
  'Pack Typebot', 
  'admin@admin.com', 
  'admin@', 
  'admin', 
  'data:image/png;base64', 
  '2025-04-05 23:11:37.615+00', 
  '{}'
);

-- Business Data
CREATE TABLE IF NOT EXISTS public.business_data (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    document_type TEXT NOT NULL CHECK (document_type IN ('cpf', 'cnpj')),
    document_number TEXT NOT NULL,
    trading_name TEXT NOT NULL,
    legal_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT NOT NULL,
    zip_code TEXT NOT NULL,
    address TEXT NOT NULL,
    number TEXT NOT NULL,
    complement TEXT,
    neighborhood TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    logo_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

INSERT INTO public.business_data (id, document_type, document_number, trading_name, legal_name, phone, email, zip_code, address, number, complement, neighborhood, city, state, logo_url, created_at, updated_at) VALUES ('e6a1e7a7-bb56-40fe-b497-8263f696f5f8', 'cnpj', '00000000000000', 'Barbearia do Pack Typebot', 'Barbearia do Pack Typebot', '(11) 9999-9999', 'email@exemplo.com', '00000000', 'Rua 00', '123', 'Sala 01', 'Vila Brasil', 'São Paulo', 'SP', '', '2025-03-14 06:18:49.404532+00', '2025-03-29 19:59:44.293907+00');


-- Business Hours
CREATE TABLE IF NOT EXISTS public.business_hours (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    day_of_week TEXT NOT NULL,
    open_time TEXT,
    close_time TEXT,
    is_closed BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('5bcfdfc8-5b08-45ab-8fca-701bce720f5a', 'Segunda-feira', '09:00:00', '18:00:00', false, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:10.465406+00');
INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('b824698e-3de0-4a29-86fa-fb98a6b4caee', 'Terça-feira', '09:00:00', '18:00:00', false, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:10.569184+00');
INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('bf6f42d5-eb53-4c38-a051-44610d50db2d', 'Quarta-feira', '09:00:00', '18:00:00', false, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:10.692168+00');
INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('1ee2cbee-05d2-4fde-942c-20472db770f1', 'Quinta-feira', '09:00:00', '18:00:00', false, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:10.797586+00');
INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('4230d726-d563-460c-9690-c6bf41e0839c', 'Sexta-feira', '09:00:00', '18:00:00', false, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:10.893558+00');
INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('576bbb6c-32a1-40a2-a1dd-55f0f762f032', 'Sábado', '09:00:00', '18:00:00', false, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:11.007895+00');
INSERT INTO public.business_hours (id, day_of_week, open_time, close_time, is_closed, created_at, updated_at) VALUES ('e2452930-d4a8-4609-8570-a7797d9df7bf', 'Domingo', '09:00:00', '18:00:00', true, '2025-03-14 06:50:24.746068+00', '2025-03-30 22:20:11.105349+00');



-- System Settings
CREATE TABLE IF NOT EXISTS public.system_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    registration_enabled BOOLEAN DEFAULT true
);

-- Customization
CREATE TABLE IF NOT EXISTS public.customization (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    menu_logo TEXT,
    login_logo TEXT,
    dashboard_logo TEXT,
    favicon TEXT,
    primary_color TEXT,
    secondary_color TEXT,
    hover_color TEXT,
    navbar_color TEXT,
    welcome_text TEXT,
    footer_text TEXT,
    site_title TEXT,
    menu_text_color TEXT,
    button_text_color TEXT,
    action_button_color TEXT,
    action_button_hover_color TEXT,
    font_family TEXT,
    font_size TEXT,
    heading_font_family TEXT
);

INSERT INTO "public"."customization" ("id", "created_at", "updated_at", "menu_logo", "login_logo", "dashboard_logo", "favicon", "primary_color", "secondary_color", "hover_color", "navbar_color", "welcome_text", "footer_text", "site_title", "menu_text_color", "button_text_color", "action_button_color", "action_button_hover_color", "font_family", "font_size", "heading_font_family") VALUES ('365cc63d-19d5-46a8-8d1a-48ad66b34fca', '2025-03-14 01:06:37.194+00', '2025-04-04 21:19:06.196+00', 'https://cdn.jsdelivr.net/gh/mathuzabr/img-packtypebot/agendapro.png', 'https://cdn.jsdelivr.net/gh/mathuzabr/img-packtypebot/logo-agendapro-cinza.png', 'https://cdn.jsdelivr.net/gh/mathuzabr/img-packtypebot/agendapro.png', 'https://cdn.jsdelivr.net/gh/mathuzabr/img-packtypebot/icon-192x192.png', '#1A252F', '#2C3E50', '#1A252F', '#2C3E50', 'Bem-vindo ao Agenda PRO', 'Copyright © Agenda PRO', 'Agenda PRO - Sistema de Agendamentos', '#ffffff', '#ffffff', '#1A252F', '#2C3E50', 'Inter, sans-serif', '16px', 'Inter, sans-serif');

-- Attendants
CREATE TABLE IF NOT EXISTS public.attendants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    position TEXT NOT NULL,
    available BOOLEAN DEFAULT true,
    work_days TEXT[] DEFAULT ARRAY['Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta'],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Services
CREATE TABLE IF NOT EXISTS public.services (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    price NUMERIC NOT NULL,
    duration INTEGER NOT NULL,
    available BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Service Assignments
CREATE TABLE IF NOT EXISTS public.service_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    service_id UUID NOT NULL,
    service_name TEXT NOT NULL,
    service_price NUMERIC NOT NULL,
    service_duration INTEGER NOT NULL,
    attendant_id UUID NOT NULL,
    attendant_name TEXT NOT NULL,
    attendant_position TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Schedules
CREATE TABLE IF NOT EXISTS public.schedules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    day TEXT NOT NULL,
    days TEXT[],
    start_time TEXT NOT NULL,
    duration INTEGER NOT NULL,
    available BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Schedule Assignments
CREATE TABLE IF NOT EXISTS public.schedule_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    schedule_id UUID NOT NULL,
    schedule_info TEXT NOT NULL,
    attendant_id UUID NOT NULL,
    attendant_name TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Appointments
CREATE TABLE IF NOT EXISTS public.appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_name TEXT NOT NULL,
    client_phone TEXT NOT NULL,
    attendant_id UUID NOT NULL,
    attendant_name TEXT NOT NULL,
    service_id UUID NOT NULL,
    service_name TEXT NOT NULL,
    service_price NUMERIC NOT NULL,
    service_duration INTEGER NOT NULL,
    appointment_date TEXT NOT NULL,
    appointment_time TEXT NOT NULL,
    appointment_datetime TEXT NOT NULL,
    notes TEXT,
    status TEXT DEFAULT 'scheduled',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para armazenar as instâncias da Evolution API
CREATE TABLE public.evolution_api_instances (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    instance_id text NOT NULL,
    instance_name text NOT NULL,
    connection_status text NOT NULL DEFAULT 'disconnected',
    owner_jid text,
    profile_name text,
    profile_pic_url text,
    integration text NOT NULL DEFAULT 'WHATSAPP-BAILEYS',
    phone_number text,
    business_id text,
    token text NOT NULL,
    client_name text NOT NULL DEFAULT 'evolution2',
    disconnection_reason_code text,
    disconnection_object jsonb,
    disconnection_at timestamp with time zone,
    qr_code jsonb,
    settings jsonb NOT NULL DEFAULT '{
        "rejectCall": false,
        "msgCall": "",
        "groupsIgnore": false,
        "alwaysOnline": false,
        "readMessages": false,
        "readStatus": false,
        "syncFullHistory": false,
        "wavoipToken": ""
    }'::jsonb,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    CONSTRAINT evolution_api_instances_pkey PRIMARY KEY (id)
);

-- Índices para melhorar a performance
CREATE INDEX evolution_api_instances_instance_name_idx ON public.evolution_api_instances (instance_name);
CREATE INDEX evolution_api_instances_connection_status_idx ON public.evolution_api_instances (connection_status);
CREATE INDEX evolution_api_instances_user_id_idx ON public.evolution_api_instances (user_id);

-- Comentários da tabela
COMMENT ON TABLE public.evolution_api_instances IS 'Armazena as instâncias da Evolution API';
COMMENT ON COLUMN public.evolution_api_instances.instance_id IS 'ID único da instância gerado pela Evolution API';
COMMENT ON COLUMN public.evolution_api_instances.instance_name IS 'Nome da instância';
COMMENT ON COLUMN public.evolution_api_instances.connection_status IS 'Status da conexão (connecting, open, close, disconnected)';
COMMENT ON COLUMN public.evolution_api_instances.owner_jid IS 'JID do proprietário da instância';
COMMENT ON COLUMN public.evolution_api_instances.profile_name IS 'Nome do perfil do WhatsApp';
COMMENT ON COLUMN public.evolution_api_instances.profile_pic_url IS 'URL da foto do perfil';
COMMENT ON COLUMN public.evolution_api_instances.integration IS 'Tipo de integração (WHATSAPP-BAILEYS)';
COMMENT ON COLUMN public.evolution_api_instances.phone_number IS 'Número de telefone associado';
COMMENT ON COLUMN public.evolution_api_instances.business_id IS 'ID do negócio no WhatsApp Business';
COMMENT ON COLUMN public.evolution_api_instances.token IS 'Token da instância';
COMMENT ON COLUMN public.evolution_api_instances.client_name IS 'Nome do cliente';
COMMENT ON COLUMN public.evolution_api_instances.disconnection_reason_code IS 'Código do motivo da desconexão';
COMMENT ON COLUMN public.evolution_api_instances.disconnection_object IS 'Objeto com detalhes da desconexão';
COMMENT ON COLUMN public.evolution_api_instances.disconnection_at IS 'Data e hora da desconexão';
COMMENT ON COLUMN public.evolution_api_instances.qr_code IS 'Dados do QR Code para conexão';
COMMENT ON COLUMN public.evolution_api_instances.settings IS 'Configurações da instância';
COMMENT ON COLUMN public.evolution_api_instances.user_id IS 'ID do usuário que criou/atualizou a instância';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.evolution_api_instances ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de instâncias" 
    ON public.evolution_api_instances 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de instâncias" 
    ON public.evolution_api_instances 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de instâncias" 
    ON public.evolution_api_instances 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de instâncias" 
    ON public.evolution_api_instances 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.evolution_api_instances TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = timezone('utc'::text, now());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at
    BEFORE UPDATE ON public.evolution_api_instances
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at(); 

-- Tabela para armazenar as relações entre agendamentos e mensagens agendadas
CREATE TABLE public.appointment_reminders (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    appointment_id uuid NOT NULL,
    scheduled_message_ids uuid[] NOT NULL,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT appointment_reminders_pkey PRIMARY KEY (id),
    CONSTRAINT appointment_reminders_appointment_id_fkey FOREIGN KEY (appointment_id)
        REFERENCES public.appointments(id) ON DELETE CASCADE
);

-- Índices para melhorar a performance
CREATE INDEX appointment_reminders_appointment_id_idx ON public.appointment_reminders (appointment_id);

-- Comentários da tabela
COMMENT ON TABLE public.appointment_reminders IS 'Armazena as relações entre agendamentos e mensagens agendadas para lembretes';
COMMENT ON COLUMN public.appointment_reminders.id IS 'ID único da relação';
COMMENT ON COLUMN public.appointment_reminders.appointment_id IS 'ID do agendamento';
COMMENT ON COLUMN public.appointment_reminders.scheduled_message_ids IS 'IDs das mensagens agendadas para este agendamento';
COMMENT ON COLUMN public.appointment_reminders.created_at IS 'Data de criação do registro';
COMMENT ON COLUMN public.appointment_reminders.updated_at IS 'Data de atualização do registro';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.appointment_reminders ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de appointment_reminders" 
    ON public.appointment_reminders 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de appointment_reminders" 
    ON public.appointment_reminders 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de appointment_reminders" 
    ON public.appointment_reminders 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de appointment_reminders" 
    ON public.appointment_reminders 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.appointment_reminders TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE TRIGGER set_appointment_reminders_updated_at
    BEFORE UPDATE ON public.appointment_reminders
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at(); 

-- Tabela para armazenar mensagens agendadas para envio pelo WhatsApp
CREATE TABLE public.scheduled_messages (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    instance_id uuid NOT NULL,
    instance_name text NOT NULL,
    type text NOT NULL DEFAULT 'text',
    payload jsonb NOT NULL,
    scheduled_at timestamp with time zone NOT NULL,
    status text NOT NULL DEFAULT 'pending',
    error text,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid,
    CONSTRAINT scheduled_messages_pkey PRIMARY KEY (id),
    CONSTRAINT scheduled_messages_instance_id_fkey FOREIGN KEY (instance_id)
        REFERENCES public.evolution_api_instances(id) ON DELETE CASCADE,
    CONSTRAINT scheduled_messages_status_check CHECK (status IN ('pending', 'sent', 'failed'))
);

-- Índices para melhorar a performance
CREATE INDEX scheduled_messages_instance_id_idx ON public.scheduled_messages (instance_id);
CREATE INDEX scheduled_messages_status_idx ON public.scheduled_messages (status);
CREATE INDEX scheduled_messages_scheduled_at_idx ON public.scheduled_messages (scheduled_at);
CREATE INDEX scheduled_messages_user_id_idx ON public.scheduled_messages (user_id);

-- Comentários da tabela
COMMENT ON TABLE public.scheduled_messages IS 'Armazena mensagens agendadas para envio via WhatsApp';
COMMENT ON COLUMN public.scheduled_messages.id IS 'ID único da mensagem agendada';
COMMENT ON COLUMN public.scheduled_messages.instance_id IS 'ID da instância do WhatsApp';
COMMENT ON COLUMN public.scheduled_messages.instance_name IS 'Nome da instância do WhatsApp';
COMMENT ON COLUMN public.scheduled_messages.type IS 'Tipo de mensagem (text, media)';
COMMENT ON COLUMN public.scheduled_messages.payload IS 'Conteúdo da mensagem (número, texto, mídia)';
COMMENT ON COLUMN public.scheduled_messages.scheduled_at IS 'Data e hora agendada para envio';
COMMENT ON COLUMN public.scheduled_messages.status IS 'Status da mensagem (pending, sent, failed)';
COMMENT ON COLUMN public.scheduled_messages.error IS 'Mensagem de erro, se houver';
COMMENT ON COLUMN public.scheduled_messages.user_id IS 'ID do usuário que agendou a mensagem';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.scheduled_messages ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de mensagens agendadas" 
    ON public.scheduled_messages 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de mensagens agendadas" 
    ON public.scheduled_messages 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de mensagens agendadas" 
    ON public.scheduled_messages 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de mensagens agendadas" 
    ON public.scheduled_messages 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.scheduled_messages TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE TRIGGER set_scheduled_messages_updated_at
    BEFORE UPDATE ON public.scheduled_messages
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- WhatsApp Instances
CREATE TABLE IF NOT EXISTS public.whatsapp_instances (
    id SERIAL PRIMARY KEY,
    name VARCHAR NOT NULL,
    status VARCHAR NOT NULL,
    api_url VARCHAR,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- Tabela de regras de fidelidade
CREATE TABLE IF NOT EXISTS public.loyalty_rules (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  appointments_required INTEGER NOT NULL,
  reward_type TEXT NOT NULL, -- 'discount', 'free_service', 'bonus', etc.
  reward_value NUMERIC, -- valor do desconto ou id do serviço (para serviço gratuito)
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Tabela para armazenar os clientes
CREATE TABLE public.clients (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    name text NOT NULL,
    phone text NOT NULL,
    zip_code text,
    street text,
    neighborhood text,
    complement text,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    CONSTRAINT clients_pkey PRIMARY KEY (id)
);

-- Índices para melhorar a performance
CREATE INDEX clients_phone_idx ON public.clients (phone);
CREATE INDEX clients_name_idx ON public.clients (name);
CREATE INDEX clients_user_id_idx ON public.clients (user_id);

-- Comentários da tabela
COMMENT ON TABLE public.clients IS 'Armazena os dados dos clientes';
COMMENT ON COLUMN public.clients.name IS 'Nome do cliente';
COMMENT ON COLUMN public.clients.phone IS 'Telefone do cliente (prefixo 55 adicionado automaticamente para uso interno)';
COMMENT ON COLUMN public.clients.zip_code IS 'CEP do cliente';
COMMENT ON COLUMN public.clients.street IS 'Rua do cliente';
COMMENT ON COLUMN public.clients.neighborhood IS 'Bairro do cliente';
COMMENT ON COLUMN public.clients.complement IS 'Complemento do endereço';
COMMENT ON COLUMN public.clients.user_id IS 'ID do usuário que criou/atualizou o cliente';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de clientes" 
    ON public.clients 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de clientes" 
    ON public.clients 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de clientes" 
    ON public.clients 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de clientes" 
    ON public.clients 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.clients TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE TRIGGER set_updated_at_clients
    BEFORE UPDATE ON public.clients
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Trigger para criar ou atualizar cliente ao criar agendamento
CREATE OR REPLACE FUNCTION create_or_update_client_from_appointment()
RETURNS TRIGGER AS $$
DECLARE
  formatted_phone TEXT;
BEGIN
  -- Garantir que o telefone comece com 55
  formatted_phone := CASE
    WHEN NEW.client_phone IS NULL THEN NULL
    WHEN NEW.client_phone LIKE '55%' THEN NEW.client_phone
    ELSE CONCAT('55', NEW.client_phone)
  END;
  
  -- Verifica se já existe um cliente com este telefone
  IF EXISTS (SELECT 1 FROM public.clients WHERE phone = formatted_phone) THEN
    -- Atualiza o nome se necessário
    UPDATE public.clients 
    SET name = NEW.client_name, updated_at = now()
    WHERE phone = formatted_phone AND name != NEW.client_name;
  ELSE
    -- Cria um novo cliente
    INSERT INTO public.clients (name, phone)
    VALUES (NEW.client_name, formatted_phone);
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Adicionar trigger para a tabela appointments
CREATE TRIGGER create_client_on_appointment
    AFTER INSERT OR UPDATE ON public.appointments
    FOR EACH ROW
    EXECUTE FUNCTION create_or_update_client_from_appointment(); 

-- Tabela de progresso de fidelidade de clientes
CREATE TABLE IF NOT EXISTS public.loyalty_progress (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  appointments_count INTEGER DEFAULT 0,
  rewards_earned INTEGER DEFAULT 0,
  rewards_used INTEGER DEFAULT 0,
  last_appointment_date TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);      


-- Tabela para registrar recompensas aplicadas
CREATE TABLE IF NOT EXISTS public.loyalty_rewards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  rule_id UUID NOT NULL REFERENCES public.loyalty_rules(id) ON DELETE CASCADE,
  appointment_id UUID REFERENCES public.appointments(id),
  status TEXT NOT NULL DEFAULT 'available', -- 'available', 'used', 'expired'
  used_at TIMESTAMP WITH TIME ZONE,
  expires_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Adicionar índices para otimizar consultas
CREATE INDEX IF NOT EXISTS idx_loyalty_progress_client_id ON public.loyalty_progress(client_id);
CREATE INDEX IF NOT EXISTS idx_loyalty_rewards_client_id ON public.loyalty_rewards(client_id);
CREATE INDEX IF NOT EXISTS idx_loyalty_rewards_rule_id ON public.loyalty_rewards(rule_id);
CREATE INDEX IF NOT EXISTS idx_loyalty_rewards_status ON public.loyalty_rewards(status);


-- Tabela para armazenar as configurações globais da Evolution API
CREATE TABLE public.evolution_api_settings (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    base_url text NOT NULL,
    api_key text NOT NULL,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    CONSTRAINT evolution_api_settings_pkey PRIMARY KEY (id)
);

-- Comentários da tabela
COMMENT ON TABLE public.evolution_api_settings IS 'Armazena as configurações globais da Evolution API';
COMMENT ON COLUMN public.evolution_api_settings.base_url IS 'URL base da Evolution API';
COMMENT ON COLUMN public.evolution_api_settings.api_key IS 'Chave global da API';
COMMENT ON COLUMN public.evolution_api_settings.user_id IS 'ID do usuário que criou/atualizou as configurações';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.evolution_api_settings ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de configurações" 
    ON public.evolution_api_settings 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de configurações" 
    ON public.evolution_api_settings 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de configurações" 
    ON public.evolution_api_settings 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de configurações" 
    ON public.evolution_api_settings 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.evolution_api_settings TO postgres, anon, authenticated, service_role;

-- Tabela para armazenar os contatos
CREATE TABLE public.evolution_api_contacts (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    instance_id uuid REFERENCES public.evolution_api_instances(id) ON DELETE CASCADE,
    jid text NOT NULL,
    name text,
    push_name text,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT evolution_api_contacts_pkey PRIMARY KEY (id)
);

-- Tabela para armazenar as mensagens
CREATE TABLE public.evolution_api_messages (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    instance_id uuid REFERENCES public.evolution_api_instances(id) ON DELETE CASCADE,
    message_id text NOT NULL,
    from_me boolean NOT NULL DEFAULT false,
    to_jid text NOT NULL,
    content text,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT evolution_api_messages_pkey PRIMARY KEY (id)
);

-- Tabela para armazenar os chats
CREATE TABLE public.evolution_api_chats (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    instance_id uuid REFERENCES public.evolution_api_instances(id) ON DELETE CASCADE,
    jid text NOT NULL,
    name text,
    is_group boolean NOT NULL DEFAULT false,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT evolution_api_chats_pkey PRIMARY KEY (id)
);

-- Índices para melhorar a performance
CREATE INDEX evolution_api_contacts_instance_id_idx ON public.evolution_api_contacts (instance_id);
CREATE INDEX evolution_api_messages_instance_id_idx ON public.evolution_api_messages (instance_id);
CREATE INDEX evolution_api_chats_instance_id_idx ON public.evolution_api_chats (instance_id);

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.evolution_api_contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evolution_api_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evolution_api_chats ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de contatos" 
    ON public.evolution_api_contacts 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de contatos" 
    ON public.evolution_api_contacts 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de contatos" 
    ON public.evolution_api_contacts 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de contatos" 
    ON public.evolution_api_contacts 
    FOR DELETE 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para leitura de mensagens" 
    ON public.evolution_api_messages 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de mensagens" 
    ON public.evolution_api_messages 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de mensagens" 
    ON public.evolution_api_messages 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de mensagens" 
    ON public.evolution_api_messages 
    FOR DELETE 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para leitura de chats" 
    ON public.evolution_api_chats 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de chats" 
    ON public.evolution_api_chats 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de chats" 
    ON public.evolution_api_chats 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de chats" 
    ON public.evolution_api_chats 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.evolution_api_contacts TO postgres, anon, authenticated, service_role;
GRANT ALL ON public.evolution_api_messages TO postgres, anon, authenticated, service_role;
GRANT ALL ON public.evolution_api_chats TO postgres, anon, authenticated, service_role;

-- Triggers para atualizar o updated_at automaticamente
CREATE TRIGGER set_updated_at_contacts
    BEFORE UPDATE ON public.evolution_api_contacts
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_messages
    BEFORE UPDATE ON public.evolution_api_messages
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_chats
    BEFORE UPDATE ON public.evolution_api_chats
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at(); 

-- Adicionar o campo message_type à tabela evolution_api_messages
ALTER TABLE public.evolution_api_messages
ADD COLUMN message_type text;

-- Adicionar campo raw_data para armazenar os dados originais do webhook
ALTER TABLE public.evolution_api_messages
ADD COLUMN raw_data jsonb;

ALTER TABLE public.evolution_api_contacts
ADD COLUMN raw_data jsonb;

ALTER TABLE public.evolution_api_chats
ADD COLUMN raw_data jsonb;

-- Comentários para os novos campos
COMMENT ON COLUMN public.evolution_api_messages.message_type IS 'Tipo da mensagem (text, image, video, audio, etc.)';
COMMENT ON COLUMN public.evolution_api_messages.raw_data IS 'Dados originais da mensagem recebida pelo webhook';
COMMENT ON COLUMN public.evolution_api_contacts.raw_data IS 'Dados originais do contato recebido pelo webhook';
COMMENT ON COLUMN public.evolution_api_chats.raw_data IS 'Dados originais do chat recebido pelo webhook';

-- Índices para o novo campo
CREATE INDEX evolution_api_messages_message_type_idx ON public.evolution_api_messages (message_type); 

-- Tabela para armazenar as mensagens personalizadas
CREATE TABLE public.custom_messages (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    message_name text NOT NULL,
    template text NOT NULL,
    category text NOT NULL,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    CONSTRAINT custom_messages_pkey PRIMARY KEY (id)
);

-- Índices para melhorar a performance
CREATE INDEX custom_messages_category_idx ON public.custom_messages (category);
CREATE INDEX custom_messages_user_id_idx ON public.custom_messages (user_id);

-- Comentários da tabela
COMMENT ON TABLE public.custom_messages IS 'Armazena as mensagens personalizadas para WhatsApp';
COMMENT ON COLUMN public.custom_messages.message_name IS 'Nome identificador da mensagem';
COMMENT ON COLUMN public.custom_messages.template IS 'Template da mensagem com variáveis';
COMMENT ON COLUMN public.custom_messages.category IS 'Categoria da mensagem (Confirmação, Lembrete, etc)';
COMMENT ON COLUMN public.custom_messages.user_id IS 'ID do usuário que criou/atualizou a mensagem';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.custom_messages ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de mensagens" 
    ON public.custom_messages 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de mensagens" 
    ON public.custom_messages 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de mensagens" 
    ON public.custom_messages 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de mensagens" 
    ON public.custom_messages 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.custom_messages TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE TRIGGER set_updated_at_custom_messages
    BEFORE UPDATE ON public.custom_messages
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Inserir dados iniciais
INSERT INTO public.custom_messages (message_name, template, category) VALUES
('Confirmação de Agendamento', 'Olá, $nome! 😊 Seu agendamento foi confirmado com sucesso! 📅 $data às $horario. Atendimento: $servico com $atendente. Se precisar remarcar, nos avise. Até lá! 😉', 'Confirmação'),
('Lembrete de Agendamento', 'Oi, $nome! Só passando para lembrar do seu agendamento. 📅 $data às $horario. Atendimento: $servico com $atendente. Qualquer dúvida, estamos à disposição!', 'Lembrete'),
('Reagendamento Confirmado', 'Olá, $nome! Seu agendamento foi remarcado com sucesso. 📅 $data às $horario Atendimento: $servico com $atendente. Nos vemos em breve!', 'Reagendamento'),
('Cancelamento de Agendamento', 'Oi, $nome. 😔 Seu agendamento para $servico com $atendente em $data às $horario, foi cancelado. Se precisar reagendar, estamos à disposição!', 'Cancelamento'); 
  

-- Tabela para armazenar as configurações de IA
CREATE TABLE public.ai_settings (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    openai_api_key text NOT NULL,
    model text NOT NULL DEFAULT 'gpt-3.5-turbo',
    system_prompt text NOT NULL,
    temperature numeric NOT NULL DEFAULT 0.7,
    max_tokens integer NOT NULL DEFAULT 1000,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    CONSTRAINT ai_settings_pkey PRIMARY KEY (id)
);

-- Comentários da tabela
COMMENT ON TABLE public.ai_settings IS 'Armazena as configurações de inteligência artificial';
COMMENT ON COLUMN public.ai_settings.openai_api_key IS 'Chave da API da OpenAI';
COMMENT ON COLUMN public.ai_settings.model IS 'Modelo de IA a ser utilizado (ex: gpt-3.5-turbo, gpt-4)';
COMMENT ON COLUMN public.ai_settings.system_prompt IS 'Prompt do sistema que define o comportamento da IA';
COMMENT ON COLUMN public.ai_settings.temperature IS 'Parâmetro de temperatura que afeta a aleatoriedade das respostas (0-2)';
COMMENT ON COLUMN public.ai_settings.max_tokens IS 'Número máximo de tokens na resposta';
COMMENT ON COLUMN public.ai_settings.user_id IS 'ID do usuário que criou/atualizou as configurações';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.ai_settings ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de configurações de IA" 
    ON public.ai_settings 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para criação de configurações de IA" 
    ON public.ai_settings 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de configurações de IA" 
    ON public.ai_settings 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de configurações de IA" 
    ON public.ai_settings 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.ai_settings TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE TRIGGER set_updated_at_ai_settings
    BEFORE UPDATE ON public.ai_settings
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at(); 

-- Tabela para armazenar a base de conhecimento da IA
CREATE TABLE public.ai_knowledge_base (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    title text NOT NULL,
    content text NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb,
    user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
    ai_settings_id uuid REFERENCES public.ai_settings(id) ON DELETE SET NULL,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT ai_knowledge_base_pkey PRIMARY KEY (id)
);

-- Adicionar indices para melhorar a performance
CREATE INDEX ai_knowledge_base_ai_settings_id_idx ON public.ai_knowledge_base (ai_settings_id);
CREATE INDEX ai_knowledge_base_user_id_idx ON public.ai_knowledge_base (user_id);
CREATE INDEX ai_knowledge_base_title_idx ON public.ai_knowledge_base (title);

-- Criar indices para busca de texto
CREATE INDEX ai_knowledge_base_content_gin_idx ON public.ai_knowledge_base
USING gin(to_tsvector('portuguese', content));

CREATE INDEX ai_knowledge_base_content_gin_english_idx ON public.ai_knowledge_base
USING gin(to_tsvector('english', content));

-- Comentarios da tabela
COMMENT ON TABLE public.ai_knowledge_base IS 'Base de conhecimento para IA';
COMMENT ON COLUMN public.ai_knowledge_base.title IS 'Titulo do documento';
COMMENT ON COLUMN public.ai_knowledge_base.content IS 'Conteudo do documento';
COMMENT ON COLUMN public.ai_knowledge_base.metadata IS 'Metadados em JSON';
COMMENT ON COLUMN public.ai_knowledge_base.user_id IS 'ID do usuario';
COMMENT ON COLUMN public.ai_knowledge_base.ai_settings_id IS 'ID da configuracao IA';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.ai_knowledge_base ENABLE ROW LEVEL SECURITY;

-- Politicas de acesso
CREATE POLICY "Acesso publico select" 
    ON public.ai_knowledge_base 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso publico insert" 
    ON public.ai_knowledge_base 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso publico update" 
    ON public.ai_knowledge_base 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso publico delete" 
    ON public.ai_knowledge_base 
    FOR DELETE 
    TO public 
    USING (true);

-- Permissoes
GRANT ALL ON public.ai_knowledge_base TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at
CREATE TRIGGER set_updated_at_ai_knowledge_base
    BEFORE UPDATE ON public.ai_knowledge_base
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at(); 

-- Tabela para armazenar o histórico de conversas com a IA
CREATE TABLE public.ai_chat_history (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    conversation_id uuid NOT NULL,
    role text NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
    content text NOT NULL,
    timestamp timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    ai_settings_id uuid REFERENCES public.ai_settings(id) ON DELETE SET NULL,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    metadata jsonb DEFAULT '{}'::jsonb,
    CONSTRAINT ai_chat_history_pkey PRIMARY KEY (id)
);

-- Tabela para armazenar informações sobre as conversas 
CREATE TABLE public.ai_conversations (
    id uuid NOT NULL DEFAULT uuid_generate_v4(),
    title text,
    created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
    user_id uuid REFERENCES auth.users(id),
    ai_settings_id uuid REFERENCES public.ai_settings(id) ON DELETE SET NULL,
    is_active boolean DEFAULT true,
    last_message_at timestamp with time zone,
    CONSTRAINT ai_conversations_pkey PRIMARY KEY (id)
);

-- Adicionar chave estrangeira para conversation_id na tabela ai_chat_history
ALTER TABLE public.ai_chat_history 
    ADD CONSTRAINT ai_chat_history_conversation_id_fkey 
    FOREIGN KEY (conversation_id) 
    REFERENCES public.ai_conversations(id) 
    ON DELETE CASCADE;

-- Adicionar índice para melhorar performance de busca
CREATE INDEX ai_chat_history_conversation_id_idx ON public.ai_chat_history (conversation_id);
CREATE INDEX ai_chat_history_user_id_idx ON public.ai_chat_history (user_id);
CREATE INDEX ai_conversations_user_id_idx ON public.ai_conversations (user_id);
CREATE INDEX ai_conversations_updated_at_idx ON public.ai_conversations (updated_at DESC);

-- Comentários da tabela
COMMENT ON TABLE public.ai_chat_history IS 'Armazena o histórico de mensagens trocadas com a IA';
COMMENT ON COLUMN public.ai_chat_history.conversation_id IS 'ID da conversa a qual esta mensagem pertence';
COMMENT ON COLUMN public.ai_chat_history.role IS 'Papel da mensagem: user (usuário), assistant (IA) ou system (prompt do sistema)';
COMMENT ON COLUMN public.ai_chat_history.content IS 'Conteúdo da mensagem';
COMMENT ON COLUMN public.ai_chat_history.timestamp IS 'Momento exato em que a mensagem foi enviada/recebida';
COMMENT ON COLUMN public.ai_chat_history.user_id IS 'ID do usuário que está conversando com a IA';
COMMENT ON COLUMN public.ai_chat_history.ai_settings_id IS 'ID das configurações de IA usadas nesta conversa';
COMMENT ON COLUMN public.ai_chat_history.metadata IS 'Metadados adicionais da mensagem em formato JSON';

COMMENT ON TABLE public.ai_conversations IS 'Armazena informações sobre conversas com a IA';
COMMENT ON COLUMN public.ai_conversations.title IS 'Título/nome da conversa';
COMMENT ON COLUMN public.ai_conversations.user_id IS 'ID do usuário que iniciou a conversa';
COMMENT ON COLUMN public.ai_conversations.ai_settings_id IS 'ID das configurações de IA usadas nesta conversa';
COMMENT ON COLUMN public.ai_conversations.is_active IS 'Indica se a conversa está ativa ou arquivada';
COMMENT ON COLUMN public.ai_conversations.last_message_at IS 'Timestamp da última mensagem na conversa';

-- Habilitar Row Level Security (RLS)
ALTER TABLE public.ai_chat_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversations ENABLE ROW LEVEL SECURITY;

-- Políticas de RLS para acesso público (simplificado para desenvolvimento)
CREATE POLICY "Acesso público para leitura de histórico de chat" 
    ON public.ai_chat_history 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para inserção de histórico de chat" 
    ON public.ai_chat_history 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de histórico de chat" 
    ON public.ai_chat_history 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de histórico de chat" 
    ON public.ai_chat_history 
    FOR DELETE 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para leitura de conversas" 
    ON public.ai_conversations 
    FOR SELECT 
    TO public 
    USING (true);

CREATE POLICY "Acesso público para inserção de conversas" 
    ON public.ai_conversations 
    FOR INSERT 
    TO public 
    WITH CHECK (true);

CREATE POLICY "Acesso público para atualização de conversas" 
    ON public.ai_conversations 
    FOR UPDATE 
    TO public 
    USING (true) 
    WITH CHECK (true);

CREATE POLICY "Acesso público para exclusão de conversas" 
    ON public.ai_conversations 
    FOR DELETE 
    TO public 
    USING (true);

-- Conceder permissões
GRANT ALL ON public.ai_chat_history TO postgres, anon, authenticated, service_role;
GRANT ALL ON public.ai_conversations TO postgres, anon, authenticated, service_role;

-- Trigger para atualizar o updated_at automaticamente
CREATE TRIGGER set_updated_at_ai_chat_history
    BEFORE UPDATE ON public.ai_chat_history
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_ai_conversations
    BEFORE UPDATE ON public.ai_conversations
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();



-- Licenses
CREATE TABLE IF NOT EXISTS public.licenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    license_key TEXT NOT NULL UNIQUE,
    client_name TEXT NOT NULL,
    license_type TEXT DEFAULT 'standard',
    activation_date TIMESTAMP WITH TIME ZONE,
    expiration_date TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT FALSE,
    status TEXT DEFAULT 'pending',
    max_installations INTEGER DEFAULT 1,
    current_installations INTEGER DEFAULT 0,
    last_check TIMESTAMP WITH TIME ZONE,
    last_ip TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES public.users(id)
);



-- Trigger para atualizar o last_message_at na tabela de conversas
CREATE OR REPLACE FUNCTION update_conversation_last_message_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.ai_conversations
  SET last_message_at = NEW.timestamp
  WHERE id = NEW.conversation_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_conversation_timestamp
    AFTER INSERT ON public.ai_chat_history
    FOR EACH ROW
    EXECUTE FUNCTION update_conversation_last_message_timestamp(); 

-- Funções do banco de dados
CREATE OR REPLACE FUNCTION create_appointments_table_if_not_exists()
RETURNS void AS $$
BEGIN
    -- Função já cumpriu seu propósito na criação inicial
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION check_license_validity(license_key TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    is_valid BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM public.licenses 
        WHERE licenses.license_key = check_license_validity.license_key 
        AND is_active = TRUE 
        AND (expiration_date IS NULL OR expiration_date > NOW())
    ) INTO is_valid;
    
    RETURN is_valid;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION activate_license(license_key TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    success BOOLEAN := FALSE;
BEGIN
    UPDATE public.licenses 
    SET 
        is_active = TRUE,
        activation_date = NOW(),
        current_installations = current_installations + 1,
        status = CASE 
            WHEN status = 'pending' THEN 'active'
            ELSE status
        END,
        last_check = NOW(),
        updated_at = NOW()
    WHERE 
        licenses.license_key = activate_license.license_key
        AND (status = 'pending' OR status = 'active')
        AND current_installations < max_installations
        AND (expiration_date IS NULL OR expiration_date > NOW());
    
    IF FOUND THEN
        success := TRUE;
    END IF;
    
    RETURN success;
END;
$$ LANGUAGE plpgsql;

-- Habilitar as restrições de chave estrangeira novamente
SET session_replication_role = 'origin';