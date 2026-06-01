# Define targets with their credentials
$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

# Loop through each target
foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Pushing updates to $($target.IP)..." -ForegroundColor Cyan
    Invoke-WUJob -ComputerName $target.IP -Credential $cred -Script {
        Import-Module PSWindowsUpdate
        Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot -NotCategory "Feature Packs"
    } -RunNow -Confirm:$false -Verbose -ErrorAction SilentlyContinue
}

Write-Host "All targets complete!" -ForegroundColor Yellow
