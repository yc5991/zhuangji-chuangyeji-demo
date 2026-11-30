# Slim the repository with git filter-repo, following the audit's plan A / plan B.
#
#   Plan A: drop art/ (source/export/preview/reference/figma) from history and move
#           the runtime assets/art PNG/JPG files to Git LFS.
#           Expected clone size after rewrite: ~55-65 MiB (was 523 MiB).
#   Plan B: drop art/ *and* assets/art from history; ship runtime artwork as a
#           Release asset bundle instead.
#           Expected clone size after rewrite: ~8-25 MiB + the artwork download.
#
# This script only prepares a rewritten clone. It never pushes, never rewrites the
# remote and never deletes the original. Read the printed report, inspect the result
# and only then decide how to publish it (new repository or coordinated force-push).
#
# IMPORTANT: run `git clone --mirror` first (this script does it for you) and keep
# that mirror until the new history is verified. Without a backup, a bad rewrite is
# unrecoverable on the local machine.
#
# Example:
#   pwsh tools/slim-repo.ps1 -SourceUrl https://github.com/yc5991/zhuangji-chuangyeji-demo.git -WorkDir D:\zj-slim -Plan A
#   pwsh tools/slim-repo.ps1 ... -AnalyzeOnly   # only measure the current history

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SourceUrl,
    [Parameter(Mandatory = $true)]
    [string]$WorkDir,
    [ValidateSet('A', 'B')]
    [string]$Plan = 'A',
    # The mirror backup lives here. It must not exist yet: a backup is never overwritten.
    [string]$BackupDir,
    # Measure the current pack and path sizes, then stop.
    [switch]$AnalyzeOnly,
    # Plan A only: skip `git lfs migrate` (the runtime PNGs then stay in Git objects).
    [switch]$SkipLfs
)

$ErrorActionPreference = 'Stop'

function Invoke-Git {
    param([string]$Repository, [string[]]$Arguments)
    & git -C $Repository @Arguments
    if ($LASTEXITCODE -ne 0) { throw "git $($Arguments -join ' ') failed with exit code $LASTEXITCODE." }
}

function Get-DirectoryMiB {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return 0 }
    $bytes = (Get-ChildItem -LiteralPath $Path -Recurse -File -Force | Measure-Object -Property Length -Sum).Sum
    if (-not $bytes) { return 0 }
    return [math]::Round($bytes / 1MB, 1)
}

function Show-SizeReport {
    param([string]$Label, [string]$Repository)
    $pack = ((& git -C $Repository count-objects -vH) | Select-String '^size-pack:' | ForEach-Object { $_.Line -replace '^size-pack:\s*', '' }) -join ''
    $worktree = Get-DirectoryMiB -Path $Repository
    $gitDir = Get-DirectoryMiB -Path (Join-Path $Repository '.git')
    $objects = Get-DirectoryMiB -Path (Join-Path $Repository '.git\objects')
    Write-Output ("  {0,-12} working tree {1,8} MiB | .git {2,8} MiB (objects {3} MiB, pack {4})" -f $Label, $worktree, $gitDir, $objects, $pack)
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'git is not on PATH.' }
& git filter-repo --version
if ($LASTEXITCODE -ne 0) { throw 'git filter-repo is not installed. Install it with `pip install git-filter-repo`.' }

if (-not $BackupDir) { $BackupDir = Join-Path $WorkDir 'backup' }
$repository = Join-Path $WorkDir 'repo'
$mirror = Join-Path $BackupDir 'mirror.git'

if (Test-Path -LiteralPath $repository) { throw "Refusing to overwrite an existing checkout: $repository" }
if (Test-Path -LiteralPath $mirror) { throw "Refusing to overwrite an existing backup: $mirror" }
New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null

if ($Plan -eq 'A') {
    Write-Output 'Plan A target: ~55-65 MiB clone (art/ removed from history, assets/art on LFS).'
} else {
    Write-Output 'Plan B target: ~8-25 MiB clone plus a Release artwork bundle (art/ and assets/art removed).'
}

