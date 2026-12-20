# Fate/EXTRA Record Ultrawide

A UE4SS mod for the Windows demo of **Fate/EXTRA Record**. It removes camera aspect-ratio constraints and keeps vertical field of view, including during dialogue camera changes.

## Download and install

Download the release ZIP from [GitHub Releases](https://github.com/eldiablonegrogato/Fate-Extra-Record-Ultrawide/releases/latest). Extract all ZIP contents into:

`<Steam library>\steamapps\common\Fate EXTRA Record Demo\Record\Binaries\Win64`

For a default Steam install, this is usually `C:\Program Files (x86)\Steam\steamapps\common\Fate EXTRA Record Demo\Record\Binaries\Win64`. If your Steam library is on another drive, use that library's path. The folder should contain the game's shipping `.exe`. Launch the demo through Steam after extraction.

The ZIP includes [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS) and this mod. The mod starts automatically; no `mods.txt` editing is needed.

**Already using UE4SS or other UE4SS mods?** Back up your existing `ue4ss` folder and `dwmapi.dll` before extracting. The release package may replace matching UE4SS files or settings. The source-only mod folder is available at `Mods/FateUltrawide` if you prefer to install it into an existing setup manually.

## Disable or remove

To disable the mod, remove `ue4ss/Mods/FateUltrawide/enabled.txt`. To remove the mod, delete `ue4ss/Mods/FateUltrawide`. Only remove `dwmapi.dll` and the `ue4ss` folder if this package installed them and no other UE4SS mods or settings are stored there.

## Compatibility

Tested on the Windows demo at 3440×1440. Other resolutions and game updates have not been tested.

## What it changes

- Sets `ULocalPlayer.AspectRatioAxisConstraint` to `AspectRatio_MaintainYFOV`.
- Disables `bConstrainAspectRatio` on camera components and `bDefaultConstrainAspectRatio` on player camera managers.
- Prepares the incoming camera before Unreal switches to its view target and reapplies settings after relevant objects are created, after map loads, and during engine ticks as a fallback.

This is an unofficial community mod and is not affiliated with TYPE-MOON, Aniplex, or UE4SS.

## License

The mod source in this repository is licensed under the MIT License. The release also includes UE4SS v4.0.0 under its own MIT License. Neither the source repository nor the release includes game files or game assets.

