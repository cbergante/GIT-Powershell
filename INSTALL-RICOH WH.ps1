# Printer 1: CNM RICOH WH
$ip      = "192.168.2.225"
$name    = "CNM RICOH WH"
$driver  = "Microsoft PCL6 Class Driver"
$logPath = "C:\ProgramData\IT\Logs\PrinterInstall.log"

# Ensure log directory exists
New-Item -ItemType Directory -Force -Path (Split-Path $logPath) | Out-Null

function Write-Log {
    param([string]$Message)
    $entry = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $Message"
    Add-Content -Path $logPath -Value $entry
    Write-Host $entry
}

try {
    Write-Log "Starting printer installation: $name"

    # Install driver if it doesn't already exist
    if (-not (Get-PrinterDriver -Name $driver -ErrorAction SilentlyContinue)) {
        Write-Log "Driver not found. Attempting to install: $driver"
        Add-PrinterDriver -Name $driver
        Write-Log "Printer driver installed: $driver"
    } else {
        Write-Log "Printer driver already exists: $driver"
    }

    # Add printer port if it doesn't already exist
    if (-not (Get-PrinterPort -Name $ip -ErrorAction SilentlyContinue)) {
        Add-PrinterPort -Name $ip -PrinterHostAddress $ip
        Write-Log "Printer port added: $ip"
    } else {
        Write-Log "Printer port already exists: $ip"
    }

    # Add printer if it doesn't already exist
    if (-not (Get-Printer -Name $name -ErrorAction SilentlyContinue)) {
        Add-Printer -Name $name -DriverName $driver -PortName $ip
        Write-Log "Printer added: $name"
    } else {
        Write-Log "Printer already exists: $name"
    }

    Write-Log "Installation complete."
    exit 0

} catch {
    Write-Log "ERROR: $_"
    exit 1
}