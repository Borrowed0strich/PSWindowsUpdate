$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Starting scan with UsoSvc on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $path = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
        Write-Host "Enabling latest updates setting..." -ForegroundColor Yellow
        If (!(Test-Path $path)) { New-Item -Path $path -Force }
        Set-ItemProperty -Path $path -Name "AllowMUUpdateService" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path $path -Name "IsContinuousInnovationOptedIn" -Value 1 -Type DWord -Force
        Write-Host "Temporarily enabling UsoSvc..." -ForegroundColor Yellow
        Set-Service -Name "UsoSvc" -StartupType Manual
        Start-Service -Name "UsoSvc"
        Start-Sleep -Seconds 5
        Write-Host "Scanning for updates..." -ForegroundColor Cyan
        Import-Module PSWindowsUpdate
        $updates = Get-WindowsUpdate -MicrosoftUpdate -Verbose
        if ($updates -and $updates.Count -gt 0) {
            Write-Host "Found $($updates.Count) update(s) - installing..." -ForegroundColor Green
            Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot -NotCategory "Feature Packs"
            Write-Host "Latest updates setting left ENABLED as updates were found" -ForegroundColor Green
        } else {
            Write-Host "No updates found - reverting latest updates setting..." -ForegroundColor Yellow
            Set-ItemProperty -Path $path -Name "IsContinuousInnovationOptedIn" -Value 0 -Type DWord -Force
            Set-ItemProperty -Path $path -Name "AllowMUUpdateService" -Value 0 -Type DWord -Force
            Write-Host "Latest updates setting reverted to OFF" -ForegroundColor Green
        }
        Write-Host "Re-disabling UsoSvc..." -ForegroundColor Yellow
        Stop-Service -Name "UsoSvc" -Force -ErrorAction SilentlyContinue
        Set-Service -Name "UsoSvc" -StartupType Disabled
        $usoPath = "HKLM:\SYSTEM\CurrentControlSet\Services\UsoSvc"
        Set-ItemProperty -Path $usoPath -Name "Start" -Value 4 -Type DWord -Force
        Get-ScheduledTask -TaskPath "\Microsoft\Windows\UpdateOrchestrator\" |
            Disable-ScheduledTask -ErrorAction SilentlyContinue
        Write-Host "UsoSvc re-disabled successfully" -ForegroundColor Green
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
