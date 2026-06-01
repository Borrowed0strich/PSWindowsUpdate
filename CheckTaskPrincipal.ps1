$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Checking task principal on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $task = Get-ScheduledTask -TaskName "PSWindowsUpdate2" -ErrorAction SilentlyContinue
        if ($task) {
            [PSCustomObject]@{
                TaskName = $task.TaskName
                RunAs    = $task.Principal.UserId
                RunLevel = $task.Principal.RunLevel
                State    = $task.State
            }
        } else {
            Write-Host "PSWindowsUpdate2 task not found!" -ForegroundColor Red
        }
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
