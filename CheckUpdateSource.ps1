$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "`n=== $($target.IP) ===" -ForegroundColor Cyan

    Write-Host "`n-- Scheduled Task Last Run --" -ForegroundColor Yellow
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        Get-ScheduledTask -TaskName "PSWindowsUpdate2" |
            Get-ScheduledTaskInfo |
            Select-Object LastRunTime, LastTaskResult
    }

    Write-Host "`n-- PSWindowsUpdate Log (last 20 lines) --" -ForegroundColor Yellow
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        if (Test-Path "C:\Windows\PSWindowsUpdate.log") {
            Get-Content "C:\Windows\PSWindowsUpdate.log" | Select-Object -Last 20
        } else {
            Write-Host "PSWindowsUpdate.log not found" -ForegroundColor Red
        }
    }

    Write-Host "`n-- Windows Update Event Log (last 10) --" -ForegroundColor Yellow
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        Get-WinEvent -LogName "System" |
            Where-Object { $_.Message -like "*Windows Update*" } |
            Select-Object TimeCreated, Message -First 10
    }
}
