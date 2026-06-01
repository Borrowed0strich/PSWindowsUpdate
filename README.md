# PSWindowsUpdate - Workgroup Windows Update Management

A complete PowerShell-based solution for managing Windows Updates across a workgroup network without requiring Windows Server or Active Directory.

## Overview

This collection of scripts uses the PSWindowsUpdate module to automate Windows Update management across multiple workstations. All scripts use a consistent credential format with encrypted password files stored locally on the HOST machine.

## Requirements

- Windows 11 HOST machine (management workstation)
- PSWindowsUpdate module (`Install-Module PSWindowsUpdate -Force`)
- WinRM enabled on all machines
- PowerShell 5.1 or later

## Quick Start

1. Create the scripts folder: `New-Item -ItemType Directory -Path "C:\Scripts"`
2. Copy all scripts to `C:\Scripts\`
3. Run `SaveCredentials.ps1` to save encrypted passwords
4. Run `VerifyConnectivity.ps1` to test WinRM connections
5. Follow the setup guide in the documentation

## Important Notes

- **Credentials**: Encrypted password files are stored in `C:\Scripts\creds\`. These are machine-specific and cannot be shared between Windows user accounts.
- **SYSTEM account**: The PSWindowsUpdate2 scheduled task on TARGETs MUST run as SYSTEM — otherwise it fails at 2am when no user is logged on (error 2147946720).
- **Update flags**: All update commands use `-MicrosoftUpdate -AcceptAll -AutoReboot -NotCategory "Feature Packs"` to catch all updates including .NET while blocking major Windows feature upgrades.
- **UsoSvc**: The Windows Update Orchestrator Service must be disabled on TARGETs. Use `LockUsoSvc.ps1` and `CreateUsoSvcWatchdog.ps1` to permanently prevent it from re-enabling.

## Script Categories

### Setup Scripts
| Script | Purpose |
|--------|---------|
| SaveCredentials.ps1 | Save encrypted TARGET credentials |
| InstallPSWindowsUpdateOnTargets.ps1 | Install PSWindowsUpdate module on TARGETs |
| InstallTaskOnHost.ps1 | Create HOST scheduled task |
| InstallTaskOnTargets.ps1 | Create TARGET scheduled task (runs as SYSTEM) |

### Update Management
| Script | Purpose |
|--------|---------|
| PushUpdates.ps1 | Push updates to all TARGETs |
| InstallAllUpdates.ps1 | Install all available updates via Invoke-WUJob |
| TriggerPSWindowsUpdate.ps1 | Manually trigger PSWindowsUpdate2 task |

### Native Update Lockdown
| Script | Purpose |
|--------|---------|
| DisableNativeUpdates.ps1 | Disable native Windows Update via registry |
| LockUsoSvc.ps1 | Lock UsoSvc via registry permanently |
| CreateUsoSvcWatchdog.ps1 | Create daily watchdog task to keep UsoSvc disabled |
| DisableWindowsUpdateUI.ps1 | Prevent users from manually checking for updates |
| RestartWUServices.ps1 | Restart wuauserv (leaves UsoSvc disabled) |

### Verification & Diagnostics
| Script | Purpose |
|--------|---------|
| VerifyConnectivity.ps1 | Test WinRM connectivity |
| CheckAvailableUpdates.ps1 | Check pending updates |
| CheckOptionalUpdates.ps1 | Check optional/Microsoft catalog updates |
| CheckUsoSvc.ps1 | Verify UsoSvc=Stopped/Disabled, wuauserv=Running/Manual |
| CheckRegKeys.ps1 | Verify registry keys are set correctly |
| CheckTaskPrincipal.ps1 | Verify PSWindowsUpdate2 runs as SYSTEM |
| CheckLastRunTime.ps1 | Check scheduled task last run time |
| CheckPSWindowsUpdateTask.ps1 | Verify task exists on TARGETs |
| CheckUpdateSource.ps1 | Verify updates came from PSWindowsUpdate |
| CheckRebootStatus.ps1 | Check if reboot is pending |
| CheckLatestUpdatesSetting.ps1 | Check IsContinuousInnovationOptedIn setting |
| GetWUHistory.ps1 | Get update history |
| GetFullUpdateReport.ps1 | Full KB/security update report across all machines |

### Hardware & System Info
| Script | Purpose |
|--------|---------|
| CheckWindowsVersion.ps1 | Check Windows version and build number |
| CheckTPM.ps1 | Check TPM version |
| CheckCPU.ps1 | Check CPU information |
| CheckDeliveryOptimization.ps1 | Check Delivery Optimization logs |

### Maintenance
| Script | Purpose |
|--------|---------|
| DeleteTask.ps1 | Delete PSWindowsUpdate2 task |
| DeleteOldTask.ps1 | Delete leftover PSWindowsUpdate task from Invoke-WUJob |
| FixTargetTaskUser.ps1 | Recreate task to run as SYSTEM |
| RebootTargets.ps1 | Reboot all TARGETs remotely |
| AddMoreKeys.ps1 | Set additional Windows Update registry keys |
| RevertLatestUpdatesSetting.ps1 | Revert IsContinuousInnovationOptedIn to OFF |
| ScanWithUsoSvc.ps1 | Temporarily enable UsoSvc to scan for optional updates |
| CheckKBHistory.ps1 | Search history for a specific KB number |
| UpgradeToWindows11.ps1 | Upgrade TARGETs from Windows 10 to Windows 11 |

## Scheduled Tasks

| Task | Location | Runs As | Schedule | Action |
|------|----------|---------|----------|--------|
| PSWindowsUpdate2 | HOST | Current User | Daily 2:00 AM | Runs PushUpdates.ps1 |
| PSWindowsUpdate2 | Each TARGET | SYSTEM | Daily 2:00 AM | Installs updates locally |
| DisableUsoSvc | Each TARGET | SYSTEM | Daily 1:00 AM | Keeps UsoSvc disabled |

## Expected Service State on TARGETs

```
UsoSvc   → Stopped / Disabled  ✅
wuauserv → Running / Manual    ✅
```

## Documentation

See `PSWindowsUpdate_Guide.docx` for the complete technical guide including setup instructions, troubleshooting, and onboarding checklists.

## License

MIT License — free to use, modify, and distribute.
