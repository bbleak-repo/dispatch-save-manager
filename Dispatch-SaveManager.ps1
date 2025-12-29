# Dispatch Save Manager
# Backup and restore save files for the game Dispatch

$SavePath = "$env:LOCALAPPDATA\Dispatch\Saved\SaveGames"
$BackupRoot = "$env:USERPROFILE\Documents\DispatchBackups"

function Show-Menu {
    Clear-Host
    Write-Host "================================" -ForegroundColor Cyan
    Write-Host "   Dispatch Save Manager" -ForegroundColor Cyan
    Write-Host "================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Save Location: $SavePath"
    Write-Host "Backup Location: $BackupRoot"
    Write-Host ""
    Write-Host "[1] Backup current saves"
    Write-Host "[2] Restore from backup"
    Write-Host "[3] List existing backups"
    Write-Host "[4] Open save folder"
    Write-Host "[5] Open backup folder"
    Write-Host "[Q] Quit"
    Write-Host ""
}

function Show-SteamCloudWarning {
    Write-Host ""
    Write-Host "================================" -ForegroundColor Yellow
    Write-Host "  STEAM CLOUD SYNC WARNING" -ForegroundColor Yellow
    Write-Host "================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Before restoring saves, you should disable Steam Cloud for Dispatch:"
    Write-Host ""
    Write-Host "1. Right-click Dispatch in Steam Library"
    Write-Host "2. Click 'Properties'"
    Write-Host "3. Go to 'General' tab"
    Write-Host "4. Uncheck 'Keep game saves in the Steam Cloud'"
    Write-Host ""
    Write-Host "After restoring, you can re-enable it if desired."
    Write-Host ""
}

function Backup-Saves {
    if (-not (Test-Path $SavePath)) {
        Write-Host "Save folder not found: $SavePath" -ForegroundColor Red
        return
    }

    # Create backup folder if it doesn't exist
    if (-not (Test-Path $BackupRoot)) {
        New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null
    }

    # Create timestamped backup folder
    $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $backupName = Read-Host "Enter a name for this backup (or press Enter for timestamp only)"

    if ([string]::IsNullOrWhiteSpace($backupName)) {
        $backupFolder = "$BackupRoot\$timestamp"
    } else {
        # Sanitize the name
        $backupName = $backupName -replace '[\\/:*?"<>|]', '_'
        $backupFolder = "$BackupRoot\${timestamp}_$backupName"
    }

    try {
        Copy-Item -Path $SavePath -Destination $backupFolder -Recurse -Force
        Write-Host ""
        Write-Host "Backup created successfully!" -ForegroundColor Green
        Write-Host "Location: $backupFolder"

        $fileCount = (Get-ChildItem -Path $backupFolder -File -Recurse).Count
        Write-Host "Files backed up: $fileCount"
    }
    catch {
        Write-Host "Error creating backup: $_" -ForegroundColor Red
    }
}

function Restore-Saves {
    if (-not (Test-Path $BackupRoot)) {
        Write-Host "No backups found at: $BackupRoot" -ForegroundColor Red
        return
    }

    $backups = Get-ChildItem -Path $BackupRoot -Directory | Sort-Object Name -Descending

    if ($backups.Count -eq 0) {
        Write-Host "No backups found." -ForegroundColor Yellow
        return
    }

    Show-SteamCloudWarning

    Write-Host "Available backups:" -ForegroundColor Cyan
    Write-Host ""

    for ($i = 0; $i -lt $backups.Count; $i++) {
        Write-Host "[$($i + 1)] $($backups[$i].Name)"
    }
    Write-Host "[0] Cancel"
    Write-Host ""

    $selection = Read-Host "Select backup to restore"

    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
        Write-Host "Restore cancelled."
        return
    }

    $index = [int]$selection - 1
    if ($index -lt 0 -or $index -ge $backups.Count) {
        Write-Host "Invalid selection." -ForegroundColor Red
        return
    }

    $selectedBackup = $backups[$index]

    Write-Host ""
    Write-Host "You are about to restore: $($selectedBackup.Name)" -ForegroundColor Yellow
    Write-Host "This will OVERWRITE your current save files!" -ForegroundColor Red
    Write-Host ""
    $confirm = Read-Host "Are you sure? (yes/no)"

    if ($confirm -ne "yes") {
        Write-Host "Restore cancelled."
        return
    }

    try {
        # Create a backup of current saves before restoring (just in case)
        $preRestoreBackup = "$BackupRoot\_pre-restore_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss')"
        if (Test-Path $SavePath) {
            Copy-Item -Path $SavePath -Destination $preRestoreBackup -Recurse -Force
            Write-Host "Current saves backed up to: $preRestoreBackup" -ForegroundColor Gray
        }

        # Clear current saves and restore from backup
        if (Test-Path $SavePath) {
            Remove-Item -Path "$SavePath\*" -Recurse -Force
        } else {
            New-Item -ItemType Directory -Path $SavePath -Force | Out-Null
        }

        Copy-Item -Path "$($selectedBackup.FullName)\*" -Destination $SavePath -Recurse -Force

        Write-Host ""
        Write-Host "Restore completed successfully!" -ForegroundColor Green
        Write-Host ""
        Write-Host "IMPORTANT: Make sure Steam Cloud is disabled before launching the game," -ForegroundColor Yellow
        Write-Host "or Steam may overwrite these restored files with cloud saves!" -ForegroundColor Yellow
    }
    catch {
        Write-Host "Error restoring backup: $_" -ForegroundColor Red
    }
}

function List-Backups {
    if (-not (Test-Path $BackupRoot)) {
        Write-Host "No backup folder found at: $BackupRoot" -ForegroundColor Yellow
        return
    }

    $backups = Get-ChildItem -Path $BackupRoot -Directory | Sort-Object Name -Descending

    if ($backups.Count -eq 0) {
        Write-Host "No backups found." -ForegroundColor Yellow
        return
    }

    Write-Host ""
    Write-Host "Existing backups:" -ForegroundColor Cyan
    Write-Host ""

    foreach ($backup in $backups) {
        $fileCount = (Get-ChildItem -Path $backup.FullName -File -Recurse).Count
        $size = "{0:N2} MB" -f ((Get-ChildItem -Path $backup.FullName -File -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB)
        Write-Host "  $($backup.Name) - $fileCount files, $size"
    }
}

function Open-SaveFolder {
    if (Test-Path $SavePath) {
        Start-Process explorer.exe -ArgumentList $SavePath
    } else {
        Write-Host "Save folder does not exist: $SavePath" -ForegroundColor Red
    }
}

function Open-BackupFolder {
    if (-not (Test-Path $BackupRoot)) {
        New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null
    }
    Start-Process explorer.exe -ArgumentList $BackupRoot
}

# Main loop
do {
    Show-Menu
    $choice = Read-Host "Select an option"

    switch ($choice.ToUpper()) {
        "1" { Backup-Saves; Read-Host "Press Enter to continue" }
        "2" { Restore-Saves; Read-Host "Press Enter to continue" }
        "3" { List-Backups; Read-Host "Press Enter to continue" }
        "4" { Open-SaveFolder }
        "5" { Open-BackupFolder }
        "Q" { break }
        default { Write-Host "Invalid option" -ForegroundColor Red; Start-Sleep -Seconds 1 }
    }
} while ($choice.ToUpper() -ne "Q")

Write-Host "Goodbye!"
