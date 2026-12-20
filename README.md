# Fate/EXTRA Record ultrawide helper

A small UE4SS Lua mod that removes camera-level aspect-ratio constraints and asks Unreal Engine to preserve vertical FOV. It was made for the Windows demo of **Fate/EXTRA Record**.

The mod was tested on a 3440×1440 display. The UI and camera framing looked right, and a one-frame pillarbox flash during a dialogue camera switch was fixed by configuring the incoming camera before the switch. Other resolutions and game updates have not been tested.

## Requirements

- The Windows demo of Fate/EXTRA Record
- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases) (included in the all-in-one download)

The mod-only download contains only the mod files. The all-in-one download also includes the official UE4SS v4.0.0 package under its MIT license. Neither download contains game files or the game's assets.

## Install

1. For the all-in-one download, extract its contents into `Record/Binaries/Win64`. For the mod-only download, install UE4SS there first, then copy `FateUltrawide` into `Record/Binaries/Win64/ue4ss/Mods/`.
2. UE4SS starts the mod automatically because its folder contains `enabled.txt`. On older UE4SS versions that do not support this marker, add this line to `Record/Binaries/Win64/ue4ss/Mods/mods.txt`:

   ```text
   FateUltrawide : 1
   ```

   Keep any existing entries in `mods.txt`.
3. Launch the demo through Steam.

## Remove or disable

To disable the mod, remove or rename its `enabled.txt` file (or set `FateUltrawide : 0` in `mods.txt`). To remove it, delete `ue4ss/Mods/FateUltrawide`. The all-in-one package is intended for a fresh UE4SS install; if you already use UE4SS or other UE4SS mods, use the mod-only download so your existing files and settings are not replaced.

## What it changes

- Sets `ULocalPlayer.AspectRatioAxisConstraint` to `AspectRatio_MaintainYFOV` (enum value `0`).
- Disables `bConstrainAspectRatio` on camera components.
- Disables `bDefaultConstrainAspectRatio` on player camera managers.
- Prepares the incoming camera before Unreal switches to its view target.
- Reapplies these settings when relevant Unreal objects are created, after map loads, and during engine ticks as a fallback.

## Troubleshooting

- If nothing changes, confirm UE4SS starts and that `ue4ss/Mods/FateUltrawide/enabled.txt` exists.
- Game updates or Steam file verification may remove UE4SS files; reinstall UE4SS if needed.
- Disable the mod by changing the entry to `FateUltrawide : 0` if you see crashes or unexpected framing.

This is an unofficial community mod and is not affiliated with TYPE-MOON, Aniplex, or the UE4SS project.

## License

The files in this repository are licensed under the MIT License. UE4SS is a separate project with its own license.

