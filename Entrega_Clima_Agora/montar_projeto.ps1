$ErrorActionPreference = 'Stop'

$sourceRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectPath = Join-Path $sourceRoot 'previsao_tempo_app'

if (Test-Path $projectPath) {
    Write-Host 'A pasta previsao_tempo_app ja existe.' -ForegroundColor Yellow
    Write-Host 'Renomeie ou remova essa pasta antes de executar novamente.'
    exit 1
}

Write-Host 'Criando a estrutura Flutter para Android e Web...' -ForegroundColor Cyan
flutter create --platforms=android,web --project-name previsao_tempo $projectPath
if ($LASTEXITCODE -ne 0) { throw 'Falha ao executar flutter create.' }

Write-Host 'Copiando o codigo e os arquivos de configuracao...' -ForegroundColor Cyan
$pastasParaCopiar = @('lib', 'screenshots', 'docs', 'test')
foreach ($pasta in $pastasParaCopiar) {
    $origem = Join-Path $sourceRoot $pasta
    $destino = Join-Path $projectPath $pasta
    if (Test-Path $destino) { Remove-Item $destino -Recurse -Force }
    if (Test-Path $origem) { Copy-Item $origem $destino -Recurse -Force }
}

$arquivosParaCopiar = @('pubspec.yaml', 'README.md', '.gitignore', 'analysis_options.yaml')
foreach ($arquivo in $arquivosParaCopiar) {
    Copy-Item (Join-Path $sourceRoot $arquivo) (Join-Path $projectPath $arquivo) -Force
}

$manifestPath = Join-Path $projectPath 'android/app/src/main/AndroidManifest.xml'
if (Test-Path $manifestPath) {
    $manifesto = Get-Content $manifestPath -Raw
    if ($manifesto -notmatch 'android\.permission\.INTERNET') {
        $permissao = "`r`n    <uses-permission android:name=`"android.permission.INTERNET`" />"
        $manifesto = [regex]::Replace($manifesto, '(<manifest\b[^>]*>)', ('$1' + $permissao), 1)
        Set-Content -Path $manifestPath -Value $manifesto -Encoding UTF8
    }
}

Write-Host 'Instalando as dependencias...' -ForegroundColor Cyan
Push-Location $projectPath
try {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao executar flutter pub get.' }
} finally {
    Pop-Location
}

Write-Host ''
Write-Host 'Projeto preparado com sucesso!' -ForegroundColor Green
Write-Host "Pasta do projeto: $projectPath"
Write-Host 'Para executar no Chrome: cd previsao_tempo_app; flutter run -d chrome'
Write-Host 'Para executar no Android: cd previsao_tempo_app; flutter run'
