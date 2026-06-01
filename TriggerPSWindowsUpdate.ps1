$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Triggering PSWindowsUpdate2 on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        Start-ScheduledTask -TaskName "PSWindowsUpdate2"
    }
    Write-Host "$($target.IP) triggered successfully!" -ForegroundColor Green
}

Write-Host "All targets triggered! Wait 2-3 minutes before running checks." -ForegroundColor Yellow
