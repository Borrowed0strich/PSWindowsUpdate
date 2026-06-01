$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Verifying connectivity to $($target.IP)..." -ForegroundColor Cyan
    try {
        $result = Test-WSMan -ComputerName $target.IP -Credential $cred -Authentication Negotiate -ErrorAction Stop
        Write-Host "$($target.IP) - Connected successfully!" -ForegroundColor Green
    }
    catch {
        Write-Host "$($target.IP) - FAILED: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "Connectivity check complete!" -ForegroundColor Yellow
