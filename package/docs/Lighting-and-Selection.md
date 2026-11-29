# Cable and rack lighting

## Edit one existing cable

Disconnect and hold one end, press **Esc**, and open **N0M4D's LED Cables Mod → Cable colours & animation**. Changes apply to that cable. Reconnect it when finished. Alternatively select the connected cable with Shift + middle-click and use F7.

## Edit several cables for a client

1. Aim at a cable and press **Shift + middle-click** or **F6**. Repeat for the cables you want. Selecting one again removes it from the selection.
2. Selected cables receive a gold tint; the game message shows the count. Ordinary middle mouse retains its native functions.
3. Press **F7**. The editor starts with the first selected cable's settings. Adjust the desired look.
4. Press **Apply to N selected cables**. This copies all displayed lighting settings to the selection. Merely adjusting the group editor does not apply changes.
5. Close, or choose **Clear selection & close** to remove the selection tint.

Selection is temporary and is not saved. Lighting settings are saved per cable. This is a manual group, not automatic client/contract classification, a drag-selection rectangle, or batch cutting. Native aiming/reach/cover restrictions still apply.

## Independent controls

| Control | Purpose |
| --- | --- |
| Custom jacket colour | Change cable colour without adding glow; native contract colour identity is unchanged |
| Steady emission | Give the jacket a constant glow; strength 0–8 |
| Custom emission colour | Use a separate glow colour instead of the jacket hue |
| Animated lighting / trails | Run the selected animation, even with steady emission off |
| Animation strength | Control only the animated layer, independently of steady glow |
| Speed | Overall animation rate |
| Data speed variation | Smooth independent speed variation in bidirectional mode; zero means constant speed |
| Trail length | Width of a packet relative to spacing |
| Spacing | Distance between repeating patterns along the cable |

For trails on a dark cable: turn **Steady emission off**, enable **Animated lighting / trails**, choose **Bidirectional data**, and optionally choose a dark jacket colour. Native route/desaturation cues suppress custom lighting while needed.

## Palettes and direction

Press **+ Add colour** to append a numbered entry and open the palette. Each entry has a colour picker supporting RGB/HSV/hex and a **−** button. You can keep **1–16 colours**. Removing an entry renumbers those after it.

In **Bidirectional data** mode, odd entries display **←** above their names; even entries display **→**. Odd colours move towards one cable end, even colours towards the other. With one colour, both directions use that colour. Arrows describe the cable's native endpoint/UV direction, not the screen's left and right or client/server roles.

Packet motion is cosmetic. Speed variation is procedural, not measured network traffic. Rainbow generates its own spectrum; the other modes use the palette according to the effect. Not every mode uses spacing or trail length.

Cable modes: Colour bands, Colour wave, Pulse, Strobe, Rainbow, Chase, Colour fade, Bidirectional data, Data packets, Alternating, Sparkle.

## Future cables

**Next-cut colours & animation** stores the full palette and look for newly prepared cables. The basic **Next cuts** toggle controls steady emission only; disable animated lighting separately if you also want future trails off. Existing cables are not changed by default edits.

## Rack LEDs

Buy the native rack LED upgrade, then open the rack's native customisation **LEDs** entry. Enable Custom LEDs, select a mode, edit the palette or use **+ Add colour**, and adjust speed/brightness. Colour A/B are shortcuts for the first two palette entries. **Game presets** returns to the original presets.

Rack modes: Solid, Colour wave, Pulse, Strobe, Rainbow, Chase, Colour fade, Bidirectional data, Data packets, Alternating, Sparkle. Each rack stores its own configuration. There is no arbitrary timeline/keyframe animation editor.

Disabling the LED mod restores native appearance and preserves settings. Re-enabling restores the custom look. Bloom is scene-wide and depends on graphics settings; it is not per-cable light casting. Strobe is opt-in and produces flashing light.
