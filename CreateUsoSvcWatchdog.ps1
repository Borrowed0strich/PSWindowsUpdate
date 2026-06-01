$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Creating UsoSvc watchdog task on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $existing = Get-ScheduledTask -TaskName "DisableUsoSvc" -ErrorAction SilentlyContinue
        if ($existing) {
            Write-Host "Watchdog task already exists - skipping" -ForegroundColor Yellow
        } else {
            $action = New-ScheduledTaskAction -Execute "PowerShell.exe" `
                -Argument "-ExecutionPolicy Bypass -Command `"Stop-Service -Name UsoSvc -Force; Set-Service -Name UsoSvc -StartupType Disabled`""
            $trigger = New-ScheduledTaskTrigger -Daily -At 1am
            $settings = New-ScheduledTaskSettingsSet -RunOnlyIfNetworkAvailable
            $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
            Register-ScheduledTask -TaskName "DisableUsoSvc" `
                -Action $action `
                -Trigger $trigger `
                -Settings $settings `
                -Principal $principal `
                -Description "Keeps UsoSvc disabled to prevent native Windows Update"
            Write-Host "Watchdog task created successfully" -ForegroundColor Green
        }
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
