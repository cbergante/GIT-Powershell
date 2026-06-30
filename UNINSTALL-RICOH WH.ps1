$name = "CNM RICOH WH"
$ip   = "192.168.2.225"

try {
    if (Get-Printer -Name $name -ErrorAction SilentlyContinue) {
        Remove-Printer -Name $name
    }
    if (Get-PrinterPort -Name $ip -ErrorAction SilentlyContinue) {
        Remove-PrinterPort -Name $ip
    }
    exit 0
} catch {
    exit 1
}