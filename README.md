# BlockIn

BlockIn is a 3D falling-block puzzle game made with Godot. It is a new project inspired by *Blockout* (1989), and is not an official release or affiliated with the original creators.

Created by [Carlosobp](https://github.com/Carlosobp). The original game is available on [Internet Archive](https://archive.org/details/msdos_Blockout_1989).

## Screenshots

![BlockIn gameplay](BlockIn1.png)

More screenshots: [BlockIn 2](BlockIn2.png) · [BlockIn 3](BlockIn3.png) · [BlockIn 4](BlockIn4.png).

## Features

- A configurable 3D playfield.
- Piece rotation along the playfield axes.
- Help, setup, credits, and high-score screens.
- Interface available in English, Spanish, French, German, and Italian.
- Background music.
- Export presets for Windows, Linux, Android, and iOS.

## Controls

| Keys | Action |
| --- | --- |
| `Q`, `W`, `E` | Rotate counter-clockwise |
| `A`, `S`, `D` | Rotate clockwise |
| Arrow keys | Move the piece in the playfield |
| `Space` | Drop the piece |
| `P` | Pause or resume |
| `O` | Toggle sound |
| `Esc` | Abort the game |

## Open and run the project

1. Install Godot 4.7 or a compatible version.
2. Clone or download this repository.
3. In Godot, import and open `project.godot`.
4. Press `F5` to run the project, or `F6` to run the current scene from the editor.

High scores are saved in Godot's user data directory on the device where the game is played.

## Export

`export_presets.cfg` includes presets for Windows Desktop, Linux/X11, Android, and iOS. In Godot, open **Project > Export**, install any export templates requested by the editor, and select the target preset.

- **Windows and Linux:** Export with Godot and the corresponding export templates.
- **Android:** Configure the Android export environment, including the JDK and Android SDK.
- **iOS:** Exporting and signing require macOS and Xcode. Before distribution, set your own bundle identifier and Apple Team ID in the iOS preset.

Exported builds are saved to `builds/`. That directory is excluded from Git so compiled binaries do not add to the source repository's history. An empty placeholder file keeps the directory available after cloning.

## Main files

- `main.gd`: game logic, interface, controls, and screens.
- `main.tscn`: main scene.
- `bloq.tscn`: auxiliary project scene.
- `project.godot`: Godot project settings.
- `export_presets.cfg`: export targets and settings.
- `musica.ogg`: background music.
- `BlockIn1.png`–`BlockIn4.png`: gameplay screenshots.

## License

This repository does not include a license. Contact the author before reusing or redistributing its code or assets.
