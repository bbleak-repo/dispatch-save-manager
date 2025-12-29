# Check for existing gh auth or try to set it up
$ghPath = "C:\Program Files\GitHub CLI\gh.exe"

# Try to use git credential manager to authenticate gh
Write-Host "Attempting to setup gh with git credentials..."
& $ghPath auth setup-git 2>&1

# Check auth status
$authStatus = & $ghPath auth status 2>&1
Write-Host $authStatus

# If not authenticated, try creating repo anyway (might prompt for auth)
if ($LASTEXITCODE -ne 0) {
    Write-Host "`nAttempting to create repo (may prompt for browser auth)..."
}

Set-Location "C:\temp\coding\dispatch"
& $ghPath repo create dispatch-save-manager --public --source=. --push --description "PowerShell script to backup and restore Dispatch game saves on Windows"
