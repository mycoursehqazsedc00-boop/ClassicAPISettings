# ClassicAPI Settings (for ClassicAPI v1.27.2+)

A lightweight, Vanilla-styled companion settings panel, profile & preset manager, custom boss ID registry, and cross-mod overlap detector built for **ClassicAPI v1.27.2+** on World of Warcraft 1.12.1 / Turtle WoW.

> **Version Compatibility:** Targets **ClassicAPI v1.27.2+** (`CLASSIC_API_VERSION >= 12702`). If ClassicAPI is missing or older than `v1.27.2`, the addon prints a login warning recommending an update, keeps all UI entries visible, and tags unsupported settings with `[Req v1.23.9+]` / `[Req v1.24.3+]` / `[Req v1.25.2+]` / `[Req v1.26.2+]` / `[Req v1.27.2+]` (plus tooltip and chat warnings if clicked) instead of hiding or crashing.

## Client DLL Mods

- **ClassicAPI v1.27.2+** *(Required for settings)* — Reads and writes ClassicAPI CVars (`GetCVar`, `GetCVarDefault`, `C_CVar.SetCVar`, `C_CVar.DoesCVarExist`, `C_CVar.GetCVarInfo`, `C_CVar.GetCVarBitfield` / `SetCVarBitfield`), listens to `CVAR_UPDATE` for live UI sync, manages `C_PlayerCache`, `GetMaxAnimFramerate` / `SetMaxAnimFramerate`, `C_VoiceChat` TTS voices/test playback, `C_InstanceEncounter.AddBossCreatureID` / `RemoveBossCreatureID`, `UnitCreatureID`, `GetInstanceInfo`, and launches built-in tools (`C_SettingsUtil.OpenSettingsPanel`, `/profiler`, `/etrace`, `/framestack`, `/tinspect`, `/luaerrors`, `/classicapi`, `/addons`, `/replay`).
- **UnitXP SP3 v95+** *(Optional — detected for overlap checks)* — Reads `UnitXP("version", "tag")` and `UXP_*` CVars (`UXP_FPSCap`, `UXP_BackgroundFPSCap`, `UXP_CameraFollowTarget`, `UXP_CameraHorizontalDisplacement`, `UXP_CameraPitch`, `UXP_CameraOrganicSmooth`, `UXP_ModernNameplateDistance`) to warn on double FPS caps, double Camera Follow Target, ActionCam overlaps, occluded nameplate override, and Scored Tab-Targeting coexistence.
- **Nampower v5.0.3+** *(Optional — detected for status & overlap checks)* — Checks `GetNampowerVersion()` and detects `NP_NameplateDistance` mismatch vs ClassicAPI `nameplateMaxDistance`.
- **SuperWoW** *(Optional — detected for status display)* — Checks `SUPERWOW_VERSION` / `SUPERWOW_STRING` in the Overlaps & Status overview.
- **WeirdUtils** *(Optional — detected for overlap checks)* — Inspects `GetWeirdUtilsVersion()` to detect overlapping modules (`dpslog`, `interact`, `bigcursor`).

Written in strict **Lua 5.0** with zero external library dependencies.

## Features

- **Vanilla 1.12 Interface:** Standard `UI-DialogBox` window titled `ClassicAPI Settings (v1.25.2+)`, bottom bar showing `Target: v1.25.2+ | Installed: <version>`, `UIPanelScrollFrame` with mouse-wheel scrolling, `Escape` key close (`UISpecialFrames`), draggable frame with saved position, and a draggable Vanilla minimap button.
- **Cross-Tab Search & "Modified Only (N)" Filter:** Instantly filter all settings across all 5 tabs by name, CVar, or description with a live match counter, or toggle **Modified Only (N)** to review only CVars changed from their defaults.
- **Visual Dependency Dimming:** Dependent child settings (e.g. `maxFPS` when `useMaxFPS=0`, ActionCam sliders when `CameraKeepCharacterCentered=1`, Soft Target tooltips/sub-options when disabled, Scored Tab-Targeting sub-options when `TargetNearestUseNew=0`, `advancedCombatLogging` when `classicCombatLogging=0`) automatically dim to ~48% opacity and explain why in their hover tooltip (`[INACTIVE] ...`).
- **Safe Editing (`Undo`, `Reset Tab`, Confirmation Popups & `Reload UI!`):**
  - Vanilla `StaticPopup` confirmation dialogs protect **Reset All CVars** and **Profile Delete** against accidental clicks.
  - Bottom bar includes **Reset Tab** (resets only the active tab), **Undo** (10-step session stack for presets, profiles, imports, quick fixes, and resets — also `/capi undo`), and a dynamic orange **`Reload UI!`** button whenever `scriptProfile` is toggled.
