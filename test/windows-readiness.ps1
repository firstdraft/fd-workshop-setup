# Run on PowerShell 5.1 or 7. A temporary kit replaces Windows and Ubuntu
# probes and exercises the actual status, installer and verification scripts.
$ErrorActionPreference = 'Stop'
$kit = Join-Path ([IO.Path]::GetTempPath()) ('workshop checks ' + [guid]::NewGuid().ToString('N'))
$scripts = Join-Path $kit 'scripts'
$source = Join-Path (Split-Path -Parent $PSScriptRoot) 'workshop-kit/scripts'

function Assert-Step($Scenario, $File, $Code, $Message) {
    # check-status.ps1 prints a decision without setting an explicit exit code.
    $global:LASTEXITCODE = 0
    $output = & (Join-Path $scripts $File) | Out-String
    if ($LASTEXITCODE -ne $Code -or !$output.Contains($Message) -or
        ($Code -ne 0 -and $output -match '(?m)^(DONE:|RESULT: READY)')) {
        throw "$Scenario $File expected $Code and '$Message', got $LASTEXITCODE and '$output'"
    }
    Write-Host "PASS $Scenario $File"
}

try {
    New-Item -ItemType Directory -Path (Join-Path $scripts 'lib') -Force | Out-Null
    foreach ($file in 'lib/common.ps1', 'check-status.ps1', 'install-tools.ps1', 'verify.ps1') {
        Copy-Item (Join-Path $source $file) (Join-Path $scripts $file)
    }
    Add-Content -LiteralPath (Join-Path $scripts 'lib/common.ps1') -Value @'

$script:observed = $false
function Invoke-Native { throw 'Unexpected host command' }
function Get-CimInstance {
    return @{ BuildNumber = 22631; FreeSpace = 30GB; HypervisorPresent = $true; InstallState = 1 }
}
function Get-BitLockerState { 'Off' }
function Test-RestartPending { $false }
function Test-WslPackageInstalled { '2' }
function Get-WslDistros { $DistroName }
function Get-DistroWslVersion { '2' }
function Get-DistroDefaultUser { $LinuxUser }
function Invoke-LinuxScript($Path, $ScriptArguments, $TimeoutSec) {
    $result = @{ ExitCode = 0; Output = "[PASS] ruby: OK`n[CHECKED] ruby"; TimedOut = $false }
    if ($Path -like '*verify.sh') {
        $result.Output = '[PASS] Ubuntu'
        if ($Scenario -eq 'system-fail') { $result.Output = '[FAIL] Ubuntu' }
        if ($Scenario -ne 'system') { $result.Output += "`n[CHECKED] system" }
    }
    elseif ($ScriptArguments[0] -eq 'install') {
        if ($Scenario -eq 'complete' -or $ScriptArguments[1] -ne 'node') { throw 'Tried to reinstall a passing item' }
        $result.Output = if ($Scenario -eq 'no-receipt') { 'finished' } else { '[PASS] node: OK' }
        if ($Scenario -eq 'failed-receipt') { $result.Output += "`n[FAIL] node: incomplete" }
        if ($Scenario -eq 'failed-install') { $result.ExitCode = 1 }
    }
    elseif ($Path -like '*tools.sh') {
        switch ($Scenario) {
            'short' { $result.Output += ' node' }
            'timeout' { $result.TimedOut = $true }
            'crash' { $result.ExitCode = 2 }
            'interrupted' { $result.Output = '[PASS] ruby: OK' }
            'duplicate' { $result.Output += "`n[CHECKED] ruby" }
            'reordered' { $result.Output = "[PASS] node: OK`n[PASS] ruby: OK`n[CHECKED] ruby node" }
            'changed-incomplete' { if ($script:observed) { $result.Output = '' } }
            { $_ -in 'missing','no-receipt','failed-receipt','failed-install' -or ($_ -eq 'changed' -and $script:observed) } {
                $result.Output = "[PASS] ruby: OK`n[FAIL] node: missing`n[CHECKED] ruby node"
                $result.ExitCode = 1
            }
        }
        $script:observed = $true
    }
    return $result
}
'@
    Assert-Step complete check-status.ps1 0 'NEXT STEP: DONE'
    Assert-Step complete verify.ps1 0 'RESULT: READY'
    Assert-Step missing check-status.ps1 0 'NEXT STEP: INSTALL_TOOLS'
    Assert-Step missing install-tools.ps1 0 'DONE: all development tools'
    foreach ($failure in 'no-receipt','failed-receipt','failed-install') {
        Assert-Step $failure install-tools.ps1 1 'STOPPED: node failed'
    }
    Assert-Step system verify.ps1 1 'RESULT: NOT READY'
    Assert-Step changed verify.ps1 1 'RESULT: NOT READY'
    Assert-Step changed-incomplete verify.ps1 1 'RESULT: NOT READY'
    Assert-Step system-fail verify.ps1 1 'RESULT: NOT READY'
    foreach ($failure in 'short','timeout','crash','interrupted','duplicate','reordered') {
        Assert-Step $failure check-status.ps1 0 'NEXT STEP: STOP_INCOMPLETE'
        Assert-Step $failure install-tools.ps1 1 'Could not check'
        Assert-Step $failure verify.ps1 1 'RESULT: NOT READY'
    }
    Assert-Step complete install-tools.ps1 0 'DONE: all development tools'
    Assert-Step complete check-status.ps1 0 'NEXT STEP: DONE'
    Assert-Step complete verify.ps1 0 'RESULT: READY'
}
finally {
    if (Test-Path $kit) { Remove-Item -Recurse -Force -LiteralPath $kit }
}
exit 0
