$existing = Get-ScheduledTask -TaskName "PSWindowsUpdate2" -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "Task already exists on HOST - skipping" -ForegroundColor Yellow
} else {
    $action = New-ScheduledTaskAction -Execute "PowerShell.exe" `
        -Argument "-ExecutionPolicy Bypass -File C:\Scripts\PushUpdates.ps1"
    $trigger = New-ScheduledTaskTrigger -Daily -At 2am
    $settings = New-ScheduledTaskSettingsSet -RunOnlyIfNetworkAvailable -WakeToRun
    Register-ScheduledTask -TaskName "PSWindowsUpdate2" `
        -Action $action `
        -Trigger $trigger `
        -RunLevel Highest `
        -Settings $settings `
        -Description "Push Windows Updates to all workgroup PCs"
    Write-Host "Task created successfully" -ForegroundColor Green
}
