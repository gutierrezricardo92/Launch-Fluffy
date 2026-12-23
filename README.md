# Launch-Fluffy

A lightweight launcher for [Fluffy Mod Manager](https://www.nexusmods.com/site/mods/818), designed to simplify its execution and integration with [Playnite](https://playnite.link/).

## Features

- Automatic detection of Fluffy Mod Manager.
- PowerShell-based launcher.
- VBScript entry point for silent execution.
- Multilingual messages through an external JSON file.
- Designed for Playnite integration.

## Project Structure

```text
Fluffy-Launch/
├── Launch-Fluffy.ps1
├── Launch-Fluffy.vbs
└── messages.json
```

## Requirements

- Windows 10 / Windows 11.
- Windows PowerShell 5.1 or PowerShell 7+.
- [Playnite](https://playnite.link/) — Game library manager.
- [Fluffy Mod Manager](https://www.nexusmods.com/site/mods/818) — Mod manager for supported games.

## Installation

1. Download or clone this repository.
2. Place the launcher files in the same directory as `Modmanager.exe`, following the expected directory structure.
3. Execute `Launch-Fluffy.vbs` to start the launcher silently.

## Configuration

The `messages.json` file contains the localized messages used by the PowerShell script.

Keep this file alongside `Launch-Fluffy.ps1` and do not modify its structure unless you also update the corresponding script references.

## Playnite Integration

The VBScript entry point can be configured as an executable action in Playnite, allowing Fluffy Mod Manager to be launched without displaying a PowerShell console window.

## License

No license has been specified yet.