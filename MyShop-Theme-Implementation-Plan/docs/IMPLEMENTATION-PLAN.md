# Plano de Implementação Completo

## Fase 0 — Ambiente e prova técnica

### Objetivo
Confirmar que a máquina consegue executar Medusa v2 e PostgreSQL localmente e que o projeto base funciona antes de introduzir abstrações.

### Tarefas
- [ ] Instalar Node.js LTS suportado pela versão atual do Medusa (consultar docs; atualmente a documentação do create-medusa-app indica Node.js 22.22.0+).
- [ ] Instalar/confirmar Git.
- [ ] Instalar/confirmar pnpm.
- [ ] Abrir pgAdmin e ligar ao servidor local PostgreSQL.
- [ ] Criar uma base de dados local `myshop`.
- [ ] Executar create-medusa-app.
- [ ] Confirmar backend e Admin Medusa.
- [ ] Criar commit inicial no Git.
- [ ] Registar versões exatas de Node, pnpm, Medusa e PostgreSQL.

### Critérios de aceitação
- PostgreSQL responde em `localhost:5432`.
- Medusa consegue ligar à base de dados.
- `pnpm dev` (ou script equivalente gerado) inicia o backend sem erro.
- Admin Medusa abre e permite criar/usar utilizador administrador.
- `.env` não está versionado.

## Fase 1 — Theme Contracts

### Objetivo
Definir API estável entre engine e temas.

### Tarefas
- [ ] Definir `ThemeManifest`.
- [ ] Definir `ThemeImplementation`.
- [ ] Definir `ThemeContext`.
- [ ] Definir tipos de página.
- [ ] Definir `SectionInstance`.
- [ ] Definir contrato de settings e schemas.
- [ ] Definir versão da API do engine.
- [ ] Criar testes de tipos e validação.

### Critérios
- Um tema mínimo de teste consegue satisfazer o contrato.
- Contratos não importam componentes de temas.
- Tipos são exportados de forma explícita.

## Fase 2 — Theme Registry

### Tarefas
- [ ] Criar mapa explícito de temas incluídos no build.
- [ ] Registar `blue-sky@1.0.0`.
- [ ] Validar ID, versão e engine API compatibility.
- [ ] Rejeitar release desconhecida.
- [ ] Não fazer import baseado em string arbitrária do banco.
- [ ] Testar duas implementações fictícias.

### Critérios
- Registry encontra versão exata.
- Versão inexistente produz erro controlado.
- Registar um segundo tema não exige alterar o core do renderer.

## Fase 3 — Theme Resolver e Loader

### Tarefas
- [ ] Resolver hostname para store ID.
- [ ] Consultar instalação de tema.
- [ ] Resolver versão fixada.
- [ ] Verificar release no Registry.
- [ ] Carregar settings publicados.
- [ ] Validar settings contra schema da release.
- [ ] Implementar tratamento de loja/tema indisponível.

### Critérios
- Duas lojas podem usar temas/versões diferentes.
- Versão ausente não faz fallback silencioso.
- Dados de uma loja não são reutilizados para outra.

## Fase 4 — Theme Renderer

### Tarefas
- [ ] Resolver page type e page key.
- [ ] Invocar page implementation do tema.
- [ ] Resolver layout do tema.
- [ ] Renderizar página.
- [ ] Tratar páginas não suportadas.
- [ ] Integrar dados de catálogo do Medusa através de camada tenant-aware.
- [ ] Implementar cache com tenant + theme version + publication revision.

### Critérios
- Tema mínimo renderiza homepage.
- Página não suportada tem resposta previsível.
- Cache não mistura lojas.

## Fase 5 — Blue Sky v1.0.0

