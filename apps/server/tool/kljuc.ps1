# Ključ operacije i sukob mimo aplikacije (odbrana KT3), nad pravim serverom.
#
#   docker compose up -d
#   powershell -ExecutionPolicy Bypass -File apps\server\tool\kljuc.ps1
#
# Svaki korak bira prvi poslat zahtev klijenta1 kod Marka, pa se skripta može ponavljati dok ih ima
# (u početnim podacima ih ima nekoliko). Vraćanje početnih podataka: docker compose down -v; docker compose up -d
param(
  [string]$Server = 'http://localhost:8080',
  [string]$Password
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..')
if (-not $Password) {
  $line = Get-Content (Join-Path $root '.env') | Where-Object { $_ -match '^DEMO_PASSWORD=' } | Select-Object -First 1
  $Password = $line -replace '^DEMO_PASSWORD=', ''
}
$body = Join-Path $env:TEMP 'soundconnect-kljuc.json'

# Odgovor sa zaglavljima (-i), da se vidi Idempotent-Replayed.
function Call([string]$Method, [string]$Path, [string]$Json, [string]$Token, [string]$Key) {
  $arguments = @('-s', '-i', '-X', $Method, "$Server$Path", '-H', 'Content-Type: application/json')
  if ($Token) { $arguments += @('-H', "Authorization: Bearer $Token") }
  if ($Key) { $arguments += @('-H', "Idempotency-Key: $Key") }
  if ($Json) {
    [IO.File]::WriteAllText($body, $Json)
    $arguments += @('--data-binary', "@$body")
  }
  & curl.exe @arguments | Where-Object { $_ -match '^(HTTP/|Idempotent-Replayed|\{)' }
}

function Token([string]$Login, [string]$App = 'mobile') {
  [IO.File]::WriteAllText($body, "{`"username`":`"$Login`",`"password`":`"$Password`",`"app`":`"$App`"}")
  $answer = & curl.exe -s -X POST "$Server/api/v1/sessions" -H 'Content-Type: application/json' --data-binary "@$body"
  return ($answer | ConvertFrom-Json).token
}

# Prvi poslat zahtev klijenta1 kod Marka.
function NextSent() {
  $page = & curl.exe -s "$Server/api/v1/requests?status=sent&limit=200" -H "Authorization: Bearer $sava" | ConvertFrom-Json
  $request = $page.items | Where-Object { $_.providerId -eq 'p-marko' } | Select-Object -First 1
  if (-not $request) { throw 'Nema više poslatih zahteva kod Marka: docker compose down -v; docker compose up -d' }
  return $request.id
}

function NewKey() { return [guid]::NewGuid().ToString('N') }
function Step([string]$Title) { Write-Host "`n== $Title" -ForegroundColor Cyan }

$sava = Token 'klijent1'
$marko = Token 'pruzalac1'
$kosta = Token 'moderator1' 'backoffice'

$id = NextSent
$key = NewKey
Step "1. Otkazivanje $id sa ključem $key (red ga šalje prvi put): 200"
Call POST "/api/v1/requests/$id/cancellation" '{"from":"sent"}' $sava $key

Step '2. Isti ključ i isto telo (odgovor se izgubio, red ponavlja): isti odgovor, Idempotent-Replayed: true, bez novog efekta'
Call POST "/api/v1/requests/$id/cancellation" '{"from":"sent"}' $sava $key

Step '3. Isti ključ, drugo telo: 422 idempotency-key-reused'
Call POST "/api/v1/requests/$id/cancellation" '{"from":"accepted"}' $sava $key

$id = NextSent
Step "4. Sukob: pružalac prihvata $id, pa stiže otkazivanje koje je klijent napravio bez mreže: 409 stale-request (prihvaćen)"
Call POST "/api/v1/requests/$id/acceptance" '{"from":"sent"}' $marko
Call POST "/api/v1/requests/$id/cancellation" '{"from":"sent"}' $sava (NewKey)

$id = NextSent
Step "5. Ista namera: moderator otkazuje $id, pa stiže otkazivanje klijenta: 200, stanje ostaje otkazan"
Call POST "/api/v1/requests/$id/cancellation" '{"from":"sent"}' $kosta
Call POST "/api/v1/requests/$id/cancellation" '{"from":"sent"}' $sava (NewKey)

Remove-Item $body -ErrorAction SilentlyContinue
