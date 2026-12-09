# Multi-tenancy e Isolamento

## 1. Regra principal

A plataforma deve tratar o tenant como contexto de segurança validado no servidor. O hostname é um identificador de entrada, não uma prova de autorização.

## 2. Resolução de domínio

Fluxo:
1. Normalizar hostname (lowercase, remover porta quando apropriado, tratar IDN).
2. Consultar domínio ativo e verificado.
3. Resolver para `store_id`.
4. Confirmar que a loja está ativa.
5. Criar contexto de tenant apenas no servidor.
6. Usar esse contexto em todas as operações subsequentes.

Rejeitar hostnames desconhecidos, domínios não verificados e tentativas de spoofing de headers. Configurar corretamente trusted proxy/forwarded headers no ambiente de deployment.

## 3. Isolamento comercial

Antes de produção, decidir e implementar a estratégia de associação entre:
- MyShopStore;
- Medusa Store;
- Sales Channel;
- produtos e variantes;
- inventário;
- carrinhos;
- clientes;
- encomendas;
- regiões e métodos de envio;
- pagamentos e reembolsos.

A existência de Sales Channels e Publishable API Keys não prova isolamento completo. Publishable API Keys são públicas e não substituem autorização. Toda operação sensível deve validar tenant e propriedade no backend.

## 4. API e autorização

- O dashboard obtém tenant a partir da sessão e de uma associação autorizada, não de um `store_id` arbitrário enviado pelo browser.
- Verificar autorização em cada leitura e escrita.
- Aplicar filtros tenant-scoped em queries e workflows.
- Validar relações de recursos (ex.: order pertence à loja da sessão).
- Não aceitar `tenant_id` do cliente como fonte confiável.
- Proteger endpoints administrativos com RBAC e autenticação forte.
- Registar operações administrativas e alterações de configuração.

## 5. Estratégia de validação

Criar pelo menos duas lojas de teste:
- MyShop A;
- MyShop B.

Criar produtos, carrinhos e encomendas de cada loja. Executar testes negativos:
- A não lê produto de B;
- A não altera produto de B;
- A não lê encomenda de B;
- A não altera configurações de tema de B;
- sessão do lojista A não consegue mudar para B alterando URL ou payload;
- preview de A não expõe draft de B.

## 6. Decisão arquitetural pendente

Não declarar o multi-tenancy validado até completar uma prova técnica com os recursos comerciais reais que serão utilizados. Se a implementação exigir alterações profundas ao core ou filtros frágeis, reconsiderar a arquitetura antes de construir o dashboard completo.

## 7. Cache

Todas as chaves de cache de conteúdo de loja devem incluir, no mínimo:
- tenant/store ID;
- theme ID;
- theme version;
- publication revision;
- tipo de página e identificador da página quando aplicável.

Nunca partilhar uma resposta personalizada de uma loja com outra.