- **Exact Numeric Slider Inputs:** Every slider includes an inline EditBox so you can type exact values (e.g. `144` FPS or `600` seconds) and press Enter, in addition to dragging the slider.
- **ClassicAPI Keybind Status Bar:** Displays live bound keys (`GetBindingKey`) for **Focus Target** (`FOCUSTARGET`), **Target Focus** (`TARGETFOCUS`), and **Interact With Target** (`INTERACTTARGET`) with a one-click **Key Bindings** button — plus an overlap warning if Soft Interact is enabled without an Interact keybind.
- **Full ClassicAPI v1.27.2 Configuration Coverage (5 Settings Tabs):**
  - **General:** Focus keybinds bar, `ActionButtonUseKeyDown`, `stopAutoAttackOnTargetChange`, `autoStand`, `autoDismount`, `autoUnshift`, `autoLootDefault`, `spellClampingEnable`, `spellClampingMinRange`, `expandedCursors`, `countdownForCooldowns`, `dontShowEquipmentSetsOnItems`, `breakUpLargeNumbers`, `ShakeStrengthUI`, and `C_PlayerCache` persistent name cache.
  - **Targeting:** Interact keybind bar, all 20 `SoftTarget*` CVars + presets, **Soft Target Auto-Tooltip** (5 CVars: `SoftTargetTooltip*`, `v1.24.3+`), and **Scored Tab-Targeting & Auto-Target** (12 CVars: `TargetNearestUseNew`, `TargetPriority*`, `TargetAutoEnemy`/`Friend`/`Lock`, `TargetEnemyAttacker`, `v1.25.2+`).
  - **Camera:** ActionCam presets (*Off*, *Basic*, *On*, *Full*), all 24 ActionCam CVars (`v1.23.9+`), and **Camera Follow Target & Movement** (10 CVars: `CameraFollowTarget*`, `CameraFollowOnStick`, `CameraFollowYawSpeed`/`Pitch*`/`SnapCharacterAngle`, `v1.25.2+`).
  - **Combat:** Built-in Damage Meter (`damageMeterEnabled`, `damageMeterResetOnNewInstance`), **Combat Log File Presets** (*Off / Standard / Advanced / Adv + Move*), `combatLogRetentionTime`, `classicCombatLogging` (`v1.24.3+`), `advancedCombatLogging`, `advancedCombatLoggingMovement`, plus quick `/combatlog` and `/replay` buttons.
  - **Perf & UI:** Foreground/background/loading FPS limits (`useMaxFPS`, `maxFPS`, `useMaxFPSBk`, `maxFPSBk`, `maxFPSLoading`), `SetMaxAnimFramerate`, `scriptProfile`, `addonPerformanceMsgWarning`, default nameplate appearance (`nameplateUseClassColorForFriendlyPlayerUnitNames`, `nameplateSelectedAlpha`, `nameplateNotSelectedAlpha` incl. `-1`, and **`nameplateOccludedAlphaMult`** `v1.27.2+`), **Nameplate Distance & Stacking (`v1.26.2+`)** (`nameplateMaxDistance`, `nameplateStackingTypes` Enemy/Friendly bitfield toggles, `nameplateOverlapH`, `nameplateOverlapV`), **Engine-Level Nameplate Unit Filters** (13 CVars: `nameplateShowFriendly*`, `nameplateShowEnemy*`, `SoftTargetNameplate*` + *Raid FPS: Hide Minions* preset, `v1.24.3+`), bag sorting (`sortBagsRightToLeft`, `backpackAutosortDisabled`, `bankAutosortDisabled`), `C_AutoComplete` settings, and Text-to-Speech (`ttsVoice`, `ttsSpeed`, `ttsVolume` + **Test Speak** / **Stop Speak**).
