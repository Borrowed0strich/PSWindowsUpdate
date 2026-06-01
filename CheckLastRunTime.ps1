$targets = @(
    @{ IP = "192.168.0.165"; Username = "productionm-pc\prodman" }
    # Add more machines here:
    # @{ IP = "192.168.0.170"; Username = "office-pc\john" }
    # @{ IP = "192.168.0.171"; Username = "reception-pc\admin" }
)

foreach ($target in $targets) {
    $password = Get-Content "C:\Scripts\creds\$($target.IP).txt" | ConvertTo-SecureString
    $cred = New-Object System.Management.Automation.PSCredential($target.Username, $password)

    Write-Host "Checking last run time on $($target.IP)..." -ForegroundColor Cyan
    Invoke-Command -ComputerName $target.IP -Credential $cred -ScriptBlock {
        $tasks = @("PSWindowsUpdate2", "PSWindowsUpdate")
        foreach ($taskName in $tasks) {
            $task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
            if ($task) {
                $info = $task | Get-ScheduledTaskInfo
                Write-Host "Task: $taskName" -ForegroundColor Yellow
                $info | Select-Object LastRunTime, LastTaskResult
            }
        }
    }
    Write-Host "$($target.IP) done!" -ForegroundColor Green
}

Write-Host "All targets complete!" -ForegroundColor Yellow
