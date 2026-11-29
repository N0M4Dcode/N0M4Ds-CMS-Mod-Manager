# N0M4D's Lighting Tools Mod

![N0M4D's Lighting Tools Mod promotional banner](https://raw.githubusercontent.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/main/assets/promotional/lighting-tools-mod.png)

*Illustrative promotional artwork, not a gameplay screenshot. Actual captures are labelled below.*

Custom cable colours, independent steady emission and animated data trails, rack lighting, and connected-cable selection—all integrated into the game's menus.

**Version:** 0.3.1-alpha · **Requires:** N0M4D's CMS Mod Manager, API 1 · **Game:** Windows x64 Steam build 26908361 · **Engine:** Godot 4.7.1.stable.official.a13da4feb

Previously named **N0M4D's LED Cables Mod** in 0.3.0-alpha. The stable folder/ID remains `n0m4d-led-cables` so existing preferences and dependencies continue to work. The new name covers both cable and rack tools.

## Download and install

1. Download the **combined Steam installer** from [GitHub Releases](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/releases). Use the `...Steam.zip` asset, not the automatic source archive.
2. Close the game, extract the complete ZIP and run `Install.cmd`. Protected Steam folders may require administrator privileges.
3. Setup checks the supported game hashes, downloads a pinned official GDRE dependency, backs up the original PCK and saves, and prepares the patch from your own game copy.
4. Launch using **Steam Play**. Open **N0M4D's CMS Mod Manager** on the main menu and enable **N0M4D's Lighting Tools Mod** if disabled.

**Not independently distributable yet:** the actual lighting scripts and shader are bundled into the manager's locally generated PCK. `N0M4DMods/n0m4d-led-cables/main.gd` only activates them. Copying that folder into an unmodified game, or installing it without the matching manager, does not install the lighting system. Do not download or share another player's patched PCK.

Existing users can rerun the matching manager installer to update. No save migration or mod-ID change is required. See [Installation](Installation) and [Updates and uninstall](Updates-and-Uninstall).

## Controls

| Action | Control / menu |
| --- | --- |
| Select/deselect the cable under your aim | **Shift + middle-click** or **F6** |
| Open editor for the selected cables | **F7** |
| Apply a group look | **Apply to N selected cables** inside that editor |
| Remove selection tint and close | **Clear selection & close** |
| Edit a held cable | Hold one end → **Esc → N0M4D MODS → Cable colours & animation** |
| Configure future cables | **Next-cut colours & animation** |
| Configure a rack | Native rack customisation → **LEDs** |
| Add a palette entry | **+ Add colour** |
| Remove a palette entry | **−** beside the entry |

Ordinary middle-click keeps the game's free-camera/rack functions. Native aiming, reach and covers still apply. In 0.3.0 menus, look for the old **LED Cables Mod** label. Controller-only navigation and every custom keybinding combination have not been validated.

## Cable colours and emission

- **Custom jacket colour:** recolours the displayed jacket without requiring any light. It does not change the game's native cable colour identity, contract requirements or electrical properties.
- **Steady emission:** optional constant jacket glow with its own **0–8** strength slider. Existing cables default to off.
- **Custom emission colour:** choose a separate glow colour or use the jacket hue.
- **Animated lighting / trails:** independent of steady emission, with a separate **0–8** strength slider. Trails can run over a dark, non-emissive jacket.
- Native route and desaturation cues take priority while active. Disabling the mod restores native appearance without deleting stored settings.

Colour pickers support RGB/HSV/hex. Toggles and sliders update their controls in place rather than reopening the menu. Bloom is scene-wide and renderer-dependent; this is not a general per-cable light-casting or real-time GI system.

## Palettes and animation modes

Both cable and rack editors support **1–16 colours**, numbered as Colour 1, Colour 2 and so on. **+ Add colour** appends an entry; **−** removes one and renumbers later entries. Each entry has its own picker. Rainbow generates its own spectrum rather than following the palette.

| Cable modes | Rack modes |
| --- | --- |
| Colour bands | Solid |
| Colour wave | Colour wave |
| Pulse | Pulse |
| Strobe | Strobe |
| Rainbow | Rainbow |
| Chase | Chase |
| Colour fade | Colour fade |
| Bidirectional data | Bidirectional data |
| Data packets | Data packets |
| Alternating | Alternating |
| Sparkle | Sparkle |

Strobe is opt-in and produces flashing light. These are configurable effects, not an arbitrary animation timeline or keyframe editor.

## Bidirectional data trails

**Odd-numbered colours (1, 3, 5…) show ← above their entries. Even-numbered colours (2, 4, 6…) show →.** The two sets travel in opposite directions on the same cable. With one entry, both directions use that colour. Directions follow the native cable endpoints/UVs, not fixed screen-left/right or client/server roles.

The bright packet head leads; its fading tail follows behind. **0.3.1-alpha corrects the reversed fading tail seen in 0.3.0-alpha**, including the related rack packet effects. Palette colour remains consistent from head through tail.

| Cable animation setting | Range / purpose |
| --- | --- |
| Speed | 0.1–4 overall rate |
| Data speed variation | 0–1; smoothly varies the two directions independently; zero gives constant speed |
| Animation strength | 0–8, independent of steady glow |
| Trail length | 0.02–0.8 of pattern spacing |
| Spacing | 0.1–4 metres between repeating patterns |

Variation is procedural, not a reading of game network activity. Packets simulate traffic visually; they do not add bandwidth, network simulation, faults or gameplay rewards. Some controls apply only to relevant effects. Rack speed uses its own effect scale and does not have the cable variation/spacing controls.

## Edit several connected cables

Select each cable using Shift + middle-click/F6; selected jackets show a gold tint and the game message reports the count. Press F7, adjust the look, then explicitly press **Apply to N selected cables**. The initial values come from the first selected cable. All displayed lighting settings are copied to the selection; cables outside it remain unchanged.

This works without cutting or disconnecting the cables. Selection is temporary and not saved. Applied lighting settings are saved on each cable. Saved named groups, client auto-detection, undo, copy/paste presets and rectangle selection are **not currently implemented**.

## New cuts and saved settings

**Next-cut colours & animation** retains the complete look for newly prepared cables: jacket colour, steady glow, palette, mode and animation controls. It does not recolour existing cables. The basic **Next cuts** switch controls steady emission only; turn off animated lighting separately if you also want future trails disabled.

Per-cable lighting survives ordinary save/load and inventory use. Each rack stores its own configuration. The manager retains the original native save directory; installation backs up saves without overwriting them. [Save locations and recovery](Saves-and-Troubleshooting).

## Rack lighting

Purchase the game's normal rack LED upgrade, open rack customisation and choose **LEDs**. Enable Custom LEDs, choose an effect, edit the palette and adjust **Speed (0.1–4)** and **Brightness (0–4)**. Colour A/B remain shortcuts for the first two entries. **Game presets** returns to the original selection.

Effects recolour the existing rack LEDs and their native local lights. The mod does not bypass upgrade ownership, replace rack models or add new cable boxes.

## Screenshots and showcase

[Watch the existing showcase on YouTube](https://youtu.be/8BlipIV8eu0) — **Cable Management Sim – RGB LED Cable Mod Showcase | Light Up Your Server Racks!**, by N0M4DCode. This is the existing recording and predates the 0.3.1 trail correction; it is not evidence of every newer control.

![Actual in-engine numbered palette editor](https://raw.githubusercontent.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/main/assets/screenshots/numbered-palette.png)

*Actual in-engine UI capture from the test runtime, showing numbered colours and direction arrows. The clipboard UI is the game's native styling.*

![Actual in-engine rack lighting editor](https://raw.githubusercontent.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/main/assets/screenshots/rack-editor.png)

*Actual rack editor captured in a loaded test room; not promotional artwork.*

![Rendered cable packet comparison](https://raw.githubusercontent.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/main/assets/screenshots/data-trails.png)

*In-engine render test using native generated cable geometry. This comparison scene is a verification fixture, not a gameplay room.*

## Compatibility and troubleshooting

| Problem | Check |
| --- | --- |
| Trails taper in front of the moving head | Update the combined installer to 0.3.1-alpha; 0.3.0 had this visual bug |
| No mod menu | Confirm the combined manager installer succeeded in the Steam folder you launch |
| No glow | Enable the mod and the appropriate steady/animated switch; check the matching strength slider and renderer |
| Jacket appears gold | Clear the temporary selection to see the ordinary colour |
| New-cut toggle off but trails remain | Steady emission and animated lighting are independent |
| Cannot change rack lights | Buy the native rack LED upgrade |
| Group settings did not change cables | Press Apply after editing; the group form stages changes until then |
| Steam update removed the mod | Reinstall only if the original game still matches the supported build; otherwise wait for a compatible manager update |
| Another PCK mod or override.cfg is installed | Resolve compatibility first; the installer refuses unexpected files |

Full Steam overlay/achievement/Cloud end-to-end checks, long sessions with many animated cables, other graphics backends and localisation remain unverified. See [release verification](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/blob/main/TESTING.md). The original Steam manager and binaries remain unchanged. Cloud synchronisation of mod preferences is not guaranteed.

## Mod authors and permissions

The lighting API is available through `api.CableAPI` and `api.RackAPI`. Depend on the stable ID `n0m4d-led-cables` when you require the feature enabled. [API reference](API-Reference) · [Manifest and lifecycle](Manifest-and-Lifecycle).

All rights reserved; source visible, reuse requires permission except for the explicit example-template permission. Do not redistribute generated game PCKs, recovered source, saves or development backups. [Licence](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/blob/main/LICENSE.txt).
