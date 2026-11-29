# Third-party components

- **Cable Management Simulator**: required separately through Steam. Its original executable, Steam DLLs, scripts and assets remain the game owner's property. The public archive contains original mod code and minimal patch anchors, not a recovered game project. The locally generated PCK must remain private.
- **GDRE Tools 2.7.4**: fetched separately from its [official release](https://github.com/GDRETools/gdsdecomp/releases/tag/v2.7.4). The installer checks SHA-256 `AF24C563EEE501EFFB194D83595DE64696C32547B2246034DBFB891A24BFA0AD` before execution. The tool is not bundled or relicensed. Consult the [upstream licence](https://github.com/GDRETools/gdsdecomp/blob/master/LICENSE).
- **Godot**: the existing game uses Godot `4.7.1.stable.official.a13da4feb`. No replacement engine is distributed. See the game's original `THIRD_PARTY_NOTICES.txt` for its bundled dependencies.

The installer does not alter the executable, Steam manager script or Steam DLLs. Original game binaries are required for running the locally patched PCK.
