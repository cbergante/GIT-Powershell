# Intune Printer Deployment Scripts

PowerShell scripts for deploying network printers via Microsoft Intune as Win32 apps, enabling self-service installation through the Company Portal.

---

## Printers

| Printer Name | IP Address | Driver |
|---|---|---|
| CNM RICOH WH | 192.168.2.225 | Microsoft PCL6 Class Driver |
| CNM Xerox MY | 192.168.50.225 | Microsoft PCL6 Class Driver |

---

## Features

- Automatically installs the printer driver if not found on the device
- Idempotent — safely re-runs without duplicating ports or printers
- Logs all actions with timestamps to `C:\ProgramData\IT\Logs\`
- Returns exit code `0` (success) or `1` (failure) for accurate Intune reporting
- Supports self-service install and uninstall via Company Portal

---

## Files

```
📁 CNM-RICOH-WH/
├── Install-Printer.ps1       # Installs the CNM RICOH WH printer
└── Uninstall-Printer.ps1     # Removes the CNM RICOH WH printer

📁 CNM-Xerox-MY/
├── Install-Printer.ps1       # Installs the CNM Xerox MY printer
└── Uninstall-Printer.ps1     # Removes the CNM Xerox MY printer
```

---

## Packaging

Each printer is packaged separately into its own `.intunewin` file using the [Microsoft Win32 Content Prep Tool](https://github.com/microsoft/Microsoft-Win32-Content-Prep-Tool).

1. Place both `Install-Printer.ps1` and `Uninstall-Printer.ps1` into a folder
2. Run the Content Prep Tool:
   ```
   IntuneWinAppUtil.exe
   ```
3. Answer the prompts:
   - **Source folder:** path to the printer folder (e.g. `C:\CNM-RICOH-WH`)
   - **Setup file:** `Install-Printer.ps1`
   - **Output folder:** path to save the `.intunewin` file (e.g. `C:\Output`)
   - **Catalog folder:** `n`
4. Upload the generated `.intunewin` file to Intune

---

## Intune Configuration

| Setting | Value |
|---|---|
| App type | Windows app (Win32) |
| Installer type | PowerShell script |
| Install command | `Install-Printer.ps1` |
| Uninstaller type | PowerShell script |
| Uninstall command | `Uninstall-Printer.ps1` |
| Install behavior | System |
| Allow available uninstall | Yes |

### Detection Rule

| Setting | Value |
|---|---|
| Rule type | Registry |
| Key path | `HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Print\Printers\<Printer Name>` |
| Detection method | Key exists |

### Assignment

Set assignment to **Available for enrolled devices** targeting the relevant user group to make the printer visible and installable from the Company Portal.

---

## Logs

All actions are logged on the device at:

```
C:\ProgramData\IT\Logs\PrinterInstall.log
C:\ProgramData\IT\Logs\PrinterUninstall.log
```

For Intune-level troubleshooting, check the IME log on the device:

```
C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\IntuneManagementExtension.log
```

---

## Requirements

- Windows 10 1709 or later
- Device enrolled in Microsoft Intune
- Device must be Entra ID (Azure AD) joined or Hybrid joined
- Device must be on the network and able to reach the printer IP at time of installation
