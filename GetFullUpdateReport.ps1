$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

$allResults = @()

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Collecting update history from $($target.IP)..." -ForegroundColor Cyan
    $results = Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        Import-Module PSWindowsUpdate
        Get-WUHistory | Where-Object {
            $_.Title -like "KB*" -or
            $_.Categories -like "*Security*" -or
            $_.Categories -like "*Critical*" -or
            $_.Categories -like "*Update*"
        } | Select-Object ComputerName, Date, Title, Result, KB, ClientApplicationID
    }
    $allResults += $results
}

Write-Host "Collecting update history from HOST..." -ForegroundColor Cyan
$hostResults = Get-WUHistory | Where-Object {
    $_.Title -like "KB*" -or
    $_.Categories -like "*Security*" -or
    $_.Categories -like "*Critical*" -or
    $_.Categories -like "*Update*"
} | Select-Object ComputerName, Date, Title, Result, KB, ClientApplicationID
$allResults += $hostResults

Write-Host "`n========== FULL UPDATE REPORT ==========" -ForegroundColor Yellow
Write-Host "Generated: $(Get-Date)" -ForegroundColor Yellow
Write-Host "========================================`n" -ForegroundColor Yellow

$allResults | Sort-Object Date -Descending | Format-List ComputerName, Date, Title, Result, KB, ClientApplicationID

Write-Host "========================================" -ForegroundColor Yellow
Write-Host "Total updates found: $($allResults.Count)" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
