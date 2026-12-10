[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Clean,
    [switch]$AllAgents
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$RepoSkillsDir = Join-Path $RepoRoot "skills"

if (-not (Test-Path -LiteralPath $RepoSkillsDir)) {
    throw "스킬 디렉터리를 찾을 수 없습니다: $RepoSkillsDir"
}

function Normalize-PathString {
    param([string]$PathValue)
    if ([string]::IsNullOrWhiteSpace($PathValue)) {
        return $null
    }
    $clean = $PathValue.Trim()
    if ($clean.StartsWith("\??\")) {
        $clean = $clean.Substring(4)
    }
    return $clean.TrimEnd('\', '/')
}

$NormalizedRepoSkillsDir = Normalize-PathString ([System.IO.Path]::GetFullPath($RepoSkillsDir))

function Get-ReparseTarget {
    param([System.IO.FileSystemInfo]$Item)
    $isReparse = ($Item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0
    if (-not $isReparse) {
        return $null
    }
    $rawTarget = $Item.Target | Select-Object -First 1
    if (-not $rawTarget) {
        return ""
    }
    return (Normalize-PathString ([string]$rawTarget))
}

function Test-ManagedByRepo {
    param([string]$TargetPath)
    if ([string]::IsNullOrWhiteSpace($TargetPath)) {
        return $false
    }
    $prefix = $NormalizedRepoSkillsDir + "\"
    return $TargetPath.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)
}

function Remove-DirectoryLink {
    param([string]$LinkPath)
    $item = Get-Item -LiteralPath $LinkPath -Force -ErrorAction Stop
    $isReparse = ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0
    if (-not $isReparse) {
        throw "링크가 아닌 실제 디렉터리는 삭제할 수 없습니다: $LinkPath"
    }
    & cmd.exe /c rmdir "$LinkPath"
    if ($LASTEXITCODE -ne 0) {
        throw "Junction 링크 해제에 실패했습니다: $LinkPath"
    }
}

$RepoSkills = @()
if (-not $Clean) {
    $SkillDirs = Get-ChildItem -LiteralPath $RepoSkillsDir -Directory | Where-Object {
        -not $_.Name.StartsWith(".")
    }
    foreach ($dir in $SkillDirs) {
        $skillMd = Join-Path $dir.FullName "SKILL.md"
        if (Test-Path -LiteralPath $skillMd) {
            $firstLine = (Get-Content -LiteralPath $skillMd -TotalCount 1 -Encoding UTF8)
            if ($firstLine -ne "---") {
                Write-Warning "스킬 '$($dir.Name)'의 SKILL.md가 YAML frontmatter('---')로 시작하지 않습니다."
            }
            $RepoSkills += $dir
        } else {
            Write-Warning "'skills/$($dir.Name)' 건너뜀: SKILL.md 파일이 없습니다."
        }
    }
}

$ActiveSkillNames = @{}
foreach ($s in $RepoSkills) {
    $ActiveSkillNames[$s.Name.ToLowerInvariant()] = $true
}

$UserHome = $HOME
if ([string]::IsNullOrWhiteSpace($UserHome)) {
    $UserHome = $env:USERPROFILE
}

$Targets = @(
    @{ Name = "공통 에이전트 허브 (Codex / Orca / npx skills)"; Parent = (Join-Path $UserHome ".agents"); SkillsDir = (Join-Path $UserHome ".agents\skills"); Always = $true },
    @{ Name = "Claude Code"; Parent = (Join-Path $UserHome ".claude"); SkillsDir = (Join-Path $UserHome ".claude\skills"); Always = $false },
    @{ Name = "Cursor"; Parent = (Join-Path $UserHome ".cursor"); SkillsDir = (Join-Path $UserHome ".cursor\skills"); Always = $false },
    @{ Name = "Antigravity"; Parent = (Join-Path $UserHome ".gemini"); SkillsDir = (Join-Path $UserHome ".gemini\config\skills"); Always = $false }
)

Write-Host "저장소 스킬 경로: $NormalizedRepoSkillsDir" -ForegroundColor Cyan
if ($Clean) {
    Write-Host "실행 모드: 정리(CLEAN) - 이 저장소에서 연결한 링크를 모두 해제합니다." -ForegroundColor Yellow
} elseif ($DryRun) {
    Write-Host "실행 모드: 미리보기(DRY-RUN) - 실제 파일 시스템을 변경하지 않습니다." -ForegroundColor Yellow
} else {
    Write-Host "감지된 저장소 스킬: $($RepoSkills.Count)개" -ForegroundColor Cyan
}

foreach ($target in $Targets) {
    $shouldSync = $target.Always -or $AllAgents -or (Test-Path -LiteralPath $target.Parent)
    if (-not $shouldSync) {
        continue
    }

    $targetSkillsDir = $target.SkillsDir
    Write-Host "`n==> $($target.Name): $targetSkillsDir" -ForegroundColor White

    if (-not (Test-Path -LiteralPath $targetSkillsDir)) {
        if ($Clean) {
            Write-Host "  [없음] 대상 디렉터리가 존재하지 않습니다." -ForegroundColor DarkGray
            continue
        }
        if ($DryRun) {
            Write-Host "  [미리보기] 디렉터리 생성 예정: $targetSkillsDir" -ForegroundColor DarkCyan
        } else {
            New-Item -ItemType Directory -Path $targetSkillsDir -Force | Out-Null
            Write-Host "  [폴더생성] $targetSkillsDir" -ForegroundColor Green
        }
    }

    if (Test-Path -LiteralPath $targetSkillsDir) {
        $existingItems = Get-ChildItem -LiteralPath $targetSkillsDir -Force -ErrorAction SilentlyContinue
        foreach ($item in $existingItems) {
            $linkTarget = Get-ReparseTarget -Item $item
            if ($null -eq $linkTarget) {
                continue
            }
            if (-not (Test-ManagedByRepo -TargetPath $linkTarget)) {
                continue
            }

            $stillActive = (-not $Clean) -and $ActiveSkillNames.ContainsKey($item.Name.ToLowerInvariant())
            if (-not $stillActive) {
                if ($DryRun) {
                    Write-Host "  [미리보기] 링크 해제 예정: $($item.Name) -> $linkTarget" -ForegroundColor Yellow
                } else {
                    Remove-DirectoryLink -LinkPath $item.FullName
                    Write-Host "  [링크해제] $($item.Name)" -ForegroundColor Yellow
                }
            }
        }
    }

    if ($Clean) {
        continue
    }

    foreach ($skill in $RepoSkills) {
        $sourcePath = Normalize-PathString ([System.IO.Path]::GetFullPath($skill.FullName))
        $destPath = Join-Path $targetSkillsDir $skill.Name

        $existing = Get-Item -LiteralPath $destPath -Force -ErrorAction SilentlyContinue
        if ($null -eq $existing) {
            if ($DryRun) {
                Write-Host "  [미리보기] 링크 생성 예정: $($skill.Name) -> $sourcePath" -ForegroundColor Green
            } else {
                New-Item -ItemType Junction -Path $destPath -Target $sourcePath | Out-Null
                Write-Host "  [링크생성] $($skill.Name) -> $sourcePath" -ForegroundColor Green
            }
            continue
        }

        $existingTarget = Get-ReparseTarget -Item $existing
        if ($null -eq $existingTarget) {
            Write-Host "  [건너뜀] $($skill.Name): 일반 폴더/파일이 이미 존재하여 덮어쓰지 않습니다." -ForegroundColor DarkYellow
            continue
        }

        if ($existingTarget.Equals($sourcePath, [System.StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "  [유지] $($skill.Name) (이미 연결됨)" -ForegroundColor DarkGray
            continue
        }

        if (Test-ManagedByRepo -TargetPath $existingTarget) {
            if ($DryRun) {
                Write-Host "  [미리보기] 링크 재설정 예정: $($skill.Name) -> $sourcePath" -ForegroundColor Green
            } else {
                Remove-DirectoryLink -LinkPath $destPath
                New-Item -ItemType Junction -Path $destPath -Target $sourcePath | Out-Null
                Write-Host "  [재연결] $($skill.Name) -> $sourcePath" -ForegroundColor Green
            }
        } else {
            Write-Host "  [건너뜀] $($skill.Name): 외부 경로($existingTarget)에 연결된 스킬입니다." -ForegroundColor DarkYellow
        }
    }
}

Write-Host "`n동기화 완료." -ForegroundColor Cyan
