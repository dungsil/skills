[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Name,

    [Parameter(Position = 1)]
    [string]$Description = "이 스킬이 수행하는 작업과 활성화 조건을 작성하세요.",

    [switch]$WithScripts,
    [switch]$WithReferences,
    [switch]$Sync
)

$ErrorActionPreference = "Stop"

if ($Name -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -or $Name.Length -gt 64) {
    throw "잘못된 스킬 이름입니다: '$Name'. 영문 소문자, 숫자, 단일 하이픈만 사용할 수 있습니다 (예: 'git-commit-helper', 최대 64자)."
}

$RepoRoot = Split-Path -Parent $PSScriptRoot
$TemplatePath = Join-Path $RepoRoot "templates\skill\SKILL.md"
$SkillDir = Join-Path $RepoRoot "skills\$Name"
$SkillMdPath = Join-Path $SkillDir "SKILL.md"

if (Test-Path -LiteralPath $SkillDir) {
    throw "이미 존재하는 스킬 디렉터리입니다: $SkillDir"
}

if (-not (Test-Path -LiteralPath $TemplatePath)) {
    throw "템플릿 파일을 찾을 수 없습니다: $TemplatePath"
}

$TitleWords = $Name -split '-' | ForEach-Object {
    if ($_.Length -gt 1) {
        $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1)
    } else {
        $_.ToUpperInvariant()
    }
}
$SkillTitle = $TitleWords -join ' '

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$TemplateContent = [System.IO.File]::ReadAllText($TemplatePath, $Utf8NoBom)

$Rendered = $TemplateContent.
    Replace("{{SKILL_NAME}}", $Name).
    Replace("{{SKILL_DESCRIPTION}}", $Description.Trim()).
    Replace("{{SKILL_TITLE}}", $SkillTitle)

New-Item -ItemType Directory -Path $SkillDir -Force | Out-Null
[System.IO.File]::WriteAllText($SkillMdPath, $Rendered, $Utf8NoBom)

if ($WithScripts) {
    New-Item -ItemType Directory -Path (Join-Path $SkillDir "scripts") -Force | Out-Null
}
if ($WithReferences) {
    New-Item -ItemType Directory -Path (Join-Path $SkillDir "references") -Force | Out-Null
}

Write-Host "[생성] $SkillMdPath" -ForegroundColor Green

if ($Sync) {
    $SyncScript = Join-Path $PSScriptRoot "sync-skills.ps1"
    & $SyncScript
} else {
    Write-Host "안내: 로컬 에이전트에 바로 연결하려면 .\scripts\sync-skills.ps1 을 실행하세요." -ForegroundColor Cyan
}
