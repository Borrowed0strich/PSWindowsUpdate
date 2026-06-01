$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Installing all Microsoft updates on $($target.IP)..." -ForegroundColor Cyan
    Invoke-WUJob -ComputerName $target.IP -Credential $cred -Script {
        Import-Module PSWindowsUpdate
        Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot -NotCategory "Feature Packs"
    } -RunNow -Confirm:$false -Verbose -ErrorAction SilentlyContinue
    Write-Host "$($target.IP) triggered!" -ForegroundColor Green
}

Write-Host "All targets complete! Wait a few minutes then run CheckLastRunTime.ps1" -ForegroundColor Yellow
