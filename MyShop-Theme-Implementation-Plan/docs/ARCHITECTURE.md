# Arquitetura Geral

## 1. Visão

MyShop é o storefront de demonstração. O sistema deverá suportar várias lojas/tenants, cada uma com domínio, catálogo comercial, tema, versão e configurações próprias.

A arquitetura separa quatro responsabilidades:

1. **Commerce backend (MedusaJS v2):** produtos, variantes, inventário, carrinhos, checkout, encomendas, clientes e pagamentos.
2. **MyShop storefront (Next.js):** experiência pública e renderização do tema atribuído à loja.
3. **Dashboard do lojista (Next.js):** gestão da loja e, numa fase posterior, editor do tema.
4. **Theme Engine:** infraestrutura de registo, resolução, validação e renderização dos temas.

O Admin original do Medusa é a ferramenta administrativa do backend. Não deve ser confundido com o futuro painel SaaS de gestão dos lojistas.

## 2. Diagrama lógico

```mermaid
flowchart TD
  Visitor[Visitante] --> Domain[Hostname / domínio]
  Domain --> Resolver[Tenant Resolver]
  Resolver --> Context[Contexto de loja validado]
  Context --> ThemeResolver[Theme Resolver]
  ThemeResolver --> Registry[Theme Registry]
  Registry --> Loader[Theme Loader]
  Loader --> Renderer[Theme Renderer]
  Renderer --> Storefront[MyShop Storefront]
  Context --> Commerce[Medusa Store API / camada comercial]
  Commerce --> DB[(PostgreSQL)]
  Context --> Config[(Configurações de tema e páginas)]
  Renderer --> Config
  Dashboard[Dashboard futuro] --> API[API autenticada]
  API --> Config
```

## 3. Princípios arquiteturais

- O Theme Engine não depende do Blue Sky.
- Os temas são código TypeScript/React incluído e compilado na aplicação.
- A base de dados guarda identificadores, versões, configurações e conteúdo; não guarda código React executável.
- A versão de tema atribuída a uma loja é explícita e imutável.
- Cada tema pode definir páginas, layouts, componentes e secções próprios.
- Os contratos comuns da plataforma definem requisitos de integração, segurança, dados comerciais e ciclo de renderização.
- O frontend nunca é a autoridade final para permissões ou isolamento.
- O backend valida o tenant em cada operação sensível.
- A publicação separa rascunho de conteúdo público.

## 4. Aplicações e responsabilidades

### `apps/backend`
Aplicação Medusa v2. Contém o módulo personalizado `myshop` (ou nome de módulo decidido após verificar convenções e colisões), workflows, API routes, subscribers e links. Deve manter as funcionalidades comerciais no domínio do Medusa.

### `apps/storefront`
Aplicação Next.js para as lojas públicas. Resolve hostname, obtém configuração publicada e renderiza a versão de tema apropriada.

### `apps/dashboard` (fase posterior)
Painel autenticado do lojista. Edita apenas recursos da loja autorizada.

### `apps/admin` (fase posterior)
Administração SaaS MyShop. Acesso restrito a operadores autorizados.

Não é necessário criar todas as aplicações no primeiro dia. Primeiro validar o backend Medusa e construir o Theme Engine mínimo.

## 5. Fluxo de pedido

1. Receber pedido HTTP.
2. Normalizar e validar o hostname.
3. Resolver hostname para `store_id` ativo.
4. Obter o contexto de tenant no servidor.
5. Obter a instalação de tema e versão fixada.
6. Verificar se a implementação exata está disponível no build.
7. Obter configurações publicadas e validar contra o schema da versão.
8. Obter os dados comerciais através da camada de acesso ao Medusa, com contexto de loja.
9. Renderizar a página.
10. Aplicar cache com chaves que incluam tenant, versão e revisão publicada.

Se a loja, tema ou versão não forem encontrados, apresentar erro controlado. Não fazer fallback silencioso para o tema ou tenant de outra loja.

## 6. Infraestrutura local e produção

### Desenvolvimento
- PostgreSQL local.
- Medusa local.
- Next.js local.
- Redis opcional inicialmente, conforme módulos utilizados.
- Ficheiros de ambiente locais não versionados.

### Produção proposta
- Domínio/DNS: fornecedor escolhido pelo proprietário.
- Frontends: Vercel (a validar para wildcard domains e estratégia de multi-tenant).
- Backend: Railway (a validar em custos, persistência, backups, networking e disponibilidade).
- PostgreSQL e Redis: serviços geridos ou serviços no Railway, após avaliação de custo e backups.
- Object storage: escolher e validar separadamente antes de guardar media de clientes.

Não assumir que o plano gratuito de qualquer fornecedor será suficiente para produção. Medir custos e limites antes de lançar.

## 7. Limites

- O Theme Engine não processa pagamentos.
- O Theme Engine não é fonte de verdade de produtos ou inventário.
- O Theme Engine não decide permissões de lojistas.
- O Registry não importa módulos por strings arbitrárias vindas da base de dados.
- O editor não executa código personalizado fornecido pelo lojista.