- **Custom User Profiles, Auto-Switch by Zone & Export / Import (`Tools` Tab):** Save, load, and delete named profiles in `ClassicAPISettingsDB`, optionally auto-switch profiles when entering **Open World**, **Dungeon (5m)**, **Raid**, or **Battleground** (`PLAYER_ENTERING_WORLD` + `GetInstanceInfo`), or share/backup modified settings via compact `CAS1|...` Export/Import strings.
- **Persistent Custom Boss Creature IDs (`C_InstanceEncounter`, v1.23.9+):** Register custom Turtle WoW boss creature IDs by number or directly from your current target (`Add Current Target` / `/capi addboss`). Saved IDs are automatically re-registered on every `PLAYER_LOGIN` / `/reload` so `boss1..5`, `ENCOUNTER_START/END`, and Damage Meter sessions track them.
- **Cross-Mod Overlap & Conflict Detector (`Overlaps` Tab + Inline Badges):**
  - Displays inline `[!]` / `[i]` badges and detailed tooltip explanations next to affected settings.
  - Detects and provides one-click **Quick Fix** actions for 18 checks including missing/outdated ClassicAPI, `classicCombatLogging=0` blocking Advanced/Movement logs, Soft Interact without `INTERACTTARGET` keybind, double `CameraFollowTarget` vs UnitXP SP3 `UXP_CameraFollowTarget`, ActionCam blocked by `CameraKeepCharacterCentered=1`, ActionCam + UnitXP SP3 `UXP_Camera*`, Scored Tab-Targeting + UnitXP SP3, WeirdUtils `dpslog`/`interact`/`bigcursor`, UnitXP SP3 `UXP_FPSCap`/`UXP_BackgroundFPSCap`, `scriptProfile`, `countdownForCooldowns` vs `pfUI`/`OmniCC`/`tullaCC`, damage meters, `_LazyPig`, default nameplate alpha vs `pfUI`, and `!BugGrabber`.
- **Tools & Built-in Presets (`Tools` Tab):** Quick buttons for `/profiler`, `/profiler widget`, `/etrace`, `/framestack`, `/tinspect`, `/luaerrors`, `/classicapi`, `/addons` (`v1.23.9+`), `/replay`, ClassicAPI's built-in Options panel, `ReloadUI()`, built-in presets (*Recommended QoL*, *Raid Performance*, *Combat Log & Replay*), and *Reset All ClassicAPI CVars to Default*.

## Slash Commands

- `/capi` (or `/capisettings`, `/classicapisettings`) — Toggle the settings window.
- `/capi targeting` (or `/capi soft`) — Open directly on the Targeting (Soft Target & Tab-Targeting) tab.
- `/capi camera` — Open directly on the Camera (ActionCam & Follow) tab.
- `/capi overlaps` — Open directly on the Overlaps & Status tab.
- `/capi tools` (or `/capi profiles`) — Open directly on the Tools, Profiles & Custom Boss IDs tab.
- `/capi export` / `/capi import` — Open the `CAS1|...` Export or Import popup directly.
- `/capi addboss` — Register your current NPC target's Creature ID as a persistent custom boss (`v1.23.9+`).
- `/capi undo` — Revert the last bulk change (preset, profile load, import, quick fix, or reset).
- `/capi status` — Print target vs installed ClassicAPI version, other DLL mods (incl. UnitXP SP3 tag), and overlap counts to chat.
- `/capi scan` — Print all detected overlaps/warnings to chat.
- `/capi minimap` — Toggle the minimap button.
- `/capi resetpos` — Reset the window position to screen center.
- `/capi trace` — Toggle debug trace logging for `CVAR_UPDATE` and lifecycle events.
