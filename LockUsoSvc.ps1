$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Locking UsoSvc on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $usoPath = "HKLM:\SYSTEM\CurrentControlSet\Services\UsoSvc"
        Set-ItemProperty -Path $usoPath -Name "Start" -Value 4 -Type DWord -Force
        Get-ScheduledTask -TaskPath "\Microsoft\Windows\UpdateOrchestrator\" |
            Disable-ScheduledTask -ErrorAction SilentlyContinue
        Stop-Service -Name "UsoSvc" -Force -ErrorAction SilentlyContinue
        Set-Service -Name "UsoSvc" -StartupType Disabled
        Write-Host "UsoSvc locked successfully" -ForegroundColor Green
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
