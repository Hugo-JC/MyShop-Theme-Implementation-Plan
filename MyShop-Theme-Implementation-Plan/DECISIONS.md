# Registo de Decisões — MyShop

## Aprovadas

| ID | Decisão |
| --- | --- |
| D-001 | Nome do storefront/projeto de demonstração: MyShop |
| D-002 | Primeiro tema: Blue Sky |
| D-003 | Personalização avançada |
| D-004 | Secções podem ser reordenadas |
| D-005 | Gestão central através de Theme Registry |
| D-006 | Temas independentes, com layouts/páginas/componentes próprios |
| D-007 | Cada tema define as páginas que suporta |
| D-008 | Versões de tema fixadas por loja |
| D-009 | Primeiro objetivo: Theme Engine Core |
| D-010 | Stack: Next.js, TypeScript, Tailwind, shadcn/ui, MedusaJS v2, PostgreSQL, MikroORM conforme integração Medusa, pnpm, Vitest e Playwright |

## Propostas que precisam de validação

- Estratégia completa de isolamento multi-tenant no Medusa.
- Relação exata entre tenant MyShop, Medusa Store e Sales Channel.
- Se dashboard/admin serão aplicações separadas ou áreas da mesma aplicação Next.js.
- Serviço de object storage.
- Redis local e em produção.
- Estratégia de wildcard domains no hosting.
- Limites de planos e permissões.
- Estratégia de migração de configurações entre versões de tema.

## Regras de mudança

Qualquer alteração às decisões aprovadas deve ser registada com:

- decisão anterior;
- decisão nova;
- motivo;
- impacto técnico;
- data;
- estado de aprovação.
