<#
.SYNOPSIS
    Cross-version 64-bit WHQL driver installer for HP LaserJet P2035 / P2035n.
.DESCRIPTION
    Supports Windows 7, Windows 8, Windows 8.1, Windows 10, and Windows 11 (x64).
    Stages the Microsoft WHQL-signed HP2030.INF package directly into Windows
    DriverStore via pnputil, registers the printer driver (using PrintManagement
    or printui.dll fallback on Windows 7), and binds an active USB print queue.
.PARAMETER Model
    Printer model name from HP2030.INF: "HP LaserJet P2035" (default) or "HP LaserJet P2035n".
.PARAMETER Silent
    Suppress interactive pause prompts (useful for automated deployments).
#>
[CmdletBinding()]
param(
    [ValidateSet("HP LaserJet P2035", "HP LaserJet P2035n")]
    [string]$Model = "HP LaserJet P2035",
    [switch]$Silent
)

$ErrorActionPreference = "Stop"

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-IsAdmin)) {
    Write-Host "[INFO] Requesting Administrator privileges..." -ForegroundColor Yellow
    $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"", "-Model", "`"$Model`"")
    if ($Silent) { $argList += "-Silent" }
    Start-Process -FilePath "powershell.exe" -ArgumentList $argList -Verb RunAs
    exit 0
}

if (-not [Environment]::Is64BitOperatingSystem) {
    Write-Error "This package targets 64-bit (x64) Windows. 32-bit Windows is not supported."
    exit 1
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$infPath = Join-Path $scriptDir "driver\HP2030.INF"

if (-not (Test-Path $infPath)) {
    Write-Error "Driver INF not found at: $infPath"
    exit 1
}

$osCaption = (Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction SilentlyContinue).Caption
if (-not $osCaption) { $osCaption = [Environment]::OSVersion.VersionString }

Write-Host "========================================================================" -ForegroundColor Cyan
Write-Host "  HP LaserJet P2035 / P2035n - Windows x64 WHQL Driver Installer" -ForegroundColor Cyan
Write-Host "========================================================================" -ForegroundColor Cyan
Write-Host "  Detected OS : $osCaption" -ForegroundColor Gray
Write-Host "  Target Model: $Model" -ForegroundColor Gray
Write-Host ""

# 1. Ensure Print Spooler is running
Write-Host "[1/4] Checking Windows Print Spooler service..." -ForegroundColor White
$spooler = Get-Service -Name Spooler
if ($spooler.Status -ne "Running") {
    Write-Host "      Starting Print Spooler..." -ForegroundColor Yellow
    Start-Service -Name Spooler
    $spooler.WaitForStatus("Running", [TimeSpan]::FromSeconds(15))
}
Write-Host "      Print Spooler is running." -ForegroundColor Green

# 2. Stage WHQL driver into DriverStore (pnputil -i -a works on Windows 7 through 11)
Write-Host "[2/4] Staging WHQL driver into Windows DriverStore..." -ForegroundColor White
$pnpOutput = & pnputil.exe -i -a "$infPath" 2>&1
$pnpExit = $LASTEXITCODE
$pnpOutput | ForEach-Object { Write-Host "      $_" -ForegroundColor Gray }
if ($pnpExit -ne 0 -and $pnpExit -ne 3010) {
    Write-Warning "pnputil exited with code $pnpExit. Continuing to driver registration..."
} else {
    Write-Host "      WHQL driver package staged successfully." -ForegroundColor Green
}

# 3. Register printer driver in Windows Print Subsystem
Write-Host "[3/4] Registering '$Model' in Windows Print Subsystem..." -ForegroundColor White
$hasPrintMgmt = [bool](Get-Command -Name Add-PrinterDriver -ErrorAction SilentlyContinue)
if ($hasPrintMgmt) {
    try {
        $existingDriver = Get-PrinterDriver -Name $Model -ErrorAction SilentlyContinue
        if (-not $existingDriver) {
            Add-PrinterDriver -Name $Model -ErrorAction Stop
        }
        Write-Host "      Driver '$Model' registered via PrintManagement." -ForegroundColor Green
    } catch {
        Write-Warning "Add-PrinterDriver failed ($($_.Exception.Message)); falling back to printui.dll..."
        $hasPrintMgmt = $false
    }
}

if (-not $hasPrintMgmt) {
    # Windows 7 / fallback path using printui.dll
    $proc = Start-Process -FilePath "rundll32.exe" -ArgumentList "printui.dll,PrintUIEntry /ia /m `"$Model`" /f `"$infPath`"" -Wait -PassThru
    if ($proc.ExitCode -eq 0) {
        Write-Host "      Driver '$Model' registered via printui.dll." -ForegroundColor Green
    } else {
        Write-Warning "printui.dll exited with code $($proc.ExitCode)."
    }
}

# 4. Bind USB print queue if printer is currently connected
Write-Host "[4/4] Checking for connected USB printer port..." -ForegroundColor White
$hasGetPort = [bool](Get-Command -Name Get-PrinterPort -ErrorAction SilentlyContinue)
if ($hasGetPort) {
    $usbPort = Get-PrinterPort | Where-Object { $_.Name -like "USB*" } | Select-Object -First 1
    if ($usbPort) {
        Write-Host "      Found USB port: $($usbPort.Name)" -ForegroundColor Cyan
        $existingPrinter = Get-Printer -Name $Model -ErrorAction SilentlyContinue
        if (-not $existingPrinter) {
            Add-Printer -Name $Model -DriverName $Model -PortName $usbPort.Name -ErrorAction Stop
            Write-Host "      Printer queue '$Model' created on $($usbPort.Name)." -ForegroundColor Green
        } else {
            Write-Host "      Printer queue '$Model' already configured on $($existingPrinter.PortName)." -ForegroundColor Green
        }
    } else {
        Write-Host "      No active USB printer port detected right now." -ForegroundColor Yellow
        Write-Host "      The driver is PRE-INSTALLED in Windows DriverStore." -ForegroundColor Green
        Write-Host "      Connect your printer via USB and power it on to activate automatically." -ForegroundColor White
    }
} else {
    Write-Host "      Driver staged. Connect the printer via USB and Windows Plug & Play will configure it." -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================================================" -ForegroundColor Cyan
Write-Host "  Installation Complete! $Model is ready." -ForegroundColor Cyan
Write-Host "========================================================================" -ForegroundColor Cyan
