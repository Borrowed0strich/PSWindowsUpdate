$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Checking TPM on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        Get-WmiObject -Namespace "root\cimv2\security\microsofttpm" -Class Win32_Tpm |
            Select-Object IsActivated_InitialValue, IsEnabled_InitialValue, SpecVersion
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "Checking TPM on HOST..." -ForegroundColor Cyan
Get-WmiObject -Namespace "root\cimv2\security\microsofttpm" -Class Win32_Tpm |
    Select-Object IsActivated_InitialValue, IsEnabled_InitialValue, SpecVersion
Write-Host "All done!" -ForegroundColor Yellow
