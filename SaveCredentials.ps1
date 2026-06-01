# Define targets to save credentials for
$targets = @(
    @{ IP = "192.168.0.165" }
    # Add more machines here:
    # @{ IP = "192.168.0.170" }
    # @{ IP = "192.168.0.171" }
)

# Ensure creds folder exists
If (!(Test-Path "C:\Scripts\creds")) {
    New-Item -ItemType Directory -Path "C:\Scripts\creds" -Force
}

# Save encrypted password for each target
foreach ($target in $targets) {
    Write-Host "Saving credentials for $($target.IP)..." -ForegroundColor Cyan
    Read-Host -Prompt "Enter password for $($target.IP)" -AsSecureString |
        ConvertFrom-SecureString |
        Out-File "C:\Scripts\creds\$($target.IP).txt"
    Write-Host "$($target.IP) credentials saved!" -ForegroundColor Green
}

Write-Host "All credentials saved to C:\Scripts\creds\" -ForegroundColor Yellow
