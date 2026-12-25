param(
    [switch]$AfterRestart
)

$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'This script can only run on Windows.'
}

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
$isAdministrator = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdministrator) {
    $scriptPath = $PSCommandPath
    $restartArgument = ''
    if ($AfterRestart) {
        $restartArgument = ' -AfterRestart'
    }
    $arguments = '-NoProfile -ExecutionPolicy Bypass -NoExit -File "{0}"{1}' -f $scriptPath, $restartArgument
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $arguments
    exit
}

function Invoke-RepairCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Arguments
    )

    Write-Host "`n> $FilePath $($Arguments -join ' ')" -ForegroundColor Cyan
    $previousErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $FilePath @Arguments
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }
    if ($exitCode -ne 0) {
        Write-Warning "$FilePath finished with exit code $exitCode."
    }
}

if (-not $AfterRestart) {
    Write-Host 'Phase 1/2: Check and repair the Windows system image.' -ForegroundColor Green
    Invoke-RepairCommand -FilePath 'sfc.exe' -Arguments @('/SCANNOW')
    Invoke-RepairCommand -FilePath 'Dism.exe' -Arguments @('/Online', '/Cleanup-Image', '/ScanHealth')
    Invoke-RepairCommand -FilePath 'Dism.exe' -Arguments @('/Online', '/Cleanup-Image', '/CheckHealth')
    Invoke-RepairCommand -FilePath 'Dism.exe' -Arguments @('/Online', '/Cleanup-Image', '/RestoreHealth')

    Write-Host "`nPhase 1 is complete. Restart the computer, then run this script again with -AfterRestart." -ForegroundColor Yellow
    Write-Host 'Example: .\Fix-MicrosoftStore.ps1 -AfterRestart'
    exit
}

Write-Host 'Phase 2/2: Re-register apps and reset Microsoft Store.' -ForegroundColor Green
Write-Host 'Some packages may show errors during re-registration. The script will continue.' -ForegroundColor Yellow

Get-AppxPackage -AllUsers | ForEach-Object {
    $package = $_
    try {
        Add-AppxPackage -DisableDevelopmentMode -Register "$($package.InstallLocation)\AppXManifest.xml" -ErrorAction Stop
    }
    catch {
        Write-Warning "Could not re-register package $($package.Name): $($_.Exception.Message)"
    }
}

Invoke-RepairCommand -FilePath 'sfc.exe' -Arguments @('/SCANNOW')
Invoke-RepairCommand -FilePath 'wsreset.exe' -Arguments @()

Write-Host "`nRepair steps are complete. Microsoft Store may open automatically after a short wait." -ForegroundColor Green
