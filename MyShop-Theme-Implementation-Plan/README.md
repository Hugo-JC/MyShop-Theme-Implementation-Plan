# MyShop — Plano de Implementação do Sistema de Temas

**Projeto:** MyShop  
**Primeiro tema:** Blue Sky  
**Backend de comércio:** MedusaJS v2  
**Frontend:** Next.js + TypeScript  
**Base de dados:** PostgreSQL  
**Gestor de pacotes:** pnpm  
**Monorepo:** pnpm workspaces + Turborepo (a introduzir quando necessário)

> Este pacote é um plano de arquitetura e implementação. Não contém uma aplicação já implementada nem migrations executáveis. As decisões de implementação devem ser validadas com testes e com a documentação oficial das versões instaladas.

## Objetivo

Construir primeiro um Theme Engine independente do tema Blue Sky. O motor deve permitir registar vários temas, resolver a versão atribuída a cada loja, validar configurações, renderizar páginas e secções e manter versões publicadas sem atualizar automaticamente as lojas.

## Decisões aprovadas

- Personalização avançada: identidade visual, configurações de componentes e secções.
- Secções da homepage reordenáveis.
- Theme Registry central.
- Temas independentes: cada tema define layouts, páginas, componentes e secções próprios.
- Páginas definidas por tema, respeitando os contratos comerciais obrigatórios.
- Versões fixadas por loja (pinned); atualização é uma ação deliberada.
- Primeiro objetivo: Theme Engine Core, antes do editor visual completo.
- MyShop é o nome da loja/storefront de demonstração.
- Blue Sky é o primeiro tema.

## Conteúdo

- `docs/ARCHITECTURE.md` — arquitetura geral e limites entre aplicações.
- `docs/THEME-ENGINE.md` — Registry, Loader, Renderer, contratos e secções.
- `docs/THEME-CONFIGURATION.md` — settings, schemas, drafts e publicação.
- `docs/MULTI-TENANCY.md` — domínios, contexto de tenant e isolamento.
- `docs/DATA-MODEL.md` — entidades e relações propostas.
- `docs/IMPLEMENTATION-PLAN.md` — fases, tarefas e critérios de aceitação.
- `docs/TESTING-AND-SECURITY.md` — testes, segurança e riscos.
- `docs/REPOSITORY-STRUCTURE.md` — organização pretendida do monorepo.
- `setup/WINDOWS-POSTGRESQL-FIRST-START.md` — primeiro arranque do PostgreSQL/pgAdmin.
- `setup/INSTALL-MEDUSA.md` — pré-requisitos e comandos de instalação.
- `DECISIONS.md` — decisões aprovadas e pontos ainda por validar.

## Ordem de trabalho

1. Preparar PostgreSQL e confirmar a ligação local.
2. Confirmar versões de Node.js, Git e pnpm.
3. Criar a aplicação Medusa v2.
4. Confirmar que o backend arranca e que o Admin funciona.
5. Só depois iniciar a estrutura do monorepo e o Theme Engine.
6. Construir testes de isolamento entre duas lojas antes de confiar no modelo multi-tenant.

## Nota importante sobre multi-tenancy

Medusa v2 não deve ser tratado como um SaaS multi-tenant isolado automaticamente. A associação e autorização dos recursos comerciais de cada loja precisam de ser desenhadas e testadas explicitamente. Um hostname, um Sales Channel ou uma Publishable API Key não substituem autorização no backend.

## Documentação oficial consultada

- Medusa — create-medusa-app: https://docs.medusajs.com/resources/create-medusa-app
- Medusa — Set up locally: https://docs.medusajs.com/cloud/setup-locally
- Medusa — Environment variables: https://docs.medusajs.com/learn/fundamentals/environment-variables
- Medusa — Application configuration: https://docs.medusajs.com/learn/configurations/medusa-config
- Medusa — troubleshooting database errors: https://docs.medusajs.com/resources/troubleshooting/database-errors
- PostgreSQL — Windows download/installer: https://www.postgresql.org/download/windows/
- Next.js — Multi-tenant: https://nextjs.org/docs/app/guides/multi-tenant
- Next.js — Proxy: https://nextjs.org/docs/app/getting-started/proxy
