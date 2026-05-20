param(
    [Parameter(Mandatory = $true)]
    [string] $TargetOrg,
    [switch] $DryRun,
    [int] $WaitMinutes = 30
)

$ErrorActionPreference = "Stop"
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $repoRoot

$SfArgs = @(
    "project", "deploy", "start",
    "--manifest", (Join-Path $PSScriptRoot "package.xml"),
    "--target-org", $TargetOrg,
    "--wait", $WaitMinutes
)
if ($DryRun) {
    $SfArgs += "--dry-run"
}

Write-Host "Running from: $repoRoot"
Write-Host "sf $($SfArgs -join ' ')"
& sf @SfArgs
exit $LASTEXITCODE
