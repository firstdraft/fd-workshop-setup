param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Fallback', 'Elevation')]
    [string]$PathUnderTest
)

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -notlike '5.1.*') {
    throw 'Run this test with Windows PowerShell 5.1 (powershell.exe).'
}
$os = Get-CimInstance Win32_OperatingSystem
Write-Host "$($os.Caption) $($os.Version) [$($os.OSArchitecture)], Windows PowerShell $($PSVersionTable.PSVersion)"

$source = Join-Path (Split-Path -Parent $PSScriptRoot) 'workshop-kit'
$kit = Join-Path $env:TEMP ('workshop exit codes ' + [guid]::NewGuid().ToString('N'))
$scripts = Join-Path $kit 'scripts'
$common = Join-Path $scripts 'lib\common.ps1'

function Assert-Run($FilePath, $Arguments, $Settings, $ExpectedCode, $ExpectedText, $UnexpectedText = '') {
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = $FilePath
    $start.Arguments = $Arguments
    $start.WorkingDirectory = $kit
    $start.UseShellExecute = $false
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    foreach ($key in $Settings.Keys) { $start.EnvironmentVariables[$key] = $Settings[$key] }

    $process = [Diagnostics.Process]::Start($start)
    try {
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(20000)) { $process.Kill(); throw "$Arguments timed out" }
        $output = $stdout.Result + $stderr.Result
        if ($process.ExitCode -ne $ExpectedCode) {
            throw "$Arguments exited $($process.ExitCode), expected ${ExpectedCode}:`n$output"
        }
        foreach ($line in $ExpectedText) {
            if (-not $output.Contains($line)) { throw "Missing '$line':`n$output" }
        }
        if ($UnexpectedText -and $output.Contains($UnexpectedText)) { throw "Unexpected '$UnexpectedText':`n$output" }
        Write-Host "PASS ($PathUnderTest, exit $ExpectedCode): $($ExpectedText -join '; ')"
    }
    finally { $process.Dispose() }
}

