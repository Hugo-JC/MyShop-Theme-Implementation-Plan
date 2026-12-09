param(
  [string]$ProjectDirectory = 'C:\Users\Null_\Documents\GitHub\MyStore\myshop'
)

$ErrorActionPreference = 'Stop'

$backendDirectory = Join-Path $ProjectDirectory 'apps\backend'
$envPath = Join-Path $backendDirectory '.env'
$psqlPath = $null

if (-not (Test-Path (Join-Path $backendDirectory 'package.json'))) {
  throw "Medusa backend not found at '$backendDirectory'."
}

if (Test-Path $envPath) {
  throw "A local .env already exists at '$envPath'. It was left unchanged."
}

$postgresRoot = Join-Path $env:ProgramFiles 'PostgreSQL'
$psqlPath = Get-ChildItem -LiteralPath $postgresRoot -Directory -ErrorAction SilentlyContinue |
  Where-Object { Test-Path (Join-Path $_.FullName 'bin\psql.exe') } |
  Sort-Object Name -Descending |
  Select-Object -First 1 |
  ForEach-Object { Join-Path $_.FullName 'bin\psql.exe' }

if (-not $psqlPath) {
  $psqlCommand = Get-Command psql.exe -ErrorAction SilentlyContinue
  if ($psqlCommand) {
    $psqlPath = $psqlCommand.Source
  }
}

if (-not $psqlPath) {
  throw 'psql.exe was not found. Install PostgreSQL command-line tools first.'
}

$createdbPath = Join-Path (Split-Path -Parent $psqlPath) 'createdb.exe'
if (-not (Test-Path $createdbPath)) {
  throw "createdb.exe was not found beside '$psqlPath'."
}

$pnpmPath = Join-Path $env:APPDATA 'npm\pnpm.cmd'
if (-not (Test-Path $pnpmPath)) {
  throw 'pnpm is not installed. Run: npm install --global pnpm@10.11.1'
}
$pnpmVersion = (& $pnpmPath --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $pnpmVersion -ne '10.11.1') {
  throw "Expected pnpm 10.11.1 for this project; found '$pnpmVersion'."
}

$adminEmail = Read-Host 'Email para o utilizador administrador [admin@myshop.local]'
if ([string]::IsNullOrWhiteSpace($adminEmail)) {
  $adminEmail = 'admin@myshop.local'
}
if ($adminEmail -notmatch '\A[^\s@]+@[^\s@]+\.[^\s@]+\z') {
  throw 'Indica um endereco de email valido.'
}

$securePassword = Read-Host 'Password local do utilizador postgres (a password nao sera mostrada)' -AsSecureString
if ($securePassword.Length -eq 0) {
  $securePassword.Dispose()
  throw 'A password nao pode estar vazia.'
}

$passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
$databaseUrl = $null

try {
  $password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer)
  $env:PGPASSWORD = $password

  $databaseExists = & $psqlPath -X -w -v ON_ERROR_STOP=1 -h localhost -p 5432 -U postgres -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'myshop';" 2>&1
  if ($LASTEXITCODE -ne 0) {
    throw "PostgreSQL rejected the connection or password: $($databaseExists -join ' ')"
  }

  if (($databaseExists -join '').Trim() -ne '1') {
    & $createdbPath -h localhost -p 5432 -U postgres -O postgres myshop
    if ($LASTEXITCODE -ne 0) {
      throw 'Could not create database myshop.'
    }
  }

  $connectionTest = & $psqlPath -X -w -v ON_ERROR_STOP=1 -h localhost -p 5432 -U postgres -d myshop -tAc 'SELECT current_database();' 2>&1
  if ($LASTEXITCODE -ne 0 -or ($connectionTest -join '').Trim() -ne 'myshop') {
    throw "Could not verify access to database myshop: $($connectionTest -join ' ')"
  }

  $bytes = New-Object byte[] 48
  $random = [Security.Cryptography.RandomNumberGenerator]::Create()
  try {
    $random.GetBytes($bytes)
    $jwtSecret = [Convert]::ToBase64String($bytes)
    $random.GetBytes($bytes)
    $cookieSecret = [Convert]::ToBase64String($bytes)
    $authMfaBytes = New-Object byte[] 32
    $random.GetBytes($authMfaBytes)
    $authMfaKey = [BitConverter]::ToString($authMfaBytes).Replace('-', '').ToLowerInvariant()
  }
  finally {
    $random.Dispose()
  }

  $encodedPassword = [Uri]::EscapeDataString($password)
  $databaseUrl = "postgres://postgres:$encodedPassword@localhost:5432/myshop"
  $envLines = @(
    'MEDUSA_ADMIN_ONBOARDING_TYPE=default'
    "DATABASE_URL=$databaseUrl"
    "JWT_SECRET=$jwtSecret"
    "COOKIE_SECRET=$cookieSecret"
    "AUTH_MFA_ENCRYPTION_KEY=$authMfaKey"
    'STORE_CORS=http://localhost:3000'
    'ADMIN_CORS=http://localhost:9000'
    'AUTH_CORS=http://localhost:3000,http://localhost:9000'
  )

  $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
  [IO.File]::WriteAllLines($envPath, $envLines, $utf8WithoutBom)
}
finally {
  Remove-Item Env:\PGPASSWORD -ErrorAction SilentlyContinue
  [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer)
  $securePassword.Dispose()
  $password = $null
}

Push-Location $backendDirectory
try {
  & $pnpmPath exec medusa db:migrate
  $migrationExitCode = $LASTEXITCODE

  if ($migrationExitCode -eq 0) {
    $inviteOutput = & $pnpmPath exec medusa user -e $adminEmail --invite 2>&1
    $inviteExitCode = $LASTEXITCODE
  }
}
finally {
  Pop-Location
}

if ($migrationExitCode -ne 0) {
  throw "Medusa migrations failed. The local .env was kept at '$envPath'; correct the issue and rerun 'pnpm exec medusa db:migrate' from apps\backend."
}

if ($inviteExitCode -ne 0) {
  throw "Medusa migrations completed, but the admin invitation failed: $($inviteOutput -join ' ')"
}

$ansiEscape = [string][char]27 + '\[[0-9;]*m'
$inviteText = ($inviteOutput -join ' ') -replace $ansiEscape, ''
$inviteMatch = [regex]::Match($inviteText, 'Invite token:\s*(?<token>\S+)')
if (-not $inviteMatch.Success) {
  throw "Medusa did not return an admin invitation token: $inviteText"
}

$inviteToken = [Uri]::EscapeDataString($inviteMatch.Groups['token'].Value)
$inviteUrl = "http://localhost:9000/app/invite?token=$inviteToken&first_run=true"
Write-Host "Database configured and Medusa migrations completed. Local settings are in '$envPath'."
Write-Host "Admin invitation for $adminEmail (use it soon): $inviteUrl"
Write-Host 'Start the backend with pnpm backend:dev from the project root, then open the invitation URL.'
