# BadBad Mod (BBM) for Queen's Domain

I made BadBad Mod for the way I like to play Queen's Domain. It brings together my own quality-of-life tweaks and features I liked from other mods. I'm sharing it in case you like playing this way too. 🙂

**v1.5.0** · Tested with Queen's Domain **1.01.07** on Windows and [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) · [Installation](#install-or-remove)

## Features

| Feature | How it works |
| --- | --- |
| **Graphics** | Native resolution, temporal anti-aliasing and 16x anisotropic filtering, without retro pixel filtering or dithering. Your saved video preferences stay intact. |
| **Pickup shimmer** | Choose **Off** for the game's original pickups, **Low** for a subtle pulse, **Mid** for a stronger pulse, **High** for a pale-gold beam, or **Over Here!** for a bouncing red arrow. |
| **Enemy HP bars** | **Off** hides enemy and boss bars. **HP bar** shows current/max HP. **HP bar + damage** (default) also flashes the last hit beside the enemy's name. Video settings demonstrate all three modes on the game's own enemy bar. Restart to apply; your own HP readout is unchanged. |
| **Drag to equip** | In **Status & Inventory**, drag a weapon, throwable or charm onto a compatible slot. Normal equip rules and click controls still apply. |
| **Item stats** | Beneath the lore, weapons list Attack and base stamina recovery time; throwables list Attack and Return time. Buffs show their effects and remedies say what they cure. |
| **Healing bonus** | The status screen shows your healing bonus as a percentage; herbs and potions show the extra HP they restore. |
| **Status effect names** | Active effects stack above the usable-item icon at the bottom left. Names disappear as each effect ends. |
| **Widescreen** | The title screen, Game Over screen, settings menus, and Status & Inventory use the extra width without stretching controls. In gameplay, the camera, HP/stamina, compass and usable-item icon adapt to the viewport. The Strange Mushroom meter stays at the bottom right. Status borders such as Poison expand to the edges on ultrawide. |
| **[Quick Save / Load](#quick-save--load)** | **F5** saves your progress separately for the current slot. **F9** reloads it without quitting, even if the game has made a newer recovery save. |
| **Travel Stride** | **Off by default.** Turn it on in **Options > Video** and restart. By default, after 12 seconds out of combat you move 25% faster on the ground, and sword dashes and the Strange Mushroom both recharge twice as fast. They share the same recharge setting in [features.ini](features.ini). |

### Reading the numbers (Examples)

- **Primary Attack `15 (+20%) = 18`**: the weapon's level adds 20% to its base Attack. This isn't a damage prediction for a particular enemy.
- **Heals: `20 (+4)`**: 20 base HP plus 4 from your healing bonus, capped at your missing HP.
- **Return `5 s`**: the throwable is ready again in five seconds.

## Changing settings

Open **Options > Video** and scroll to **BBM Settings**.

Highlight a setting to see a preview or a short description.

## Quick Save / Load

> [!WARNING]
> Quick Save / Load uses the game’s suspend-save system. It restores progress, not the exact moment you pressed F5, and OH BOY CAN IT FAIL. Do not rely on quicksaves alone: keep saving at Crystal Monuments as often as you see fit.

Save at a **Crystal Monument** at least once in the current save slot. Then use these keys during gameplay:

| Key | Action |
| --- | --- |
| **F5** | Save your HP, inventory and recorded world changes. Wait for **Quick saved** before moving on. A later autosave won't replace this quicksave. |
| **F9** | Return to your last successful F5, discarding progress made since. Use it during gameplay on the same persistent map, not from the title or death screen. |

**Where you return:** F9 reopens the map at the last spot the game considered safe to stand when you pressed F5, with the area data for that spot. Save during a jump and you'll return to the ground, not to midair. Enemies and moving platforms can reset, and projectiles in flight aren't restored.

### If saving or loading is blocked

Check the on-screen message first. Close the pause menu or let the current cutscene, pickup, teleport or save finish before trying again. A refused F5 leaves your previous quicksave intact.

**No-save zone:** Solid ground isn't always enough. Siraatsu Castle has several invisible no-save zones, some covering long stretches of the castle. Leave the zone and press F5 again; the refused save isn't queued.

**Still blocked after leaving?** Another restriction may be active, or the game may have failed to release the save lock. Save at a Crystal Monument before restarting. If you report the problem, copy `ue4ss\UE4SS.log` **before you restart**: its `F5 blocked:` line records your position, the game's block counter and how many no-save zones still overlap you.

### If you delete a character

Quicksaves are separate from the game's monument and recovery saves. Each slot keeps `BBM_Quick_World<N>.sav` and its backup, `BBM_Quick_World<N>.sav.prev`, beside `World<N>.sav`. Before reusing a deleted character's slot, delete **both BBM files** for that slot so the new character doesn't inherit the old quicksave.

## Install or remove

1. Download [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) (`UE4SS_v4.0.0.zip`).
2. Extract `dwmapi.dll` and the `ue4ss` folder into `QueensDomain\Binaries\Win64`, beside `QueensDomain-Win64-Shipping.exe`. If v4.0.0 is already installed, skip this step.
3. Download [BadBadMod.zip from the latest release](https://github.com/BadBadDev/queens-domain-badbad-mod/releases/latest/download/BadBadMod.zip) and extract it into `ue4ss\Mods`.
4. Keep the bundled `BadBadMod\enabled.txt` file, or add `BadBadMod : 1` in `ue4ss\Mods\mods.txt`. Either method enables the mod. Launch the game and look for the settings under **Options > Video**.

To uninstall, delete the `BadBadMod` folder.