try {
    New-Item -ItemType Directory -Path (Split-Path -Parent $common) -Force | Out-Null
    Copy-Item (Join-Path $source 'scripts\lib\common.ps1') $common
    Add-Content -LiteralPath $common -Value @'

# All privileged work is replaced in this scratch kit.
function Test-IsAdmin { $false }
function Get-BitLockerState { 'Off' }
function Invoke-Native { throw 'The test must not invoke a device command.' }
function Invoke-LinuxScript { throw 'The test must not invoke a Linux script.' }
function Invoke-Wsl { @{ Output = '/home/appdev/firstdraft-workshop' } }
function Get-CimInstance {
    param($ClassName)
    switch ($ClassName) {
        'Win32_ComputerSystem' { @{ HypervisorPresent = $false } }
        'Win32_Processor' { @{ VirtualizationFirmwareEnabled = $false } }
        default { throw "Unexpected CIM class $ClassName" }
    }
}
'@

    if ($PathUnderTest -eq 'Fallback') {
        Copy-Item (Join-Path $source 'Setup WSL without Claude.cmd') $kit
        Copy-Item (Join-Path $source 'scripts\setup-without-claude.ps1') $scripts
        Add-Content -LiteralPath $common -Value @'

$steps = [System.Collections.Queue]::new()
foreach ($step in $env:KIT_TEST_STEPS.Split(',')) { $steps.Enqueue($step) }
function Get-SetupStatus { @{ Checks = @(); NextStep = $steps.Dequeue() } }
function Read-Host($Prompt) {
    switch -Wildcard ($Prompt) {
        'Add the workshop user*' { 'yes' }
        'What do you want to call your app?*' { '' }
        'Press Enter to close this window' { '' }
        default { throw "Unexpected input prompt: $Prompt" }
    }
}
'@
        foreach ($child in 'install-wsl', 'setup-ubuntu', 'install-tools', 'configure', 'verify', 'handoff') {
            Set-Content -LiteralPath (Join-Path $scripts "$child.ps1") -Encoding Ascii -Value @'
param([switch]$ReplaceExistingUser, [string]$AppName)
$name = [IO.Path]::GetFileNameWithoutExtension($PSCommandPath)
Write-Output "Child progress: $name"
if ($name -eq 'setup-ubuntu' -and -not $ReplaceExistingUser) { exit 40 }
if ($name -eq 'handoff') { Write-Output "App name: $AppName" }
exit 0
'@
        }
        Set-Content -LiteralPath (Join-Path $scripts 'prepare-bios.ps1') -Encoding Ascii -Value @'
Write-Output "Child progress: $env:KIT_TEST_BIOS_MESSAGE"
exit ([int]$env:KIT_TEST_BIOS_CODE)
'@

        $launch = '/d /c call "Setup WSL without Claude.cmd"'
        Assert-Run $env:ComSpec $launch @{ KIT_TEST_STEPS = 'STOP_INCOMPLETE,DONE' } 1 @(
            'The Ubuntu checks did not finish'
        ) 'All done!'
        Assert-Run $env:ComSpec $launch @{ KIT_TEST_STEPS = 'INSTALL_WSL,SETUP_UBUNTU,INSTALL_TOOLS,CONFIGURE,HANDOFF,DONE' } 0 @(
            'Child progress: install-wsl', 'Child progress: setup-ubuntu', 'Child progress: install-tools',
            'Child progress: configure', 'Child progress: verify', 'Child progress: handoff',
            'App name: firstdraft-workshop', 'All done!'
        )
        foreach ($case in @(
            @{ Code = 0; Message = 'NOT NEEDED: virtualization is already turned on.'; Route = 'virtualization is already on, run this again now.' },
            @{ Code = 0; Message = 'RESTARTING INTO BIOS in 60 seconds.'; Route = 'change the setting there and run this again after Windows starts.' },
            @{ Code = 10; Message = 'Permission was not granted'; Route = 'Do not change BIOS settings. Run this again or ask the instructor for help.' },
            @{ Code = 21; Message = 'BitLocker could not be suspended'; Route = 'Do not change BIOS settings. Run this again or ask the instructor for help.' },
            @{ Code = 30; Message = 'No UEFI'; Route = 'See docs\BIOS-GUIDE.md for the manual route.' },
            @{ Code = 31; Message = 'Firmware restart failed'; Route = 'See docs\BIOS-GUIDE.md for the manual route.' }
        )) {
            $settings = @{ KIT_TEST_STEPS = 'ENABLE_VIRTUALIZATION'; KIT_TEST_BIOS_CODE = $case.Code; KIT_TEST_BIOS_MESSAGE = $case.Message }
            $unexpected = if ($case.Code -in 30, 31) { 'Do not change BIOS settings.' } else { 'for the manual route.' }
            Assert-Run $env:ComSpec $launch $settings 1 @("Child progress: $($case.Message)", $case.Route) $unexpected
        }
    }
    else {
        Copy-Item (Join-Path $source 'scripts\install-wsl.ps1') $scripts
        Copy-Item (Join-Path $source 'scripts\prepare-bios.ps1') $scripts
        Add-Content -LiteralPath $common -Value @'

function Start-Process {
    param($FilePath, $Verb, $ArgumentList, [switch]$Wait, [switch]$PassThru)
    if ($FilePath -ne 'powershell.exe' -or $Verb -ne 'RunAs' -or -not $Wait -or -not $PassThru) {
        throw 'Unexpected administrator launch.'
    }
    if ($env:KIT_TEST_LAUNCH -eq 'cancel') { throw [ComponentModel.Win32Exception]::new(1223) }
    if ($ArgumentList -notmatch '-LogPath "([^"]+)"') { throw 'Missing administrator log path.' }
    if ($env:KIT_TEST_LAUNCH -eq 'no-log') {
        Remove-Item -LiteralPath $Matches[1] -ErrorAction SilentlyContinue
    }
    else { Set-Content -LiteralPath $Matches[1] "Administrator log: exit $env:KIT_TEST_ADMIN_CODE" }
    [pscustomobject]@{ ExitCode = [int]$env:KIT_TEST_ADMIN_CODE }
}
'@
        $powershell = Join-Path $PSHOME 'powershell.exe'
        foreach ($entry in 'install-wsl', 'prepare-bios') {
            $launch = '-NoProfile -ExecutionPolicy Bypass -File "{0}"' -f (Join-Path $scripts "$entry.ps1")
            $codes = if ($entry -eq 'install-wsl') { 0, 1 } else { 0, 21, 30, 31 }
            foreach ($code in $codes) {
                Assert-Run $powershell $launch @{ KIT_TEST_ADMIN_CODE = $code } $code @('WAITING FOR PERMISSION', "Administrator log: exit $code")
            }
            Assert-Run $powershell $launch @{ KIT_TEST_LAUNCH = 'cancel' } 10 @('WAITING FOR PERMISSION', 'Permission was not granted')
            Assert-Run $powershell $launch @{ KIT_TEST_LAUNCH = 'no-log'; KIT_TEST_ADMIN_CODE = 1 } 1 @('The administrator window did not write a log')
        }
    }
}
finally { Remove-Item -LiteralPath $kit -Recurse -Force }
