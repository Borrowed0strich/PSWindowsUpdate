$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Installing scheduled task on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $existing = Get-ScheduledTask -TaskName "PSWindowsUpdate2" -ErrorAction SilentlyContinue
        if ($existing) {
            Write-Host "Task already exists - skipping" -ForegroundColor Yellow
        } else {
            $action = New-ScheduledTaskAction -Execute "PowerShell.exe" `
                -Argument "-ExecutionPolicy Bypass -Command `"Import-Module PSWindowsUpdate; Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot -NotCategory 'Feature Packs'`""
            $trigger = New-ScheduledTaskTrigger -Daily -At 2am
            $settings = New-ScheduledTaskSettingsSet -RunOnlyIfNetworkAvailable -WakeToRun
            $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
            Register-ScheduledTask -TaskName "PSWindowsUpdate2" `
                -Action $action `
                -Trigger $trigger `
                -Settings $settings `
                -Principal $principal `
                -Description "Auto Windows Updates Daily"
            Write-Host "Task created successfully as SYSTEM" -ForegroundColor Green
        }
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
