# Theme Engine

## 1. Objetivo

O Theme Engine é uma infraestrutura independente dos temas concretos. O primeiro consumidor é `blue-sky`.

## 2. Componentes

| Componente | Responsabilidade |
|---|---|
| Theme Registry | Registar implementações permitidas e respetivas versões |
| Theme Resolver | Encontrar o tema/versão atribuídos à loja |
| Theme Loader | Obter a implementação incluída no build |
| Theme Contracts | Tipos e interfaces comuns |
| Theme Renderer | Renderizar a página e layout selecionados |
| Section Engine | Resolver secções e respetiva ordem |
| Settings Validator | Validar settings com schema da versão |
| Publication Resolver | Escolher apenas a revisão publicada |
| Preview Resolver | Permitir preview autorizado de draft |

## 3. Registo explícito

Não fazer imports dinâmicos arbitrários com base em `theme_id` vindo da base de dados. Criar um mapa explícito de implementações incluídas no build.

Exemplo conceptual:

```ts
export const themeRegistry = {
  "blue-sky@1.0.0": BlueSkyV1,
  // "blue-sky@1.1.0": BlueSkyV11,
} satisfies ThemeRegistryMap;
```

O mapa acima é ilustrativo; os imports e tipos concretos serão implementados na fase do contrato.

## 4. Manifest

Cada release de tema deve fornecer metadados declarativos:

```ts
type ThemeManifest = {
  id: string;
  name: string;
  version: string;
  description: string;
  previewImage?: string;
  engineApiVersion: string;
  supportedPageTypes: string[];
  capabilities: string[];
};
```

`id` e `version` devem seguir convenções estáveis. A versão publicada não pode ser editada in-place.

## 5. Contrato do tema

Contrato conceptual:

```ts
type ThemeContext = {
  store: StorePublicContext;
  settings: unknown;
  page: ResolvedPage;
  commerce: StorefrontCommerceClient;
};

type ThemeImplementation = {
  manifest: ThemeManifest;
  settingsSchema: ZodSchema;
  pageRegistry: ThemePageRegistry;
  sectionRegistry: ThemeSectionRegistry;
  renderPage: (context: ThemeContext) => ReactNode;
};
```

A implementação final deve evitar `unknown` nos pontos em que seja possível inferir tipos a partir do schema do tema. O exemplo serve para mostrar fronteiras, não para copiar como API final sem revisão.

## 6. Independência dos temas

Cada tema pode possuir:
- layouts próprios;
- páginas próprias;
- componentes próprios;
- secções próprias;
- estilos e tokens próprios;
- schemas próprios;
- regras de composição próprias.

A plataforma exige contratos comuns para:
- obter contexto público da loja;
- obter dados comerciais autorizados;
- identificar páginas;
- validar settings;
- resolver secções;
- publicar/preview;
- acessibilidade e requisitos técnicos mínimos.

Não obrigar todos os temas a partilhar o mesmo Header, Footer, Product Card ou layout.

## 7. Páginas

O tema define as páginas que implementa. O contrato da plataforma define capacidades e fluxos comerciais que não podem ser omitidos ou contornados.

Páginas iniciais previstas para Blue Sky:
- Homepage;
- Collection;
- Product;
- Search;
- Cart;
- páginas de informação;
- página de não encontrado.

Checkout deve respeitar o fluxo comercial do Medusa e ser integrado de forma segura. A personalização visual não pode quebrar validação de preço, inventário, região, envio ou pagamento.

## 8. Section Registry

Cada tema regista as suas secções por um identificador estável:

```ts
type SectionDefinition<Props> = {
  type: string;
  schema: ZodSchema<Props>;
  component: React.ComponentType<Props>;
  defaults: Props;
};
```

Uma página guarda instâncias ordenadas:

```ts
type SectionInstance = {
  id: string;
  type: string;
  enabled: boolean;
  settings: Record<string, unknown>;
};
```

Regras:
- `id` identifica a instância, não apenas o tipo.
- `type` tem de existir no registry da versão de tema.
- `settings` valida contra o schema da secção.
- a ordem é explícita e determinística.
- secções desconhecidas ou inválidas não devem executar código; devem gerar erro de validação e ser tratadas com fallback controlado.
- limites de quantidade e tamanho de payload devem ser aplicados.

## 9. Versionamento

- Versão semântica para releases (`MAJOR.MINOR.PATCH`).
- Release publicada é imutável.
- A instalação da loja fixa `theme_id` + `theme_version`.
- O build do storefront deve conter todas as versões ainda atribuídas a lojas ativas.
- Uma versão ausente deve gerar alerta operacional, nunca fallback silencioso.
- Migrações de configuração entre versões devem ser explícitas, testadas e reversíveis quando possível.
- Não atualizar configurações de lojas automaticamente.

## 10. Compatibilidade Engine ↔ Tema

Cada tema declara `engineApiVersion` ou intervalo compatível. O Registry rejeita versões incompatíveis antes de renderizar. Alterações incompatíveis no contrato exigem nova versão principal da API do Engine e testes de compatibilidade.
