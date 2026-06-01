$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Disabling native Windows Update on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
        If (!(Test-Path $path)) { New-Item -Path $path -Force }
        New-ItemProperty -Path $path -Name "NoAutoUpdate" -Value 1 -PropertyType DWORD -Force
        New-ItemProperty -Path $path -Name "AUOptions" -Value 1 -PropertyType DWORD -Force
        Stop-Service -Name "UsoSvc" -Force -ErrorAction SilentlyContinue
        Set-Service -Name "UsoSvc" -StartupType Disabled
        Set-Service -Name "wuauserv" -StartupType Manual
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
