# Configuração, Editor e Publicação

## 1. Camadas de configuração

### Design tokens
Cores, tipografia, raios, espaçamento e outros tokens permitidos pelo tema.

### Component settings
Configurações específicas do Header, Hero, Product Card, Footer e outros componentes.

### Page sections
Lista ordenada de secções por página, com estado ativo/inativo e settings individuais.

Cada tema define os schemas. A plataforma não deve assumir que todos os temas têm as mesmas opções.

## 2. Validação

Usar Zod (ou tecnologia de schema aprovada) nos limites de entrada:
- API de gravação;
- carregamento de configuração persistida;
- importação de configurações;
- migração entre versões;
- renderização de preview e publicação.

Não confiar em validação apenas no browser. O backend valida novamente.

## 3. Draft e Published

Cada alteração começa como draft. A versão pública só muda após validação e ação explícita de publicação.

Fluxo:
1. Ler a revisão publicada.
2. Criar/atualizar draft.
3. Validar settings, páginas e secções.
4. Gerar preview protegido.
5. Confirmar publicação.
6. Criar snapshot imutável.
7. Atualizar ponteiro da publicação ativa.
8. Invalidar caches da loja.
9. Registar autor, data e revisão.

## 4. Histórico e rollback

Guardar snapshots de publicação. Restaurar significa criar uma nova publicação baseada num snapshot anterior, não apagar o histórico nem alterar um snapshot imutável.

## 5. Preview

- Preview requer sessão autenticada e autorização para a loja.
- Não expor drafts por URL pública previsível.
- Tokens de preview devem ter expiração e escopo limitado.
- Não colocar segredos em parâmetros públicos.
- O preview deve utilizar dados comerciais de teste ou dados autorizados da loja.

## 6. Editor — fase posterior

Funcionalidades:
- escolher página;
- adicionar secção permitida pelo tema;
- reordenar por drag-and-drop;
- ativar/desativar;
- editar settings;
- pré-visualizar desktop/tablet/mobile;
- guardar draft;
- publicar;
- consultar histórico e restaurar.

O editor manipula dados declarativos. Não gera nem executa código React/CSS arbitrário do lojista.

## 7. Media

As imagens devem ser guardadas num serviço de object storage escolhido posteriormente. Guardar referências/keys e metadados na base de dados, não binários grandes em JSON. Validar MIME type, tamanho, dimensões, permissões e propriedade do tenant.
