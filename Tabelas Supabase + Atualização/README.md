# Backup e Restauração do Supabase

Este diretório contém scripts para backup e restauração da estrutura e dados do banco de dados Supabase para o sistema AGENDA PRO v4

## Arquivos Incluídos

1. `supabase_backup.sql` - Script para criar a estrutura do banco de dados (tabelas, funções, etc.)
2. `indices_constraints.sql` - Script para adicionar índices, constraints e triggers adicionais
3. `rls_policies.sql` - Script para configurar políticas de segurança por linha (RLS)
4. `permissions.sql` - Script para configurar as permissões do banco de dados
5. `supabase_atualizacao_21042025.sql` - Script para atualizar o banco de dados
6. `supabase_atualizacao_22042025.sql` - Script para atualizar o banco de dados
7. `supabase_atualizacao_28042025.sql` - Script para atualizar o banco de dados para usar a última versão

### Estrutura do Banco de Dados

Os arquivos `sql` contido neste zip, já contém toda a estrutura básica do banco de dados.

## Como Importar em uma Conta do Supabase

1. Crie um novo projeto no Supabase
2. Vá para "SQL Editor"
3. Execute os scripts na seguinte ordem:
   - `supabase_backup.sql` - Para criar a estrutura básica das tabelas
   - `indices_constraints.sql` - Para adicionar índices, constraints e triggers
   - `rls_policies.sql` - Para configurar as políticas de segurança (RLS)
   - `permissions.sql` - Para configurar as permissões
   - `supabase_atualizacao_21042025.sql` - Script para atualizar o banco de dados
   - `supabase_atualizacao_22042025.sql` - Script para atualizar o banco de dados
   - `supabase_atualizacao_28042025.sql` - Script para atualizar o banco de dados para usar a última versão

## Notas Importantes

- O script de backup é completo e inclui todas as tabelas do sistema AGENDAPRO
- A extensão uuid-ossp é necessária e deve ser instalada antes de criar as tabelas
- As tabelas são criadas na ordem correta para respeitar as chaves estrangeiras
- As restrições de chave estrangeira são desabilitadas durante a importação e reabilitadas no final
- As políticas RLS protegem os dados por usuário e garantem a segurança do acesso
- Os índices melhoram significativamente o desempenho das consultas mais frequentes
- As constraints adicionais garantem a integridade dos dados
- Se ocorrerem erros durante a importação, verifique se não há conflitos de IDs ou restrições de integridade
