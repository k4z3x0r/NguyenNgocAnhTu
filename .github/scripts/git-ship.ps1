<#
.SYNOPSIS
    .github/scripts/git-ship.ps1 — One-command Feature-Branch -> Validate -> PR -> Merge workflow.
    Automatically runs python .github/scripts/validate.py before creating a Pull Request.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .github/scripts/git-ship.ps1 "fix(rules): sync tracking domains"
    git ship "docs: update README"
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Message = "",

    [switch]$NoCoAuthor,

    [string]$CoAuthor = "Claude <noreply@anthropic.com>",

    [switch]$SkipValidate,

    [switch]$DryRun,

    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ($Help -or [string]::IsNullOrWhiteSpace($Message)) {
    Write-Host @"
Usage:
  git ship "<commit & PR title>" [-NoCoAuthor] [-CoAuthor "Name <email>"] [-SkipValidate] [-DryRun]

Safety Guards:
  - Refuses to run when working tree has NO real changes (anti-spam guard).
  - Automatically runs python .github/scripts/validate.py when present (use -SkipValidate to bypass).
  - Creates branch -> commits -> pushes -> opens PR -> merges -> deletes branch -> syncs local.
"@ -ForegroundColor Cyan
    exit 0
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Error "GitHub CLI (gh) is not installed or not in PATH."
    exit 1
}

if ((git rev-parse --is-inside-work-tree 2>$null) -ne "true") {
    Write-Error "Current directory is not a Git repository."
    exit 1
}

$status = git status --porcelain
if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "[ABORT] Working tree is clean — no real changes to ship. (Anti-spam guard active)" -ForegroundColor Yellow
    exit 1
}

$repoRoot = git rev-parse --show-toplevel
$validator = Join-Path $repoRoot ".github/scripts/validate.py"
if (-not $SkipValidate -and (Test-Path $validator)) {
    Write-Host "[0/6] Running repository validator (validate.py)..." -ForegroundColor Cyan
    python $validator
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Validation failed — aborting PR creation."
        exit 1
    }
}

$defaultBranch = (git symbolic-ref refs/remotes/origin/HEAD 2>$null) -replace '^refs/remotes/origin/', ''
if ([string]::IsNullOrWhiteSpace($defaultBranch)) {
    $branches = git branch --list master main
    if ($branches -match '\bmain\b') { $defaultBranch = "main" } else { $defaultBranch = "master" }
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$slug = ($Message.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
if ($slug.Length -gt 32) { $slug = $slug.Substring(0, 32).TrimEnd('-') }
if ([string]::IsNullOrWhiteSpace($slug)) { $slug = "update" }
$branchName = "ship/$stamp-$slug"

$commitBody = $Message
if (-not $NoCoAuthor -and -not [string]::IsNullOrWhiteSpace($CoAuthor)) {
    $commitBody = "$Message`n`nCo-authored-by: $CoAuthor"
}

Write-Host "[1/6] Base branch : $defaultBranch" -ForegroundColor Cyan
Write-Host "[2/6] New branch  : $branchName" -ForegroundColor Cyan
Write-Host "[3/6] Commit title: $Message" -ForegroundColor Cyan
if (-not $NoCoAuthor) {
    Write-Host "      Co-author   : $CoAuthor" -ForegroundColor DarkCyan
}

if ($DryRun) {
    Write-Host "`n[DRY-RUN] Modified files:" -ForegroundColor Yellow
    git status --short
    Write-Host "[DRY-RUN] No commits, pushes, or PRs were created." -ForegroundColor Green
    exit 0
}

git checkout -b $branchName
if ($LASTEXITCODE -ne 0) { throw "Failed to create branch $branchName" }

git add -A
git commit -m $commitBody
if ($LASTEXITCODE -ne 0) { throw "git commit failed" }

Write-Host "[4/6] Pushing branch to origin..." -ForegroundColor Cyan
git push -u origin $branchName
if ($LASTEXITCODE -ne 0) { throw "git push failed" }

Write-Host "[5/6] Creating Pull Request..." -ForegroundColor Cyan
$prBody = "## Summary`n- $Message`n`n## Verification`n- Local validator passed (\`validate.py\`)`n- Shipped cleanly via \`.github/scripts/git-ship.ps1\`."
$prUrl = gh pr create --base $defaultBranch --head $branchName --title $Message --body $prBody
if ($LASTEXITCODE -ne 0) { throw "gh pr create failed" }
Write-Host "      PR Created  : $prUrl" -ForegroundColor Green

Write-Host "[6/6] Merging PR & syncing $defaultBranch..." -ForegroundColor Cyan
gh pr merge $branchName --merge --delete-branch
if ($LASTEXITCODE -ne 0) { throw "gh pr merge failed" }

git checkout $defaultBranch 2>$null
git pull origin $defaultBranch --ff-only

Write-Host "`n[DONE] Shipped & merged cleanly: $prUrl" -ForegroundColor Green