# 1. Back up every ref before touching anything. This mirror is the restore point.
Write-Output "Backing up all refs to $mirror ..."
Invoke-Git -Repository $WorkDir -Arguments @('clone', '--mirror', $SourceUrl, $mirror)
& git -C $mirror bundle create (Join-Path $BackupDir 'pre-slim.bundle') --all
if ($LASTEXITCODE -ne 0) { throw 'Could not write the bundle backup; stopping before the rewrite.' }
Write-Output 'Backup written. Restore with:'
Write-Output "  git clone $mirror restored.git"
Write-Output "  # or: git clone $(Join-Path $BackupDir 'pre-slim.bundle') restored.git"

# 2. Fresh working clone used for the rewrite (filter-repo expects a fresh clone).
Invoke-Git -Repository $WorkDir -Arguments @('clone', $SourceUrl, $repository)
Show-SizeReport -Label 'before' -Repository $repository

# 3. Quantify where the bytes are before changing history.
Invoke-Git -Repository $repository -Arguments @('filter-repo', '--analyze')
$pathSizes = Join-Path $repository '.git\filter-repo\analysis\path-all-sizes.txt'
if (Test-Path -LiteralPath $pathSizes) {
    Write-Output "Top paths by packed size ($pathSizes):"
    Get-Content -LiteralPath $pathSizes -TotalCount 15 | ForEach-Object { Write-Output "  $_" }
}
if ($AnalyzeOnly) {
    Write-Output 'AnalyzeOnly: no history was rewritten.'
    return
}

# 4. Drop the artwork history. Plan B also drops the runtime art that the build needs.
Write-Output "Removing artwork from history (plan $Plan) ..."
Invoke-Git -Repository $repository -Arguments @('filter-repo', '--invert-paths', '--path', 'art/', '--path-glob', '*.svg', '--path-glob', '*.fig', '--path-glob', '*.psd')
if ($Plan -eq 'B') {
    Invoke-Git -Repository $repository -Arguments @('filter-repo', '--invert-paths', '--path', 'assets/art/')
}

# 5. Plan A: runtime artwork moves to Git LFS. filter-repo runs first: LFS migration
#    does not remove anything from history by itself.
if ($Plan -eq 'A' -and -not $SkipLfs) {
    & git lfs version
    if ($LASTEXITCODE -ne 0) { throw 'git lfs is not installed; re-run with -SkipLfs or install Git LFS.' }
    Write-Output 'Migrating assets/art PNG/JPG to Git LFS ...'
    Invoke-Git -Repository $repository -Arguments @('lfs', 'install', '--local')
    & git -C $repository lfs track 'assets/art/**/*.png' 'assets/art/**/*.jpg'
    if ($LASTEXITCODE -ne 0) { throw 'git lfs track failed.' }
    Invoke-Git -Repository $repository -Arguments @('add', '.gitattributes')
    Invoke-Git -Repository $repository -Arguments @('commit', '-m', 'art: track runtime artwork with Git LFS')
    Invoke-Git -Repository $repository -Arguments @('lfs', 'migrate', 'import', '--include', 'assets/art/**/*.png,assets/art/**/*.jpg', '--everything')
}

# 6. Remove the unreachable objects that now hold the old artwork.
Write-Output 'Pruning unreachable objects ...'
Invoke-Git -Repository $repository -Arguments @('reflog', 'expire', '--expire=now', '--all')
Invoke-Git -Repository $repository -Arguments @('gc', '--prune=now', '--aggressive')
Show-SizeReport -Label 'after' -Repository $repository

# 7. Verification hints and publishing instructions. Nothing is pushed here.
Write-Output ''
Write-Output 'Next steps (manual):'
Write-Output "  1. Inspect: git -C $repository log --oneline --stat -n 5"
Write-Output "  2. Confirm sizes: git -C $repository count-objects -vH"
if ($Plan -eq 'A') {
    Write-Output '  3. Commit .gitattributes to keep assets/art in LFS: *.png and *.jpg under assets/art/.'
} else {
    Write-Output '  3. Publish assets/art as a Release zip/object-storage bundle and document the download step;'
    Write-Output '     a clone without that bundle cannot open the Cocos project.'
}
Write-Output '  4. Push only to a NEW empty repository (never to the original):'
Write-Output "       git -C $repository remote add slim <new-empty-repo-url>"
Write-Output "       git -C $repository push slim --mirror"
Write-Output '     Replacing the original remote requires force-push plus every collaborator re-cloning;'
Write-Output '     that is a coordinated decision, not something this script does.'
Write-Output ''
Write-Output "Backup kept at: $mirror (delete only after the new history is verified)"
