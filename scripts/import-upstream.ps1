param(
    [string]$Destination = (Join-Path (Get-Location) "ONIO")
)

$ErrorActionPreference = "Stop"

$UpstreamUrl = "https://github.com/iqui27/nuvio-native-legacy.git"
$TargetUrl = "https://github.com/akcizur/uniovio.git"
$ExpectedTargetMain = "99a8e30237bec7217cf50c3aacd217dea3dc9c04"
$BackupBranch = "onio/pre-import-main-20261213"

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    & git @GitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed (exit $LASTEXITCODE): git $($GitArgs -join ' ')"
    }
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git is not installed or is not available in PATH."
}

$Destination = [System.IO.Path]::GetFullPath($Destination)
if (Test-Path -LiteralPath $Destination) {
    throw "Destination already exists: $Destination. Choose a new folder; this script never overwrites an existing working tree."
}

Write-Host "Cloning upstream (history retained; checkout deferred)..." -ForegroundColor Cyan
Invoke-Git clone --filter=blob:none --no-checkout $UpstreamUrl $Destination

Push-Location $Destination
try {
    Invoke-Git remote rename origin upstream
    Invoke-Git remote add origin $TargetUrl
    Invoke-Git fetch upstream master
    Invoke-Git fetch origin main

    $TargetSha = (& git rev-parse refs/remotes/origin/main).Trim()
    if ($LASTEXITCODE -ne 0) { throw "Cannot resolve target origin/main." }

    if ($TargetSha -ne $ExpectedTargetMain) {
        throw "Target main changed. Expected $ExpectedTargetMain but found $TargetSha. No push was made."
    }

    $TargetFiles = @(& git ls-tree --name-only $TargetSha)
    if ($LASTEXITCODE -ne 0) { throw "Cannot inspect target main tree." }
    if ($TargetFiles.Count -ne 1 -or $TargetFiles[0] -ne "README.md") {
        throw "Target main no longer contains only the initial README.md. No push was made."
    }

    $ExistingBackup = @(& git ls-remote --heads origin "refs/heads/$BackupBranch")
    if ($LASTEXITCODE -ne 0) { throw "Could not check whether the backup branch already exists." }
    if ($ExistingBackup.Count -gt 0) {
        throw "Backup branch already exists: $BackupBranch. No push was made."
    }

    Write-Host "Creating remote backup of the current target main..." -ForegroundColor Cyan
    Invoke-Git push origin "${TargetSha}:refs/heads/$BackupBranch"

    Write-Host "Publishing upstream master to target main with exact lease..." -ForegroundColor Cyan
    Invoke-Git push "--force-with-lease=refs/heads/main:$TargetSha" origin "refs/remotes/upstream/master:refs/heads/main"

    Write-Host "Creating local main branch from upstream master..." -ForegroundColor Cyan
    Invoke-Git switch -c main --track upstream/master
    Invoke-Git branch --set-upstream-to=origin/main main

    Write-Host ""
    Write-Host "Import completed." -ForegroundColor Green
    Write-Host "Local folder: $Destination"
    Write-Host "Remotes:"
    Invoke-Git remote -v
    Write-Host "Backup branch: $BackupBranch"
    Write-Host "Target main now points to upstream master."
    Write-Host "Upstream history is retained; no source files were rewritten by this script."
}
finally {
    Pop-Location
}
