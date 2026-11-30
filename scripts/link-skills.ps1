# Создаёт ссылку (junction) .claude\skills -> .agents\skills, чтобы Claude Code видел скиллы.
# Запуск из корня репозитория: powershell -ExecutionPolicy RemoteSigned -File scripts\link-skills.ps1
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $root '.agents\skills'
$claudeDir = Join-Path $root '.claude'
$link = Join-Path $claudeDir 'skills'

if (-not (Test-Path -LiteralPath $target -PathType Container)) {
    Write-Error "Не найдена папка со скиллами: $target"
}

$existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
if ($existing) {
    if ($existing.LinkType -eq 'Junction' -and @($existing.Target)[0] -eq $target) {
        Write-Output "Ссылка уже есть: $link"
        exit 0
    }
    # Чужую папку или ссылку не удаляем: в ней могут быть нужные файлы.
    Write-Error "Путь $link уже занят и не ведёт в $target. Проверь его и убери вручную."
}

New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
New-Item -ItemType Junction -Path $link -Target $target | Out-Null
Write-Output "Создана ссылка: $link -> $target"
