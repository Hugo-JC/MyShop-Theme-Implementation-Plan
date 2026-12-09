# PostgreSQL no Windows — Primeiro Arranque

Este guia assume Windows e o instalador gráfico oficial do PostgreSQL para Windows. O instalador EDB normalmente inclui PostgreSQL Server, pgAdmin e StackBuilder.

## 1. Confirmar o que foi instalado

No menu Iniciar, procura:

- `pgAdmin 4`
- `SQL Shell (psql)`
- `Services` / `Serviços`

Se só descarregaste o instalador e ainda não o executaste, instala primeiro o PostgreSQL. Durante a instalação:

- mantém o componente PostgreSQL Server;
- mantém pgAdmin 4;
- escolhe uma password para o utilizador `postgres`;
- guarda essa password num gestor de passwords ou local seguro;
- mantém a porta `5432`, salvo conflito;
- mantém a localidade predefinida, a menos que tenhas um requisito específico.

A password de `postgres` é a password da base de dados. Não a partilhes no chat nem a coloques em GitHub.

## 2. Abrir o pgAdmin pela primeira vez

1. Abre o menu Iniciar.
2. Procura `pgAdmin 4` e executa.
3. Se pedir uma Master Password, cria uma. Esta password protege as credenciais guardadas pelo pgAdmin; não é necessariamente a password do utilizador PostgreSQL.
4. No painel Browser, expande `Servers`.
5. Se aparecer um servidor PostgreSQL, clica nele.
6. Quando solicitado, introduz a password que definiste para o utilizador `postgres` durante a instalação.
7. Podes optar por guardar a password apenas se o computador for teu e estiver protegido.

Se não aparecer nenhum servidor:

- clica com o botão direito em `Servers`;
- escolhe `Register > Server`;
- no separador General, Name: `Local PostgreSQL`;
- no separador Connection:
  - Host name/address: `localhost`
  - Port: `5432`
  - Maintenance database: `postgres`
  - Username: `postgres`
  - Password: a password escolhida durante a instalação
- guarda.

## 3. Verificar se o serviço está ativo

1. Pressiona `Win + R`.
2. Escreve `services.msc`.
3. Procura um serviço com nome semelhante a `postgresql-x64-17` ou `postgresql-x64-18` (a versão pode ser diferente).
4. O estado deverá ser `Running/Em execução`.
5. Se estiver parado, clica com o botão direito e escolhe `Start/Iniciar`.

Não alteres o tipo de arranque nem as configurações avançadas sem necessidade.

## 4. Confirmar a ligação

No pgAdmin:

1. Expande `Servers`.
2. Expande o servidor local.
3. Expande `Databases`.
4. Deverás ver a base `postgres` e possivelmente outras bases internas.

Abre `Tools > Query Tool` com a base `postgres` selecionada e executa:

```sql
SELECT version();
SELECT current_user;
SELECT current_database();
```

Deverás obter a versão do PostgreSQL, o utilizador `postgres` e a base `postgres`.

## 5. Criar a base de dados MyShop

No pgAdmin:

1. Clica com o botão direito em `Databases`.
2. Escolhe `Create > Database`.
3. Database: `myshop`.
4. Owner: `postgres`.
5. Guarda.

Alternativa com Query Tool, ligado à base `postgres`:

```sql
CREATE DATABASE myshop OWNER postgres;
```

Se disser que a base já existe, não a cries novamente. Confirma que está listada em `Databases`.

## 6. Testar a base de dados

Seleciona `myshop`, abre Query Tool e executa:

```sql
SELECT current_database(), current_user;
```

Resultado esperado: `myshop` e `postgres`.

## 7. Dados de ligação para Medusa

Se mantiveste os valores predefinidos:

- host: `localhost`
- port: `5432`
- database: `myshop`
- username: `postgres`
- password: a password que escolheste durante a instalação

A URL terá esta forma:

```text
postgres://postgres:SUA_PASSWORD@localhost:5432/myshop
```

Substitui `SUA_PASSWORD` localmente. Se a password tiver caracteres reservados de URL (por exemplo `@`, `:`, `/`, `#`, `%`), deve ser URL-encoded. Não publiques a URL nem a envies em mensagens.

## 8. Problemas comuns

### pgAdmin não liga

- Confirma que o serviço PostgreSQL está Running.
- Confirma host `localhost` e porta `5432`.
- Confirma a password do utilizador `postgres`.
- Confirma se outro PostgreSQL já está a usar a porta.

### `ECONNREFUSED`

O servidor pode não estar em execução ou pode estar noutra porta. Confirma o serviço e a porta.

### Password authentication failed

A password introduzida não corresponde ao utilizador/servidor. Não reinstales imediatamente. Confirma primeiro qual instância PostgreSQL está registada no pgAdmin.

### Esqueci a Master Password do pgAdmin

É diferente da password PostgreSQL. Consulta a documentação do pgAdmin para recuperação/reset das credenciais guardadas; não confundas as duas passwords.

## 9. O que não precisas de fazer agora

- Não instalar StackBuilder sem uma necessidade concreta.
- Não abrir a porta 5432 para a Internet.
- Não criar utilizadores públicos.
- Não instalar extensões PostgreSQL sem requisito.
- Não guardar a password em ficheiros versionados.
