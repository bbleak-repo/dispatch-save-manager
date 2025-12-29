# Dispatch Save Manager

A PowerShell script to backup and restore save files for the game [Dispatch](https://store.steampowered.com/app/2592160/Dispatch/) on Windows.

## Features

- **Backup saves** with custom names and timestamps
- **Restore saves** from any backup (auto-creates safety backup before restoring)
- **List all backups** with file counts and sizes
- **Quick access** to save and backup folders via Explorer

## Installation

Download `Dispatch-SaveManager.ps1` or clone the repo:

```bash
git clone https://github.com/YOUR_USERNAME/dispatch-save-manager.git
```

## Usage

Run the script:

```powershell
powershell -ExecutionPolicy Bypass -File "Dispatch-SaveManager.ps1"
```

You'll see an interactive menu:

```
================================
   Dispatch Save Manager
================================

Save Location: C:\Users\...\AppData\Local\Dispatch\Saved\SaveGames
Backup Location: C:\Users\...\Documents\DispatchBackups

[1] Backup current saves
[2] Restore from backup
[3] List existing backups
[4] Open save folder
[5] Open backup folder
[Q] Quit
```

## Save File Location

Dispatch saves are stored at:
```
%LOCALAPPDATA%\Dispatch\Saved\SaveGames
```

Backups are stored at:
```
%USERPROFILE%\Documents\DispatchBackups
```

## Steam Cloud Warning

Before restoring saves, disable Steam Cloud sync for Dispatch:

1. Right-click Dispatch in Steam Library
2. Click **Properties**
3. Go to **General** tab
4. Uncheck **"Keep game saves in the Steam Cloud"**

Otherwise, Steam may overwrite your restored saves with the cloud version when you launch the game.

## Use Case

This tool is useful when you want to:
- Save your progress before a major decision point
- Try different story paths without losing progress
- Keep multiple "checkpoints" throughout the game

## License

MIT
