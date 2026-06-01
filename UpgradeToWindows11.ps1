$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Initiating Windows 11 upgrade on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        Import-Module PSWindowsUpdate
        Get-WindowsUpdate -Category "Upgrades" -AcceptAll
        Install-WindowsUpdate -Category "Upgrades" -AcceptAll -AutoReboot
    }
    Write-Host "$($target.IP) upgrade initiated!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
