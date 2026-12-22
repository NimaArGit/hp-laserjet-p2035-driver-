<#
.SYNOPSIS
    Cleanly removes HP LaserJet P2035 / P2035n queues, drivers, and DriverStore packages.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Continue"

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-IsAdmin)) {
    Write-Host "[INFO] Requesting Administrator privileges..." -ForegroundColor Yellow
    Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"") -Verb RunAs
    exit 0
}

$models = @("HP LaserJet P2035", "HP LaserJet P2035n")

Write-Host "[1/3] Removing printer queues..." -ForegroundColor White
if (Get-Command -Name Remove-Printer -ErrorAction SilentlyContinue) {
    foreach ($m in $models) {
        Get-Printer -Name $m -ErrorAction SilentlyContinue | Remove-Printer -ErrorAction SilentlyContinue
    }
}

Write-Host "[2/3] Removing printer drivers from Print Spooler..." -ForegroundColor White
if (Get-Command -Name Remove-PrinterDriver -ErrorAction SilentlyContinue) {
    foreach ($m in $models) {
        Get-PrinterDriver -Name $m -ErrorAction SilentlyContinue | Remove-PrinterDriver -ErrorAction SilentlyContinue
    }
}

Write-Host "[3/3] Removing hp2030.inf packages from DriverStore..." -ForegroundColor White
$enumLines = & pnputil.exe /enum-drivers 2>&1
$currentOem = $null
foreach ($line in $enumLines) {
    if ($line -match "Published Name\s*:\s*(oem\d+\.inf)") {
        $currentOem = $Matches[1]
    } elseif ($currentOem -and $line -match "Original Name\s*:\s*hp2030\.inf") {
        Write-Host "      Deleting $currentOem (hp2030.inf)..." -ForegroundColor Gray
        & pnputil.exe /delete-driver $currentOem /uninstall /force 2>&1 | Out-Null
        $currentOem = $null
    }
}

Write-Host "[OK] HP LaserJet P2035 driver cleanup completed." -ForegroundColor Green
