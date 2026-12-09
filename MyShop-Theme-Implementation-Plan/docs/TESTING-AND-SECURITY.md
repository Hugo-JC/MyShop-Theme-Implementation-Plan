# Testes, Segurança e Riscos

## Testes unitários
- Registry: ID, versão, duplicados, release ausente.
- Resolver: domínio válido/inválido, loja suspensa, tema fixado.
- Schemas: settings válidos e inválidos.
- Section Engine: ordem, enable/disable, tipo desconhecido.
- Publication: draft não público, snapshot imutável, rollback.
- Cache: chaves separadas por tenant e revisão.

## Testes de integração
- Store resolver + PostgreSQL.
- Theme installation + Registry.
- Renderer + Blue Sky.
- Settings API + schema.
- Publication API + cache invalidation.
- Medusa commerce adapter + contexto de loja.

## Testes E2E
Criar duas lojas de teste, A e B:
- A vê apenas o seu catálogo.
- B vê apenas o seu catálogo.
- A não lê nem altera encomendas de B.
- A não altera tema/settings de B.
- Draft de A não aparece publicamente nem em B.
- Publicar A não invalida/alterar conteúdo de B de forma incorreta.
- Atualizar a versão de A não atualiza B.

## Segurança
- Autorização sempre no servidor.
- Validar inputs e payload size.
- Rate limiting nos endpoints públicos e autenticados.
- Secrets apenas em variáveis de ambiente.
- Nunca commitar `.env`.
- Não expor credenciais PostgreSQL, tokens privados ou chaves administrativas no browser.
- Sanitizar conteúdo textual onde for renderizado como HTML.
- Não permitir código arbitrário do lojista.
- Verificar upload de media.
- Proteger preview com token de curta duração e escopo limitado.
- Logs sem passwords, tokens ou dados pessoais desnecessários.

## Riscos principais

| Risco | Mitigação |
|---|---|
| Isolamento multi-tenant incompleto | Prova técnica e testes negativos antes de produção |
| Versão fixada removida do build | Manter releases usadas por lojas ativas |
| Settings incompatíveis após upgrade | Schemas versionados e migrações explícitas |
| Cache mistura tenants | Chaves incluem tenant e revisão |
| Tema inválido | Validação de manifest e schemas |
| Custos de hosting/storage | Medir uso e limites antes do lançamento |
| Dependência de APIs Medusa incorretas | Usar docs da versão instalada e testes de integração |
