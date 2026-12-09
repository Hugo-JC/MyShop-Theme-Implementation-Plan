# Modelo de Dados Proposto

> Modelo lógico inicial. Não é SQL final nem migration. Confirmar convenções do Medusa v2 e relações disponíveis antes de implementar.

## Entidades da plataforma

### MyShopStore
- `id`
- `name`
- `slug`
- `owner_id` ou associação a utilizadores/organizações
- `status`
- `created_at`
- `updated_at`

### StoreDomain
- `id`
- `store_id`
- `hostname` (único após normalização)
- `is_primary`
- `verification_status`
- `created_at`

### ThemeRelease
- `id`
- `theme_id`
- `version`
- `engine_api_version`
- `manifest`
- `release_status`
- `released_at`

Restrição única: `(theme_id, version)`.

### ThemeInstallation
- `id`
- `store_id` (único se a primeira versão permitir apenas um tema ativo por loja)
- `theme_id`
- `theme_version`
- `installed_at`
- `status`

### ThemeSettings
- `id`
- `installation_id`
- `settings_json`
- `schema_version`
- `updated_at`

### StorePage
- `id`
- `store_id`
- `page_type`
- `page_key` (ex.: homepage, collection slug, page slug)
- `draft_revision_id`
- `published_revision_id`

### PageRevision
- `id`
- `page_id`
- `revision_number`
- `sections_json`
- `created_by`
- `created_at`
- `status`

### ThemePublication
- `id`
- `store_id`
- `theme_installation_id`
- `publication_number`
- `settings_snapshot`
- `page_revision_refs`
- `published_by`
- `published_at`

### ThemeAsset
- `id`
- `store_id`
- `storage_key`
- `mime_type`
- `size_bytes`
- `metadata`
- `created_at`

## Regras de integridade

- Domínio normalizado deve ser único globalmente.
- Configurações pertencem a uma instalação de tema.
- Página pertence a uma loja.
- Revisão pertence a uma página.
- Publicação é imutável.
- Todas as relações devem ser verificadas por tenant.
- Usar índices em `store_id`, hostname, theme ID/version e colunas de consulta frequente.
- Definir política de eliminação/arquivamento para não destruir histórico comercial acidentalmente.

## Relação com Medusa

A plataforma deve criar ligações explícitas para os recursos do Medusa que forem necessários. Não duplicar produtos, inventário ou encomendas em tabelas próprias da plataforma. O módulo MyShop mantém metadados e relações da plataforma; Medusa mantém os dados de comércio.

A estratégia exata de tenant-scoping para cada entidade comercial deve ser documentada e testada antes da produção.
