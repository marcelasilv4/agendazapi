-- Script para adicionar índices e constraints adicionais
-- Este arquivo contém os índices necessários para melhorar o desempenho
-- e constraints adicionais para garantir a integridade dos dados

-- Índices para tabelas de uso frequente
-- Usuários
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON public.users(role);

-- Clientes
CREATE INDEX IF NOT EXISTS idx_clients_phone ON public.clients(phone);
CREATE INDEX IF NOT EXISTS idx_clients_name ON public.clients(name);
CREATE INDEX IF NOT EXISTS idx_clients_user_id ON public.clients(user_id);

-- Agendamentos
CREATE INDEX IF NOT EXISTS idx_appointments_client_phone ON public.appointments(client_phone);
CREATE INDEX IF NOT EXISTS idx_appointments_appointment_date ON public.appointments(appointment_date);
CREATE INDEX IF NOT EXISTS idx_appointments_status ON public.appointments(status);
CREATE INDEX IF NOT EXISTS idx_appointments_attendant_id ON public.appointments(attendant_id);
CREATE INDEX IF NOT EXISTS idx_appointments_service_id ON public.appointments(service_id);

-- Atendentes
CREATE INDEX IF NOT EXISTS idx_attendants_available ON public.attendants(available);

-- Serviços
CREATE INDEX IF NOT EXISTS idx_services_available ON public.services(available);

-- Instâncias da API Evolution
CREATE INDEX IF NOT EXISTS idx_evolution_api_instances_connection_status ON public.evolution_api_instances(connection_status);
CREATE INDEX IF NOT EXISTS idx_evolution_api_instances_user_id ON public.evolution_api_instances(user_id);

-- Mensagens agendadas
CREATE INDEX IF NOT EXISTS idx_scheduled_messages_status ON public.scheduled_messages(status);
CREATE INDEX IF NOT EXISTS idx_scheduled_messages_scheduled_at ON public.scheduled_messages(scheduled_at);

-- Licenças
CREATE INDEX IF NOT EXISTS idx_licenses_license_key ON public.licenses(license_key);
CREATE INDEX IF NOT EXISTS idx_licenses_status ON public.licenses(status);
CREATE INDEX IF NOT EXISTS idx_licenses_is_active ON public.licenses(is_active);

-- Conversa de IA
CREATE INDEX IF NOT EXISTS idx_ai_conversations_user_id ON public.ai_conversations(user_id);
CREATE INDEX IF NOT EXISTS idx_ai_conversations_is_active ON public.ai_conversations(is_active);

-- Histórico de chat de IA
CREATE INDEX IF NOT EXISTS idx_ai_chat_history_conversation_id ON public.ai_chat_history(conversation_id);
CREATE INDEX IF NOT EXISTS idx_ai_chat_history_role ON public.ai_chat_history(role);

-- Melhoria nos service_assignments para rápida busca
CREATE INDEX IF NOT EXISTS idx_service_assignments_service_id ON public.service_assignments(service_id);
CREATE INDEX IF NOT EXISTS idx_service_assignments_attendant_id ON public.service_assignments(attendant_id);

-- WhatsApp Instances
CREATE INDEX IF NOT EXISTS idx_whatsapp_instances_status ON public.whatsapp_instances(status);
CREATE INDEX IF NOT EXISTS idx_whatsapp_instances_name ON public.whatsapp_instances(name);

-- Constraints adicionais para garantir a integridade dos dados
-- Agendamentos
ALTER TABLE public.appointments 
ADD CONSTRAINT check_appointment_status 
CHECK (status IN ('aguardando_atendimento', 'atendimento_iniciado', 'atendimento_finalizado', 'agendamento_cancelado', 'scheduled', 'completed', 'canceled', 'archived'));

-- Mensagens agendadas
ALTER TABLE public.scheduled_messages
ADD CONSTRAINT check_scheduled_message_status
CHECK (status IN ('pending', 'sent', 'failed'));

-- Mensagens agendadas - Tipo
ALTER TABLE public.scheduled_messages
ADD CONSTRAINT check_scheduled_message_type
CHECK (type IN ('text', 'media'));

-- Histórico de chat IA - Papel
ALTER TABLE public.ai_chat_history
ADD CONSTRAINT check_ai_chat_history_role
CHECK (role IN ('user', 'assistant', 'system'));

-- Licenças - Status
ALTER TABLE public.licenses
ADD CONSTRAINT check_license_status
CHECK (status IN ('pending', 'active', 'expired', 'revoked'));

-- Recompensas de fidelidade - Status
ALTER TABLE public.loyalty_rewards
ADD CONSTRAINT check_loyalty_reward_status
CHECK (status IN ('available', 'used', 'expired'));

-- Documentos de business_data
ALTER TABLE public.business_data
ADD CONSTRAINT check_document_type
CHECK (document_type IN ('cpf', 'cnpj'));

-- Triggers para atualização de timestamps
-- Função para atualizar o timestamp de atualização
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger para todas as tabelas com campo updated_at
DO $$
DECLARE
    t text;
BEGIN
    FOR t IN
        SELECT table_name 
        FROM information_schema.columns 
        WHERE column_name = 'updated_at' 
        AND table_schema = 'public'
    LOOP
        EXECUTE format('
            DROP TRIGGER IF EXISTS update_%s_updated_at ON public.%s;
            CREATE TRIGGER update_%s_updated_at
            BEFORE UPDATE ON public.%s
            FOR EACH ROW
            EXECUTE FUNCTION update_updated_at_column();
        ', t, t, t, t);
    END LOOP;
END
$$;

-- Nota: Este script adiciona índices e constraints importantes ao seu banco
-- de dados. Execute após criar as tabelas principais com supabase_backup.sql 