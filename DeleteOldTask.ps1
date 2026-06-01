$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Deleting old PSWindowsUpdate task on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $existing = Get-ScheduledTask -TaskName "PSWindowsUpdate" -ErrorAction SilentlyContinue
        if ($existing) {
            Unregister-ScheduledTask -TaskName "PSWindowsUpdate" -Confirm:$false
            Write-Host "Task deleted successfully" -ForegroundColor Green
        } else {
            Write-Host "Task not found - skipping" -ForegroundColor Yellow
        }
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
