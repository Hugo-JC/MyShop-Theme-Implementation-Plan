# Estrutura do Repositório

## Estrutura-alvo

```text
myshop/
├── apps/
│   ├── backend/                 # MedusaJS v2
│   │   └── src/
│   │       ├── modules/myshop/
│   │       ├── api/
│   │       ├── workflows/
│   │       ├── links/
│   │       └── subscribers/
│   ├── storefront/              # Next.js — MyShop público
│   ├── dashboard/               # fase posterior
│   └── admin/                   # fase posterior
├── packages/
│   ├── theme-contracts/
│   ├── theme-registry/
│   ├── theme-engine/
│   ├── theme-settings/
│   ├── theme-sections/
│   ├── theme-publication/
│   ├── validators/
│   ├── ui/
│   └── medusa-client/
├── themes/
│   └── blue-sky/
│       ├── manifest.ts
│       ├── layouts/
│       ├── pages/
│       ├── components/
│       ├── sections/
│       ├── settings/
│       ├── schemas/
│       └── assets/
├── docs/
├── package.json
├── pnpm-workspace.yaml
├── turbo.json
├── tsconfig.base.json
└── .gitignore
```

## Notas

- A estrutura é alvo arquitetural; não criar pastas vazias sem necessidade.
- Começar pelo projeto gerado pelo `create-medusa-app` e preservar os ficheiros/configurações que o CLI criar.
- Confirmar a versão do Medusa e a estrutura do monorepo gerada antes de reorganizar pastas.
- Não mover o backend sem atualizar imports, scripts, Docker/deployment e configurações.
- Adicionar Turborepo quando houver pelo menos múltiplos pacotes/apps que beneficiem de tarefas coordenadas.
- Usar `pnpm-workspace.yaml` para declarar os workspaces.
- Definir exports explícitos em cada package.
- Evitar dependências circulares. `theme-contracts` deve ser dependência de baixo nível.
- Temas dependem dos contratos; o engine depende dos contratos; o storefront liga Registry, Engine e tema.
