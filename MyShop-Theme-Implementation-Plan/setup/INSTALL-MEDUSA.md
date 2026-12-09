# Instalar MedusaJS v2 no Windows

## 1. Pré-requisitos

A documentação atual do `create-medusa-app` indica:

- Node.js 22.22.0 ou superior, numa versão LTS suportada;
- Git CLI;
- PostgreSQL instalado e em execução.

Confirma a versão exigida na documentação oficial no dia da instalação, porque os requisitos podem mudar.

O starter gerado também pode declarar um requisito Node mais recente. O projeto instalado para MyShop requer Node.js 22.23.4 ou superior.

Abre PowerShell e executa:

```powershell
node --version
npm --version
git --version
```

Se `node` ou `git` não forem reconhecidos, instala-os e abre um novo terminal.

## 2. Instalar pnpm

Usa a versão de pnpm indicada no `package.json` da raiz do projeto. O starter atual fixa `pnpm@10.11.1`. Se o Corepack não estiver disponível (por exemplo, em versões recentes do Node), instala essa versão:

```powershell
npm install --global pnpm@10.11.1
pnpm --version
```

Confirma que a versão apresentada é `10.11.1`. Consulta também a documentação oficial do pnpm: <https://pnpm.io/installation>

## 3. Confirmar PostgreSQL

Antes de executar o backend:

- PostgreSQL deve estar em execução;
- pgAdmin deve conseguir ligar a `localhost:5432`;
- deves saber a password local do utilizador `postgres`.

O script [CONFIGURE-MEDUSA-LOCAL.ps1](./CONFIGURE-MEDUSA-LOCAL.ps1) testa a password local e cria a base `myshop` se ainda não existir.

## 4. Criar a aplicação Medusa

Escolhe a pasta onde guardas projetos. Exemplo:

```powershell
cd $HOME\Documents\GitHub
```

Cria a aplicação:

```powershell
npx create-medusa-app@latest myshop --use-pnpm --skip-db --no-browser
```

Quando o CLI perguntar se deve instalar a storefront, escolhe **No**. Este plano prevê construir a storefront e o Theme Engine separadamente. `--skip-db` evita colocar a password na linha de comandos; a ligação e as migrations são configuradas no passo 5.

Nesta instalação, o projeto está em `C:\Users\Null_\Documents\GitHub\MyStore\myshop`; a pasta `MyStore` já continha ficheiros e foi preservada.

## 5. Entrar no projeto e instalar dependências

```powershell
cd .\myshop
pnpm install
```

O CLI normalmente prepara o projeto e as dependências. Executa `pnpm install` se o CLI indicar que é necessário ou se a instalação não tiver terminado corretamente.

Para configurar PostgreSQL, criar a base se necessário, gerar secrets locais e executar as migrations, inicia o script a partir da pasta do plano:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\Null_\Documents\GitHub\MyShop-Theme-Implementation-Plan\setup\CONFIGURE-MEDUSA-LOCAL.ps1"
```

O script pede o email do administrador e a password de `postgres` no terminal (a password não é mostrada). Cria a base se necessário, executa migrations e cria um convite de administrador. Guarda a ligação e secrets apenas em `apps\backend\.env`, ficheiro excluído do Git. Não partilhes esse ficheiro. Se já existir um `.env`, o script não o substitui.

## 6. Arrancar o backend

A partir da raiz, verifica os scripts:

```powershell
Get-Content .\package.json
```

A estrutura criada pode variar entre versões. Entra na pasta `apps\backend` e consulta os scripts do respetivo `package.json`:

```powershell
Get-Content .\apps\backend\package.json
```

O comando habitual de desenvolvimento do backend Medusa é:

```powershell
pnpm backend:dev
```

Executa-o na raiz do monorepo gerado. Se preferires, também podes iniciar com `pnpm dev` dentro de `apps\backend`.

Por predefinição, o backend Medusa usa a porta `9000`. O Admin pode ser servido pelo backend conforme a configuração e versão.

## 7. Verificar

- Backend: `http://localhost:9000`
- Admin: normalmente `http://localhost:9000/app` (confirma no terminal/versão gerada)
- O script de configuração cria um convite de administrador; inicia o backend e usa imediatamente o URL de convite apresentado no terminal.

Se o convite expirar, gera outro a partir de `apps\backend` com `pnpm exec medusa user -e O_TEU_EMAIL --invite`.

## 8. Variáveis de ambiente

O ficheiro `.env` do backend costuma incluir `DATABASE_URL`, `JWT_SECRET`, `COOKIE_SECRET` e configurações CORS. Usa o ficheiro de exemplo gerado pelo Medusa e mantém os valores locais fora do Git.

O script de configuração cria esse ficheiro localmente, codifica a password da base de dados para a URL, gera secrets aleatórios e usa apenas origens locais no CORS. Não copies os valores ilustrativos abaixo para um ambiente real.

Exemplo ilustrativo, não copiar secrets de produção:

```env
DATABASE_URL=postgres://postgres:<password-url-encoded>@localhost:5432/myshop
JWT_SECRET=replace-with-a-long-random-local-secret
COOKIE_SECRET=replace-with-another-long-random-local-secret
STORE_CORS=http://localhost:3000
ADMIN_CORS=http://localhost:9000
AUTH_CORS=http://localhost:3000,http://localhost:9000
```

O valor de CORS deve corresponder às origens reais do frontend e Admin. Não usar `*` indiscriminadamente com credenciais.

Redis pode ser omitido inicialmente se os módulos utilizados permitirem o fallback local em memória. Quando introduzirmos cache/filas ou módulos que exijam Redis, instalamos e configuramos uma instância local. Não assumir que Redis já está instalado.

## 9. Comandos úteis

```powershell
# versões
node --version
pnpm --version

# scripts da raiz
pnpm run

# verificar estado Git
git status

# iniciar o backend (no diretório que define o script)
pnpm dev
```

## 10. Problemas comuns

- `ECONNREFUSED`: PostgreSQL parado, porta incorreta ou host incorreto.
- `SASL ... client password must be a string`: password ausente/incorreta na URL.
- Falta de privilégios: o utilizador precisa das permissões exigidas para executar migrations; em ambiente local, o utilizador postgres tem normalmente privilégios suficientes.
- Node incompatível: instalar uma versão que cumpra tanto a documentação atual como o `engines.node` indicado no `package.json` gerado.
- `pnpm` não reconhecido: instalar a versão fixa pelo projeto com `npm install --global pnpm@10.11.1` e abrir um novo terminal.
- Porta ocupada: identificar o processo que usa a porta antes de alterar configurações.

## Referências oficiais

- <https://docs.medusajs.com/resources/create-medusa-app>
- <https://docs.medusajs.com/resources/troubleshooting/database-errors>
- <https://docs.medusajs.com/learn/fundamentals/environment-variables>
- <https://docs.medusajs.com/cloud/setup-locally>
