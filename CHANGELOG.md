# Changelog

## 0.3.1-alpha

- Fixed cable Chase, Data packets and Bidirectional data fades appearing ahead of their moving heads. Fading light now trails behind the head in each direction.
- Corrected the same orientation in rack Bidirectional data/Data packets and kept each packet's palette colour consistent across its head and tail.
- Renamed the displayed lighting feature to **N0M4D's Lighting Tools Mod**. The stable mod ID, folder, saved keys, API version and game-build compatibility remain unchanged.
- Added a dedicated lighting wiki page, repaired sidebar navigation, included the existing showcase video, and added clearly labelled promotional art plus actual in-engine captures.
- Added rendered directional regression assertions covering both cable directions and rack fades.

The combined manager installer is still required. This is not a standalone lighting pack or a new loader architecture.

## 0.3.0-alpha

Steam-folder installation, main-menu manager, cable/rack palettes, opposing trails, connected-cable selection and bulk editing, save integration, guarded repair/uninstall and developer documentation. The original runtime verification passed 117 assertions; the directional fade defect reported afterward is corrected in 0.3.1-alpha.
