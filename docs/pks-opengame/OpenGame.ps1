param(
    [ValidateSet('Install','Start','Update','Check','Backup')]
    [string]$Action = 'Start'
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$repo = 'https://github.com/tranphuc2026abc-prog/opengame.git'
$branch = 'feature/opengame-production-ready'
$root = Join-Path $env:LOCALAPPDATA 'PKS\OpenGame'
$source = Join-Path $root 'source'
$stamp = Join-Path $root 'build.txt'
$env:MOTION_DATA_DIR = Join-Path $root 'workspace'
$env:MOTION_BIND_HOST = '127.0.0.1'

function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Program failed with exit code $LASTEXITCODE."
    }
}

function Test-Requirements {
    foreach ($program in @('git.exe','node.exe','npm.cmd')) {
        Get-Command $program -ErrorAction Stop | Out-Null
    }
    $version = [version]((& node.exe --version).TrimStart('v'))
    if ($version -lt [version]'22.18.0') {
        throw 'Install Node.js 22.18.0 or later. Upstream CI uses 26.11.1.'
    }
    Invoke-Checked git.exe @('lfs','version')
    Write-Host "Node.js $version"
}

function Initialize-Source {
    New-Item -ItemType Directory -Force -Path $root | Out-Null
    if (!(Test-Path -LiteralPath (Join-Path $source '.git'))) {
        Invoke-Checked git.exe @('-c','filter.lfs.process=','-c','filter.lfs.smudge=','-c','filter.lfs.required=false','clone','--depth','1','--single-branch','--branch',$branch,$repo,$source)
    }
    $origin = git.exe -C $source remote get-url origin
    $current = git.exe -C $source branch --show-current
    if ($origin -ne $repo -or $current -ne $branch) {
        throw "Unexpected checkout in $source. Inspect the origin and branch."
    }
    Invoke-Checked git.exe @('-C',$source,'lfs','install','--local','--skip-smudge')
}

function Build-Studio {
    $head = git.exe rev-parse HEAD
    if ($LASTEXITCODE -ne 0) { throw 'Cannot read the source commit.' }
    $signature = "$head|$(& node.exe --version)|$((Get-FileHash -LiteralPath package-lock.json).Hash)"
    if ((Test-Path -LiteralPath $stamp) -and
        (Test-Path -LiteralPath 'node_modules\.package-lock.json') -and
        ((Get-Content -LiteralPath $stamp -Raw).Trim() -eq $signature)) {
        return
    }
    Invoke-Checked npm.cmd @('ci','--include=optional','--no-audit','--no-fund')
    Invoke-Checked npm.cmd @('run','build:studio')
    Set-Content -LiteralPath $stamp -Value $signature -Encoding Ascii
}

try {
    if ($Action -eq 'Backup') {
        if (!(Test-Path -LiteralPath $env:MOTION_DATA_DIR -PathType Container)) {
            throw 'The workspace does not exist yet.'
        }
        $backups = Join-Path $root 'backups'
        New-Item -ItemType Directory -Force -Path $backups | Out-Null
        $target = Join-Path $backups "workspace-$(Get-Date -Format 'yyyyMMdd-HHmmssfff').zip"
        Invoke-Checked tar.exe @('-a','-cf',$target,'-C',$root,'workspace')
        Write-Host "Backup: $target"
        exit 0
    }

    Test-Requirements
    if ($Action -eq 'Check') {
        foreach ($optional in @('codex','ffmpeg','ffprobe')) {
            $command = Get-Command $optional -ErrorAction SilentlyContinue
            if ($command) { Write-Host "$optional found" } else { Write-Host "$optional missing" }
        }
        Write-Host "Workspace: $env:MOTION_DATA_DIR"
        exit 0
    }

    Initialize-Source
    Push-Location -LiteralPath $source
    try {
        if ($Action -eq 'Update') {
            $changes = git.exe status --porcelain
            if ($LASTEXITCODE -ne 0 -or $changes) { throw 'Update requires a clean checkout.' }
            Invoke-Checked git.exe @('pull','--ff-only','origin',$branch)
        }
        Build-Studio
        if ($Action -eq 'Start') {
            New-Item -ItemType Directory -Force -Path $env:MOTION_DATA_DIR | Out-Null
            Invoke-Checked npm.cmd @('start')
        }
    } finally {
        Pop-Location
    }
} catch {
    Write-Error -ErrorAction Continue $_
    exit 1
}