### Tarefas
- [ ] Criar manifest.
- [ ] Criar layout principal.
- [ ] Header e Footer.
- [ ] Homepage.
- [ ] Hero Banner.
- [ ] Shop by Collection.
- [ ] Product Grid.
- [ ] Product Card.
- [ ] Collection Page.
- [ ] Product Page e galeria.
- [ ] Search.
- [ ] Cart.
- [ ] Estados loading/empty/error.
- [ ] Responsividade e acessibilidade.
- [ ] Ligar dados reais do Medusa.

### Critérios
- MyShop apresenta o tema Blue Sky.
- Conteúdo comercial vem do Medusa.
- Preços/inventário são obtidos do backend, não confiados ao browser.
- Layout funciona em mobile e desktop.

## Fase 6 — Settings Engine

### Tarefas
- [ ] Design tokens.
- [ ] Branding.
- [ ] Typography.
- [ ] Header settings.
- [ ] Hero settings.
- [ ] Product card settings.
- [ ] Footer settings.
- [ ] Schemas Zod.
- [ ] Persistência no módulo MyShop.
- [ ] Defaults versionados.

### Critérios
- Configuração válida persiste e é aplicada.
- Configuração inválida é rejeitada no backend.
- Defaults de uma release são determinísticos.

## Fase 7 — Section Engine

### Tarefas
- [ ] Registry de secções por tema.
- [ ] IDs de instância estáveis.
- [ ] Ordem explícita.
- [ ] Enable/disable.
- [ ] Schema individual por secção.
- [ ] Limites de quantidade/tamanho.
- [ ] Testes de secções inválidas/desconhecidas.

### Critérios
- Secções podem ser reordenadas sem alterar código.
- Secções desconhecidas não executam código.
- A ordem publicada é determinística.

## Fase 8 — Draft, Preview e Publication

### Tarefas
- [ ] Modelo de revisões.
- [ ] Guardar drafts.
- [ ] Preview protegido.
- [ ] Validar antes de publicar.
- [ ] Criar snapshot imutável.
- [ ] Atualizar ponteiro publicado atomicamente.
- [ ] Invalidar cache.
- [ ] Rollback criando nova publicação.
- [ ] Auditoria de autor/data.

### Critérios
- Draft não altera storefront público.
- Publicação altera apenas a loja pretendida.
- Rollback recupera conteúdo anterior sem apagar histórico.

## Fase 9 — Multi-tenancy e segurança

### Tarefas
- [ ] Mapear recursos comerciais Medusa por tenant.
- [ ] Definir relações com Medusa Store/Sales Channel.
- [ ] Validar filtros de produtos, carrinhos, encomendas e clientes.
- [ ] Proteger dashboard por sessão e RBAC.
- [ ] Testes negativos entre duas lojas.
- [ ] Testes de hostname spoofing.
- [ ] Testes de acesso a preview.
- [ ] Rever logs e exposição de dados.

### Critérios
- Testes cruzados A/B falham com 401/403/404 adequado.
- Nenhum endpoint sensível confia em `store_id` enviado pelo browser.
- Não lançar em produção enquanto houver falhas de isolamento.

## Fase 10 — Editor visual

### Tarefas
- [ ] Interface de edição.
- [ ] Lista de páginas.
- [ ] Lista de secções.
- [ ] Drag-and-drop.
- [ ] Painel de propriedades.
- [ ] Preview desktop/tablet/mobile.
- [ ] Draft/publish/history.
- [ ] Atualização de versão de tema com revisão de compatibilidade.

## Fase 11 — Produção e operação

- [ ] Configurar domínios e wildcard DNS.
- [ ] Validar wildcard domains no hosting escolhido.
- [ ] Configurar secrets por ambiente.
- [ ] Backups e teste de restore da base de dados.
- [ ] Storage e políticas de acesso.
- [ ] Monitorização e alertas.
- [ ] Rate limiting.
- [ ] Plano de recuperação.
- [ ] Teste de carga e custos.

## Regra de avanço

Não avançar para o editor visual antes de o Engine, settings, secções e publicação funcionarem por API e testes. Não abrir onboarding de lojistas antes de provar isolamento multi-tenant.
