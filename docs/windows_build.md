# Windows build

How to export a playable Windows build of Death Border (issue #41).

## Requirements

- **Godot 4.7.2 stable** (the project uses `config/features = "4.7"`). Other versions may break the export or change scene files.
- **Export templates for 4.7.2.** Godot cannot export without them. Install them once per machine:
  - **From the editor:** `Editor → Manage Export Templates… → Download and Install`.
  - **Manually:** download `Godot_v4.7.2-stable_export_templates.tpz` from the
    [official Godot builds release](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable).
    It is a zip file. Copy the `windows_*` files and `version.txt` from its `templates/` folder into
    `%APPDATA%\Godot\export_templates\4.7.2.stable\`.

> Close the Godot editor before `git pull` or switching branches. An open editor can rewrite UIDs
> in `.tscn` files and cause "missing dependencies" errors. If that happens, close Godot,
> discard the stray changes with `git restore`, delete `game/.godot/` and reopen the project.

## Export preset

The preset lives in `game/export_presets.cfg` and is versioned:

| Setting | Value |
| --- | --- |
| Preset name | `Windows Desktop` |
| Architecture | `x86_64` |
| Embed PCK | off: the build is an `.exe` plus a `.pck` |
| Icon | `res://assets/ui/icons/icon.ico` |
| Product name | `Death Border` |

`export_path` is empty on purpose, so each person chooses where the build goes. Use `builds/` at the repository root: git ignores it.

## Export from the editor

1. Open `game/project.godot` in Godot 4.7.2.
2. `Project → Export…` and select **Windows Desktop**.
3. Click **Export Project…**, uncheck **Export With Debug**, and save as `builds/windows/death_border.exe`.

## Export from the command line

From the repository root, using the console build of Godot:

```powershell
New-Item -ItemType Directory -Force builds\windows
& "<path>\Godot_v4.7.2-stable_win64_console.exe" --headless --path game `
    --export-release "Windows Desktop" "$PWD\builds\windows\death_border.exe" *> builds\export.log
Select-String builds\export.log -Pattern "ERROR"
```

The path to the `.exe` must be absolute. If the export succeeds, the log ends with `[ DONE ] savepack` and has no `ERROR` lines.

## Output

```
builds/windows/
└── death_border.exe   # engine runtime + embedded game data (~110 MB)
```

The preset has **Embed PCK** enabled (`binary_format/embed_pck=true`), so the game data is packed inside the `.exe`. The single file can be moved or copied anywhere (for example, to the desktop) and still runs. To share the build, zip it:

```powershell
Compress-Archive -Path builds\windows\death_border.exe -DestinationPath builds\death_border_windows.zip -Force
```

The build is portable: players unzip it and run `death_border.exe`. There is no installer.

## Before sharing a build

- [ ] Exported from an up-to-date `dev` (or `main` for a delivery) with a clean `git status`.
- [ ] The export log has no `ERROR` lines.
- [ ] The game opens and the window title reads **Death Border**.
- [ ] A full run works: shoot, reload, open the barrier, finish a wave, extract or die.
- [ ] Gamepad input works.

## Save data

The game writes the best wave (`save.cfg`) and run telemetry (`telemetry/`) to `user://`, which on Windows is:

```
%APPDATA%\Godot\app_userdata\Death Border\
```

Collect playtest telemetry from that folder. The folder name comes from `config/name` in `project.godot`. Builds made before the rename used `app_userdata\death_border\`.

## Open items

- **Renderer:** the project uses `mobile`. Decide between `Forward+` and `Compatibility` for PC before the delivery build.
- **Version metadata:** `application/file_version` and `product_version` are empty. Fill them in when tagging.
- **Release:** tag `v0.1-prototipo` on `main` and attach the zip to a GitHub Release.
