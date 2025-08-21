-- Script para configurar políticas RLS (Row Level Security)
-- Este arquivo configura as políticas de segurança por linha para proteger os dados

-- Habilitar RLS para tabelas principais
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evolution_api_instances ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evolution_api_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_chat_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_knowledge_base ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scheduled_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.licenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.whatsapp_instances ENABLE ROW LEVEL SECURITY;

-- Função auxiliar para verificar se o usuário é administrador
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    SELECT role = 'admin' 
    FROM public.users 
    WHERE id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Políticas para usuários
CREATE POLICY select_own_user ON public.users 
    FOR SELECT 
    USING (id = auth.uid() OR is_admin());

CREATE POLICY update_own_user ON public.users 
    FOR UPDATE 
    USING (id = auth.uid() OR is_admin());

CREATE POLICY admin_all_users ON public.users 
    FOR ALL 
    USING (is_admin());

-- Políticas para clientes
CREATE POLICY select_own_clients ON public.clients 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_clients ON public.clients 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_clients ON public.clients 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_clients ON public.clients 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para agendamentos
CREATE POLICY select_appointments ON public.appointments 
    FOR SELECT 
    USING (TRUE);  -- Todos os usuários autenticados podem ver agendamentos

CREATE POLICY insert_appointments ON public.appointments 
    FOR INSERT 
    WITH CHECK (TRUE);  -- Todos os usuários autenticados podem inserir agendamentos

CREATE POLICY update_appointments ON public.appointments 
    FOR UPDATE 
    USING (TRUE);  -- Todos os usuários autenticados podem atualizar agendamentos

CREATE POLICY delete_appointments ON public.appointments 
    FOR DELETE 
    USING (is_admin());  -- Apenas administradores podem excluir agendamentos

-- Políticas para instâncias da API Evolution
CREATE POLICY select_own_instances ON public.evolution_api_instances 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_instances ON public.evolution_api_instances 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_instances ON public.evolution_api_instances 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_instances ON public.evolution_api_instances 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para configurações da API Evolution
CREATE POLICY select_own_evolution_settings ON public.evolution_api_settings 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_evolution_settings ON public.evolution_api_settings 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_evolution_settings ON public.evolution_api_settings 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_evolution_settings ON public.evolution_api_settings 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para configurações de IA
CREATE POLICY select_own_ai_settings ON public.ai_settings 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_ai_settings ON public.ai_settings 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_ai_settings ON public.ai_settings 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_ai_settings ON public.ai_settings 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para conversas de IA
CREATE POLICY select_own_ai_conversations ON public.ai_conversations 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_ai_conversations ON public.ai_conversations 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_ai_conversations ON public.ai_conversations 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_ai_conversations ON public.ai_conversations 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para histórico de chat de IA
CREATE POLICY select_own_ai_chat_history ON public.ai_chat_history 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_ai_chat_history ON public.ai_chat_history 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_ai_chat_history ON public.ai_chat_history 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_ai_chat_history ON public.ai_chat_history 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para base de conhecimento de IA
CREATE POLICY select_own_knowledge_base ON public.ai_knowledge_base 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_knowledge_base ON public.ai_knowledge_base 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_knowledge_base ON public.ai_knowledge_base 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_knowledge_base ON public.ai_knowledge_base 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para mensagens personalizadas
CREATE POLICY select_own_custom_messages ON public.custom_messages 
    FOR SELECT 
    USING (user_id = auth.uid() OR user_id IS NULL OR is_admin());

CREATE POLICY insert_own_custom_messages ON public.custom_messages 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_custom_messages ON public.custom_messages 
    FOR UPDATE 
    USING (user_id = auth.uid() OR user_id IS NULL OR is_admin());

CREATE POLICY delete_own_custom_messages ON public.custom_messages 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para mensagens agendadas
CREATE POLICY select_own_scheduled_messages ON public.scheduled_messages 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_own_scheduled_messages ON public.scheduled_messages 
    FOR INSERT 
    WITH CHECK (user_id = auth.uid() OR is_admin());

CREATE POLICY update_own_scheduled_messages ON public.scheduled_messages 
    FOR UPDATE 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY delete_own_scheduled_messages ON public.scheduled_messages 
    FOR DELETE 
    USING (user_id = auth.uid() OR is_admin());

-- Políticas para licenças
CREATE POLICY select_own_licenses ON public.licenses 
    FOR SELECT 
    USING (user_id = auth.uid() OR is_admin());

CREATE POLICY insert_licenses ON public.licenses 
    FOR INSERT 
    WITH CHECK (is_admin());

CREATE POLICY update_licenses ON public.licenses 
    FOR UPDATE 
    USING (is_admin());

CREATE POLICY delete_licenses ON public.licenses 
    FOR DELETE 
    USING (is_admin());

-- Políticas para regras de fidelidade
CREATE POLICY select_loyalty_rules ON public.loyalty_rules 
    FOR SELECT 
    USING (TRUE);  -- Todos os usuários autenticados podem ver regras de fidelidade

CREATE POLICY insert_loyalty_rules ON public.loyalty_rules 
    FOR INSERT 
    WITH CHECK (is_admin());

CREATE POLICY update_loyalty_rules ON public.loyalty_rules 
    FOR UPDATE 
    USING (is_admin());

CREATE POLICY delete_loyalty_rules ON public.loyalty_rules 
    FOR DELETE 
    USING (is_admin());

-- Políticas para WhatsApp Instances
CREATE POLICY select_whatsapp_instances ON public.whatsapp_instances 
    FOR SELECT 
    USING (TRUE);  -- Todos os usuários autenticados podem ver instâncias de WhatsApp

CREATE POLICY insert_whatsapp_instances ON public.whatsapp_instances 
    FOR INSERT 
    WITH CHECK (is_admin());  -- Apenas administradores podem criar instâncias de WhatsApp

CREATE POLICY update_whatsapp_instances ON public.whatsapp_instances 
    FOR UPDATE 
    USING (is_admin());  -- Apenas administradores podem atualizar instâncias de WhatsApp

CREATE POLICY delete_whatsapp_instances ON public.whatsapp_instances 
    FOR DELETE 
    USING (is_admin());  -- Apenas administradores podem excluir instâncias de WhatsApp

-- Nota: Este script adiciona políticas RLS essenciais para proteger os dados
-- por usuário. Execute após criar as tabelas principais com supabase_backup.sql 