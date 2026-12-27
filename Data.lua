-- ClassicAPISettings: CVar Definitions, API Settings, and Built-in Presets
-- All CVars and APIs verified against ClassicAPI v1.23.1 documentation.
-- Strict Lua 5.0 compatible.

ClassicAPISettings = ClassicAPISettings or {}
local CAS = ClassicAPISettings

local SOFT_MODE_OPTIONS = {
    { value = "0", label = "Off (0)" },
    { value = "2", label = "Key + Mouse (2)" },
    { value = "3", label = "Always (3)" },
}

local SOFT_ARC_OPTIONS = {
    { value = "0", label = "Ahead (0)" },
    { value = "1", label = "30 deg (1)" },
    { value = "2", label = "Any Dir (2)" },
}

local SOFT_FORCE_OPTIONS = {
    { value = "0", label = "Keep (0)" },
    { value = "1", label = "Enemy (1)" },
    { value = "2", label = "Friend (2)" },
}

-- Tab definitions: each setting item has:
--   kind: "header" | "bool" | "slider" | "cycle" | "api_bool" | "api_slider" | "tts_voice" | "actions"
--   key:  CVar name or unique API key
--   label, desc
CAS.Tabs = {
    {
        id = "general",
        title = "General",
        items = {
            {
                kind = "bindings_bar",
                label = "Focus Keybinds",
                bindings = {
                    { action = "FOCUSTARGET", label = "Focus Target" },
                    { action = "TARGETFOCUS", label = "Target Focus" },
                },
            },
            { kind = "header", label = "Gameplay & Input" },
            {
                kind = "bool",
                key = "ActionButtonUseKeyDown",
                label = "Action Button Use Key Down",
                desc = "Trigger action-bar key bindings on key press (1) instead of key release (0).",
            },
            {
                kind = "bool",
                key = "stopAutoAttackOnTargetChange",
                label = "Stop Auto-Attack on Target Change",
                desc = "Stop melee auto-attack, Auto Shot, and wand shots when switching targets.",
            },
            {
                kind = "bool",
                key = "autoStand",
                label = "Auto Stand",
                desc = "Automatically stand up when casting, looting, or opening the flight map while seated.",
            },
            {
                kind = "bool",
                key = "autoDismount",
                label = "Auto Dismount",
                desc = "Automatically dismount when casting, attacking, looting, or interacting while mounted.",
            },
            {
                kind = "bool",
                key = "autoUnshift",
                label = "Auto Unshift (Druid / Ghost Wolf)",
                desc = "Automatically leave shapeshift form when casting an incompatible spell, using items, or talking to NPCs.",
            },
            {
                kind = "bool",
                key = "autoLootDefault",
                label = "Auto-Loot by Default",
                desc = "Automatically loot all items & money without holding Shift (hold Shift to open loot window instead). Note: overridden if an addon calls SuperWoW SetAutoloot(val).",
            },
            {
                kind = "bool",
                key = "spellClampingEnable",
                label = "Clamp AoE Reticle Spells to Range",
                desc = "Clamps ground-targeted spells (C_Spell.CastAtCursor/Unit) to valid spell min/max range instead of failing (default 1).",
            },
            {
                kind = "slider",
                key = "spellClampingMinRange",
                dependsOn = { { cvar = "spellClampingEnable", values = { "1" }, reason = "Spell Reticle Clamping is Off" } },
                label = "Spell Clamping Min Range (yds)",
                desc = "Minimum range under which reticle positions are not pushed out (0 = default 1.75 yds).",
                min = 0, max = 15, step = 0.25, fmt = "%.2f",
            },

            { kind = "header", label = "Interface & Visual QoL" },
            {
                kind = "bool",
                key = "expandedCursors",
                label = "Expanded Contextual Cursors",
                desc = "Show contextual cursor icons (anvil, hearthstone, stable, quest !/?, fishing bobber hook).",
            },
            {
                kind = "bool",
                key = "countdownForCooldowns",
                label = "Native Cooldown Countdown Numbers",
                desc = "Draw remaining time numbers natively on Cooldown frames. Disable if pfUI/OmniCC draws numbers.",
            },
            {
                kind = "bool",
                key = "dontShowEquipmentSetsOnItems",
                label = "Hide Equipment Sets on Item Tooltips",
                desc = "Remove the 'Equipment Sets:' line from item tooltips.",
            },
            {
                kind = "bool",
                key = "breakUpLargeNumbers",
                label = "Break Up Large Numbers",
                desc = "Insert thousands separators in BreakUpLargeNumbers formatting.",
            },
            {
                kind = "slider",
                key = "ShakeStrengthUI",
                label = "UI Shake Strength",
                desc = "Scale factor for ScriptAnimationUtil.ShakeFrame (0 disables screen/frame shake).",
                min = 0, max = 2, step = 0.1, fmt = "%.1f",
            },

            { kind = "header", label = "Persistent Player Cache" },
            {
                kind = "api_bool",
                key = "C_PlayerCache",
                label = "Enable Persistent Player Name Cache",
                desc = "Saves seen player GUID/name/class/race records to WTF\\ClassicAPI\\NameCache-*.txt across sessions.",
                get = function()
                    if C_PlayerCache and type(C_PlayerCache.IsEnabled) == "function" then
                        local ok, v = pcall(C_PlayerCache.IsEnabled)
                        return ok and (v and true or false) or false
                    end
                    return false
                end,
                set = function(val)
                    if C_PlayerCache and type(C_PlayerCache.SetEnabled) == "function" then
                        pcall(C_PlayerCache.SetEnabled, val and true or false)
                    end
                end,
                default = false,
            },
        },
    },
    {
        id = "softtarget",
        title = "Targeting",
        items = {
            {
                kind = "bindings_bar",
                label = "Interact Keybind",
                bindings = {
                    { action = "INTERACTTARGET", label = "Interact With Target" },
                },
            },
            {
                kind = "actions",
                label = "Quick Presets",
                buttons = {
                    {
                        label = "All Off",
                        tip = "Disable Soft Interact, Soft Enemy, and Soft Friend.",
                        func = function()
                            CAS.SafeSetCVar("SoftTargetInteract", "0")
                            CAS.SafeSetCVar("SoftTargetEnemy", "0")
                            CAS.SafeSetCVar("SoftTargetFriend", "0")
                        end,
                    },
                    {
                        label = "Interact Only",
                        tip = "Enable Soft Interact (Always, 10 yds, with icon). Disable Soft Enemy & Friend.",
                        func = function()
                            CAS.SafeSetCVar("SoftTargetInteract", "3")
                            CAS.SafeSetCVar("SoftTargetInteractArc", "0")
                            CAS.SafeSetCVar("SoftTargetInteractRange", "10")
                            CAS.SafeSetCVar("SoftTargetIconInteract", "1")
                            CAS.SafeSetCVar("SoftTargetEnemy", "0")
                            CAS.SafeSetCVar("SoftTargetFriend", "0")
                        end,
                    },
                    {
                        label = "Interact + Enemy",
                        tip = "Enable Soft Interact (Always) and Soft Enemy (Key+Mouse, 45 yds).",
                        func = function()
                            CAS.SafeSetCVar("SoftTargetInteract", "3")
                            CAS.SafeSetCVar("SoftTargetIconInteract", "1")
                            CAS.SafeSetCVar("SoftTargetEnemy", "2")
                            CAS.SafeSetCVar("SoftTargetEnemyRange", "45")
                            CAS.SafeSetCVar("SoftTargetFriend", "0")
                        end,
                    },
                },
            },

            { kind = "header", label = "Soft Interact (NPCs, Corpses, Nodes)" },
            {
                kind = "cycle",
                key = "SoftTargetInteract",
                label = "Soft Interact Mode",
                desc = "Controls softinteract targeting for the Interact Key (0/1=Off, 2=Keyboard+Mouse, 3=Always).",
                options = SOFT_MODE_OPTIONS,
            },
            {
                kind = "cycle",
                key = "SoftTargetInteractArc",
                dependsOn = { { cvar = "SoftTargetInteract", values = { "2", "3" }, reason = "Soft Interact is Off" } },
                label = "Soft Interact Arc",
                desc = "Cone direction for soft-interact detection (0=Ahead, 1=Within 30 deg, 2=Any direction).",
                options = SOFT_ARC_OPTIONS,
            },
            {
                kind = "slider",
                key = "SoftTargetInteractRange",
                dependsOn = { { cvar = "SoftTargetInteract", values = { "2", "3" }, reason = "Soft Interact is Off" } },
                label = "Soft Interact Range (yds)",
                desc = "Maximum distance in yards for soft-interact objects (default 10).",
                min = 5, max = 40, step = 1, fmt = "%d",
            },
            {
                kind = "bool",
                key = "SoftTargetInteractRangeIsHard",
                dependsOn = { { cvar = "SoftTargetInteract", values = { "2", "3" }, reason = "Soft Interact is Off" } },
                label = "Hard Interact Range Limit",
                desc = "Strictly enforce SoftTargetInteractRange instead of picking usable objects beyond it.",
            },
            {
                kind = "bool",
                key = "SoftTargetIconInteract",
                dependsOn = { { cvar = "SoftTargetInteract", values = { "2", "3" }, reason = "Soft Interact is Off" } },
                label = "Show Soft Interact Icon",
                desc = "Display an icon above the active soft-interact object.",
            },

            { kind = "header", label = "Soft Enemy & Soft Friend" },
            {
                kind = "cycle",
                key = "SoftTargetEnemy",
                label = "Soft Enemy Mode",
                desc = "Controls softenemy unit token (0/1=Off, 2=Keyboard+Mouse, 3=Always).",
                options = SOFT_MODE_OPTIONS,
            },
            {
                kind = "cycle",
                key = "SoftTargetEnemyArc",
                dependsOn = { { cvar = "SoftTargetEnemy", values = { "2", "3" }, reason = "Soft Enemy is Off" } },
                label = "Soft Enemy Arc",
                desc = "Cone direction for softenemy detection.",
                options = SOFT_ARC_OPTIONS,
            },
            {
                kind = "slider",
                key = "SoftTargetEnemyRange",
                dependsOn = { { cvar = "SoftTargetEnemy", values = { "2", "3" }, reason = "Soft Enemy is Off" } },
                label = "Soft Enemy Range (yds)",
                desc = "Maximum distance in yards for softenemy (default 45).",
                min = 5, max = 60, step = 1, fmt = "%d",
            },
            {
                kind = "bool",
                key = "SoftTargetIconEnemy",
                dependsOn = { { cvar = "SoftTargetEnemy", values = { "2", "3" }, reason = "Soft Enemy is Off" } },
                label = "Show Soft Enemy Icon",
                desc = "Display an icon over the active softenemy unit.",
            },
            {
                kind = "cycle",
                key = "SoftTargetFriend",
                label = "Soft Friend Mode",
                desc = "Controls softfriend unit token (0/1=Off, 2=Keyboard+Mouse, 3=Always).",
                options = SOFT_MODE_OPTIONS,
            },
            {
                kind = "cycle",
                key = "SoftTargetFriendArc",
                dependsOn = { { cvar = "SoftTargetFriend", values = { "2", "3" }, reason = "Soft Friend is Off" } },
                label = "Soft Friend Arc",
                desc = "Cone direction for softfriend detection.",
                options = SOFT_ARC_OPTIONS,
            },
            {
                kind = "slider",
                key = "SoftTargetFriendRange",
                dependsOn = { { cvar = "SoftTargetFriend", values = { "2", "3" }, reason = "Soft Friend is Off" } },
                label = "Soft Friend Range (yds)",
                desc = "Maximum distance in yards for softfriend (default 45).",
                min = 5, max = 60, step = 1, fmt = "%d",
            },
            {
                kind = "bool",
                key = "SoftTargetIconFriend",
                dependsOn = { { cvar = "SoftTargetFriend", values = { "2", "3" }, reason = "Soft Friend is Off" } },
                label = "Show Soft Friend Icon",
                desc = "Display an icon over the active softfriend unit.",
            },

            { kind = "header", label = "Behavior & Icon Scaling" },
            {
                kind = "bool",
                key = "SoftTargetMatchLocked",
                label = "Match Locked Target",
                desc = "Use your current locked target as the soft unit when it qualifies.",
            },
            {
                kind = "bool",
                key = "SoftTargetWithLocked",
                label = "Keep Soft Target While Locked",
                desc = "Keep softenemy/softfriend active even when you already have a locked target.",
            },
            {
                kind = "cycle",
                key = "SoftTargetForce",
                label = "Loose Target Force Mode",
                desc = "Loose target follows softenemy (1), softfriend (2), or stays unchanged (0).",
                options = SOFT_FORCE_OPTIONS,
            },
            {
                kind = "bool",
                key = "SoftTargetLowPriorityIcons",
                label = "Show Low-Priority Pointer Icons",
                desc = "Also show the standard pointer icon as a soft-target icon.",
            },
            {
                kind = "slider",
                key = "SoftTargetNameplateSize",
                label = "Nameplate Icon Size (px)",
                desc = "Size of soft-target icons anchored to nameplates (default 19).",
                min = 8, max = 48, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "SoftTargetWorldtextSize",
                label = "World Icon Size (px)",
                desc = "Screen pixel size of non-nameplate soft-target icons (default 32).",
                min = 12, max = 64, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "SoftTargetWorldtextNearScale",
                label = "World Icon Near Scale",
                desc = "Scale multiplier at NearDist yards (1.0 keeps constant size).",
                min = 0.5, max = 3.0, step = 0.1, fmt = "%.1f",
            },
            {
                kind = "slider",
                key = "SoftTargetWorldtextNearDist",
                label = "World Icon Near Dist (yds)",
                desc = "Distance where NearScale applies (default 4).",
                min = 1, max = 20, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "SoftTargetWorldtextFarDist",
                label = "World Icon Far Dist (yds)",
                desc = "Distance where icon returns to normal size (default 40).",
                min = 10, max = 80, step = 2, fmt = "%d",
            },

            { kind = "header", label = "Soft Target Auto-Tooltip (v1.24.3+)" },
            {
                kind = "bool",
                key = "SoftTargetTooltipInteract",
                minVersion = 12403, minVersionStr = "v1.24.3",
                dependsOn = { { cvar = "SoftTargetInteract", values = { "2", "3" }, reason = "Soft Interact is Off" } },
                label = "Auto-Tooltip for Soft Interact",
                desc = "Automatically show GameTooltip for the active softinteract object without hovering your mouse over it.",
            },
            {
                kind = "bool",
                key = "SoftTargetTooltipLocked",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Auto-Tooltip for Locked Target",
                desc = "Automatically show GameTooltip for your current locked target without mouseover.",
            },
            {
                kind = "bool",
                key = "SoftTargetTooltipEnemy",
                minVersion = 12403, minVersionStr = "v1.24.3",
                dependsOn = { { cvar = "SoftTargetEnemy", values = { "2", "3" }, reason = "Soft Enemy is Off" } },
                label = "Auto-Tooltip for Soft Enemy",
                desc = "Automatically show GameTooltip for the active softenemy unit without mouseover.",
            },
            {
                kind = "bool",
                key = "SoftTargetTooltipFriend",
                minVersion = 12403, minVersionStr = "v1.24.3",
                dependsOn = { { cvar = "SoftTargetFriend", values = { "2", "3" }, reason = "Soft Friend is Off" } },
                label = "Auto-Tooltip for Soft Friend",
                desc = "Automatically show GameTooltip for the active softfriend unit without mouseover.",
            },
            {
                kind = "slider",
                key = "SoftTargetTooltipDurationMs",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Soft Target Tooltip Duration (ms)",
                desc = "Milliseconds before the auto-tooltip fades out (default 2000; 0 keeps it visible).",
                min = 0, max = 10000, step = 250, fmt = "%dms",
            },

            { kind = "header", label = "Scored Tab-Targeting & Auto-Target (v1.25.2+)" },
            {
                kind = "bool",
                key = "TargetNearestUseNew",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Enable Scored Tab-Targeting (Retail/Era Style)",
                desc = "Upgrades Tab (TargetNearestEnemy/Friend) to use ClassicAPI's scored priority list instead of raw nearest distance.",
            },
            {
                kind = "cycle",
                key = "TargetPriorityCombatLock",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" } },
                label = "Combat Lock Priority",
                desc = "Prioritize enemies in combat while you are attacking (0=Off, 1=In Combat, 2=In Combat & Attacking).",
                options = {
                    { value = "0", label = "Off (0)" },
                    { value = "1", label = "In Combat (1)" },
                    { value = "2", label = "Attacking (2)" },
                },
            },
            {
                kind = "bool",
                key = "TargetPriorityCombatLockContextualRelaxation",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = {
                    { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" },
                    { cvar = "TargetPriorityCombatLock", values = { "1", "2" }, reason = "Combat Lock Priority is Off" },
                },
                label = "Relax Combat Lock When None Ahead",
                desc = "Only prioritize in-combat enemies when at least one is in front of the camera (default 1).",
            },
            {
                kind = "cycle",
                key = "TargetPriorityAllowAnyOnScreen",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" } },
                label = "Allow Any On-Screen Fallback",
                desc = "When current target does not qualify: 0=Strict, 1=Include out-of-combat on screen, 2=Also out-of-range/behind.",
                options = {
                    { value = "0", label = "Strict (0)" },
                    { value = "1", label = "On-Screen (1)" },
                    { value = "2", label = "Any Fallback (2)" },
                },
            },
            {
                kind = "bool",
                key = "TargetPriorityContinueFromManualTarget",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" } },
                label = "Continue Cycle After Manual Click",
                desc = "1 continues Tab cycle after a manually clicked unit; 0 restarts from the highest-priority unit.",
            },
            {
                kind = "slider",
                key = "TargetPriorityAutoTargetIgnoreWindow",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" } },
                label = "Auto-Target Ignore Window (ms)",
                desc = "Milliseconds after an auto-target (e.g. attacker) before it anchors your Tab cycle (default 500).",
                min = 0, max = 3000, step = 100, fmt = "%dms",
            },
            {
                kind = "cycle",
                key = "TargetPriorityPvp",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" } },
                label = "PvP Target Priority",
                desc = "In duels, FFA PvP, or BGs: 0=None, 1=PvP Players & Bosses, 2=All PvP Flagged, 3=PvP Players Only.",
                options = {
                    { value = "0", label = "None (0)" },
                    { value = "1", label = "Players/Boss (1)" },
                    { value = "2", label = "All Flagged (2)" },
                    { value = "3", label = "Players Only (3)" },
                },
            },
            {
                kind = "bool",
                key = "TargetPriorityPvpLock",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = {
                    { cvar = "TargetNearestUseNew", values = { "1" }, reason = "Scored Tab-Targeting is Off" },
                    { cvar = "TargetPriorityPvp", values = { "2" }, reason = "Requires TargetPriorityPvp = 2" },
                },
                label = "PvP Target Lock (When PvP Priority = 2)",
                desc = "When targeting a PvP unit in a duel/BG/FFA, restrict Tab cycle strictly to PvP units.",
            },
            {
                kind = "bool",
                key = "TargetAutoEnemy",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Auto-Target Soft Enemy on Cast [Char]",
                desc = "Harmful spell landing on softenemy sets it as your loose target (default 1).",
            },
            {
                kind = "bool",
                key = "TargetAutoFriend",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Auto-Target Soft Friend on Cast [Char]",
                desc = "Helpful spell landing on softfriend sets it as your loose target (default 0).",
            },
            {
                kind = "bool",
                key = "TargetEnemyAttacker",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Auto-Target Attacker When Hit [Char]",
                desc = "Automatically target an enemy that hits or casts at you when you have no target (default 1).",
            },
            {
                kind = "bool",
                key = "TargetAutoLock",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Lock Auto-Acquired Targets [Char]",
                desc = "1 locks targets set by the game (attackers/interact); 0 keeps them as loose targets (default 1).",
            },
        },
    },
    {
        id = "camera",
        title = "Camera",
        items = {
            {
                kind = "actions",
                label = "ActionCam Presets",
                minVersion = 12309,
                minVersionStr = "v1.23.9",
                buttons = {
                    {
                        label = "Off",
                        width = 76,
                        minVersion = 12309,
                        minVersionStr = "v1.23.9",
                        tip = "Disable all ActionCam features and restore centered camera.",
                        func = function()
                            CAS.SafeSetCVar("CameraKeepCharacterCentered", "1")
                            CAS.SafeSetCVar("test_cameraDynamicPitch", "0")
                            CAS.SafeSetCVar("test_cameraOverShoulder", "0")
                            CAS.SafeSetCVar("test_cameraTargetFocusEnemyEnable", "0")
                            CAS.SafeSetCVar("test_cameraTargetFocusInteractEnable", "0")
                            CAS.SafeSetCVar("test_cameraHeadMovementStrength", "0")
                        end,
                    },
                    {
                        label = "Basic",
                        width = 76,
                        minVersion = 12309,
                        minVersionStr = "v1.23.9",
                        tip = "Unlock center + Dynamic Pitch only (equivalent to ActionCam basic).",
                        func = function()
                            CAS.SafeSetCVar("CameraKeepCharacterCentered", "0")
                            CAS.SafeSetCVar("test_cameraDynamicPitch", "1")
                            CAS.SafeSetCVar("test_cameraOverShoulder", "0")
                            CAS.SafeSetCVar("test_cameraTargetFocusEnemyEnable", "0")
                            CAS.SafeSetCVar("test_cameraTargetFocusInteractEnable", "0")
                            CAS.SafeSetCVar("test_cameraHeadMovementStrength", "0")
                        end,
                    },
                    {
                        label = "On",
                        width = 76,
                        minVersion = 12309,
                        minVersionStr = "v1.23.9",
                        tip = "Dynamic Pitch + Over-the-Shoulder + Interact Focus + Head Movement (ActionCam on).",
                        func = function()
                            CAS.SafeSetCVar("CameraKeepCharacterCentered", "0")
                            CAS.SafeSetCVar("test_cameraDynamicPitch", "1")
                            CAS.SafeSetCVar("test_cameraOverShoulder", "1")
                            CAS.SafeSetCVar("test_cameraTargetFocusEnemyEnable", "0")
                            CAS.SafeSetCVar("test_cameraTargetFocusInteractEnable", "1")
                            CAS.SafeSetCVar("test_cameraHeadMovementStrength", "1")
                        end,
                    },
                    {
                        label = "Full",
                        width = 76,
                        minVersion = 12309,
                        minVersionStr = "v1.23.9",
                        tip = "Enable all ActionCam features including Enemy Target Focus (ActionCam full).",
                        func = function()
                            CAS.SafeSetCVar("CameraKeepCharacterCentered", "0")
                            CAS.SafeSetCVar("test_cameraDynamicPitch", "1")
                            CAS.SafeSetCVar("test_cameraOverShoulder", "1")
                            CAS.SafeSetCVar("test_cameraTargetFocusEnemyEnable", "1")
                            CAS.SafeSetCVar("test_cameraTargetFocusInteractEnable", "1")
                            CAS.SafeSetCVar("test_cameraHeadMovementStrength", "1")
                        end,
                    },
                },
            },

            { kind = "header", label = "ActionCam Master Switches (Requires v1.23.9+)" },
            {
                kind = "bool",
                key = "CameraKeepCharacterCentered",
                minVersion = 12309, minVersionStr = "v1.23.9",
                label = "Keep Character Centered (Blocks Most ActionCam)",
                desc = "Default 1. Must be set to 0 for Over-the-Shoulder, Dynamic Pitch, Head Movement, and Enemy Focus to operate.",
            },
            {
                kind = "bool",
                key = "CameraReduceUnexpectedMovement",
                minVersion = 12309, minVersionStr = "v1.23.9",
                label = "Reduce Unexpected Movement (Enables Vertical Smoothing)",
                desc = "Disables Over-the-Shoulder and allows cameraZSmooth vertical smoothing to operate.",
            },

            { kind = "header", label = "Over the Shoulder & Dynamic Pitch" },
            {
                kind = "slider",
                key = "test_cameraOverShoulder",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "CameraReduceUnexpectedMovement", values = { "0" }, reason = "CameraReduceUnexpectedMovement is 1" },
                },
                label = "Over-the-Shoulder Offset (yds)",
                desc = "Horizontal camera offset in yards (positive = right, negative = left, 0 = off).",
                min = -5, max = 5, step = 0.25, fmt = "%.2f",
            },
            {
                kind = "bool",
                key = "test_cameraDynamicPitch",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" } },
                label = "Enable Dynamic Pitch",
                desc = "Tilts camera down up to 5 deg so your character's feet stay in the lower part of the screen.",
            },
            {
                kind = "slider",
                key = "test_cameraDynamicPitchBaseFovPad",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraDynamicPitch", nonZero = true, reason = "Dynamic Pitch is Off" },
                },
                label = "Dynamic Pitch Base FOV Pad",
                desc = "Fraction of screen height that the character's feet stay below (0.0 to 1.0, default 0.4).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "test_cameraDynamicPitchBaseFovPadDownScale",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraDynamicPitch", nonZero = true, reason = "Dynamic Pitch is Off" },
                },
                label = "Dynamic Pitch Look-Down Scale",
                desc = "How much Dynamic Pitch tilts while looking down (0.0 to 1.0, default 0.25).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "test_cameraDynamicPitchSmartPivotCutoffDist",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraDynamicPitch", nonZero = true, reason = "Dynamic Pitch is Off" },
                },
                label = "Smart Pivot Cutoff Distance (yds)",
                desc = "Within this camera distance (0 to 50 yds, default 10), stops cameraPivot while looking up.",
                min = 0, max = 50, step = 1, fmt = "%d",
            },

            { kind = "header", label = "Head Movement" },
            {
                kind = "slider",
                key = "test_cameraHeadMovementStrength",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" } },
                label = "Head Movement Strength",
                desc = "How strongly the camera follows character head bob (0 = off, 0.5 = low, 1 = normal, 2 = heavy).",
                min = 0, max = 2, step = 0.1, fmt = "%.1f",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementStandingStrength",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement Standing Strength",
                desc = "Strength while standing still (0 = only follow while moving/falling, default 0.3).",
                min = 0, max = 1, step = 0.1, fmt = "%.1f",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementMovingStrength",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement Moving Strength",
                desc = "Strength while moving (default 0.5).",
                min = 0, max = 1, step = 0.1, fmt = "%.1f",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementRangeScale",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement Range Scale (yds)",
                desc = "Camera distance for full head movement strength (0 to 50, default 5). Fades to 0 at 3x distance.",
                min = 0, max = 50, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementDeadZone",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement Dead Zone (yds)",
                desc = "How far the head can move before the camera follows (default 0.015).",
                min = 0, max = 1, step = 0.01, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementStandingDampRate",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement Standing Damp Rate",
                desc = "How fast the camera catches up with the head while standing (0.1 to 50, default 10).",
                min = 1, max = 50, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementMovingDampRate",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement Moving Damp Rate",
                desc = "How fast the camera catches up with the head while moving (0.1 to 50, default 10).",
                min = 1, max = 50, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "test_cameraHeadMovementFirstPersonDampRate",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraHeadMovementStrength", nonZero = true, reason = "Head Movement Strength is 0" },
                },
                label = "Head Movement First-Person Damp Rate",
                desc = "How fast the camera catches up with the head in first person (0.1 to 50, default 20).",
                min = 1, max = 50, step = 1, fmt = "%d",
            },

            { kind = "header", label = "Target Focus" },
            {
                kind = "bool",
                key = "test_cameraTargetFocusEnemyEnable",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" } },
                label = "Target Focus: Attackable Enemies",
                desc = "Subtly turns the camera toward your current attackable target (up to 80 yds).",
            },
            {
                kind = "slider",
                key = "test_cameraTargetFocusEnemyStrengthPitch",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraTargetFocusEnemyEnable", values = { "1" }, reason = "Enemy Target Focus is Off" },
                },
                label = "Enemy Focus Pitch Strength",
                desc = "Vertical camera turn fraction toward enemy target (0.0 to 1.0, default 0.4).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "test_cameraTargetFocusEnemyStrengthYaw",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = {
                    { cvar = "CameraKeepCharacterCentered", values = { "0" }, reason = "CameraKeepCharacterCentered is 1" },
                    { cvar = "test_cameraTargetFocusEnemyEnable", values = { "1" }, reason = "Enemy Target Focus is Off" },
                },
                label = "Enemy Focus Yaw Strength",
                desc = "Horizontal camera turn fraction toward enemy target (0.0 to 1.0, default 0.5).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "bool",
                key = "test_cameraTargetFocusInteractEnable",
                minVersion = 12309, minVersionStr = "v1.23.9",
                label = "Target Focus: NPCs & Objects",
                desc = "Turns the camera toward NPCs/objects when their quest, vendor, or trainer window opens.",
            },
            {
                kind = "slider",
                key = "test_cameraTargetFocusInteractStrengthPitch",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "test_cameraTargetFocusInteractEnable", values = { "1" }, reason = "Interact Target Focus is Off" } },
                label = "Interact Focus Pitch Strength",
                desc = "Vertical camera turn fraction toward interacted NPC/object (0.0 to 1.0, default 0.75).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "test_cameraTargetFocusInteractStrengthYaw",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "test_cameraTargetFocusInteractEnable", values = { "1" }, reason = "Interact Target Focus is Off" } },
                label = "Interact Focus Yaw Strength",
                desc = "Horizontal camera turn fraction toward interacted NPC/object (0.0 to 1.0, default 1.0).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },

            { kind = "header", label = "Vertical Smoothing & Indirect Visibility" },
            {
                kind = "cycle",
                key = "cameraZSmooth",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "CameraReduceUnexpectedMovement", values = { "1" }, reason = "Reduce Unexpected Movement is Off" } },
                label = "Vertical Smoothing (cameraZSmooth)",
                desc = "Requires Reduce Unexpected Movement=1. Smooths vertical camera motion (0=Off, 1=Moving, 2=Always).",
                options = {
                    { value = "0", label = "Off (0)" },
                    { value = "1", label = "Moving (1)" },
                    { value = "2", label = "Always (2)" },
                },
            },
            {
                kind = "bool",
                key = "cameraIndirectVisibility",
                minVersion = 12309, minVersionStr = "v1.23.9",
                label = "Indirect Visibility (Avoid Obstacles)",
                desc = "Looks around intervening walls/pillars for a clear view before zooming the camera in.",
            },
            {
                kind = "slider",
                key = "cameraIndirectOffset",
                minVersion = 12309, minVersionStr = "v1.23.9",
                dependsOn = { { cvar = "cameraIndirectVisibility", values = { "1" }, reason = "Indirect Visibility is Off" } },
                label = "Indirect Visibility Offset (yds)",
                desc = "How far to the sides and above the character the camera checks for a clear view (default 6).",
                min = 1, max = 15, step = 0.5, fmt = "%.1f",
            },

            { kind = "header", label = "Camera Follow Target & Movement (v1.25.2+)" },
            {
                kind = "bool",
                key = "CameraFollowTarget",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Target",
                desc = "Automatically rotates the camera toward your current target (watch for overlap with UnitXP SP3 UXP_CameraFollowTarget).",
            },
            {
                kind = "bool",
                key = "CameraFollowTargetCombat",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "CameraFollowTarget", values = { "1" }, reason = "Camera Follow Target is Off" } },
                label = "Follow Target Only in Combat",
                desc = "Only rotate the camera toward your target while in combat (default 1).",
            },
            {
                kind = "bool",
                key = "CameraFollowTargetPvp",
                minVersion = 12502, minVersionStr = "v1.25.2",
                dependsOn = { { cvar = "CameraFollowTarget", values = { "1" }, reason = "Camera Follow Target is Off" } },
                label = "Follow Target in PvP",
                desc = "Allow Camera Follow Target during duels, battlegrounds, and PvP combat (default 0).",
            },
            {
                kind = "bool",
                key = "CameraFollowOnStick",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Movement Direction",
                desc = "Smoothly rotates the camera behind your movement direction.",
            },
            {
                kind = "slider",
                key = "CameraFollowYawSpeed",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Yaw Speed",
                desc = "Horizontal turn speed for Camera Follow (0 disables side turn, default 1.0).",
                min = 0, max = 5, step = 0.1, fmt = "%.1f",
            },
            {
                kind = "slider",
                key = "CameraFollowPitchSpeed",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Pitch Speed",
                desc = "Vertical tilt speed for Camera Follow (0 disables pitch tilt, default 1.0).",
                min = 0, max = 5, step = 0.1, fmt = "%.1f",
            },
            {
                kind = "slider",
                key = "CameraFollowPitchStrength",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Pitch Strength",
                desc = "How strongly terrain slope affects pitch tilt (0.0 to 1.0, default 0.7).",
                min = 0, max = 1, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "CameraFollowPitchOffset",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Pitch Offset (deg)",
                desc = "Target downward angle in degrees that the camera tilts toward (default 15).",
                min = -30, max = 45, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "CameraFollowPitchDeadZone",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Camera Follow Pitch Dead Zone (deg)",
                desc = "Degrees from goal angle before the camera starts tilting (default 5).",
                min = 0, max = 30, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "CameraFollowSnapCharacterAngle",
                minVersion = 12502, minVersionStr = "v1.25.2",
                label = "Snap Character Angle (deg)",
                desc = "Turns character toward camera when moving beyond this angle difference (0 disables, default 45).",
                min = 0, max = 180, step = 5, fmt = "%d",
            },
        },
    },
    {
        id = "combat",
        title = "Combat",
        items = {
            { kind = "header", label = "Built-in Damage Meter" },
            {
                kind = "bool",
                key = "damageMeterEnabled",
                label = "Enable Built-in Damage Meter [Char]",
                desc = "Enable ClassicAPI's backported retail Damage Meter. When 0, counts nothing and does not load.",
            },
            {
                kind = "bool",
                key = "damageMeterResetOnNewInstance",
                dependsOn = { { cvar = "damageMeterEnabled", values = { "1" }, reason = "Built-in Damage Meter is Off" } },
                label = "Auto-Reset Damage Meter on New Instance [Char]",
                desc = "Automatically clear Damage Meter sessions each time you enter a different instance.",
            },

            { kind = "header", label = "Combat Log & 3D Encounter Replay" },
            {
                kind = "actions",
                label = "Combat Log Presets",
                buttons = {
                    {
                        label = "Off",
                        width = 62,
                        minVersion = 12403, minVersionStr = "v1.24.3",
                        tip = "classicCombatLogging=0, advanced=0, movement=0 (only stock WoWCombatLog.txt).",
                        func = function()
                            CAS.SafeSetCVar("classicCombatLogging", "0")
                            CAS.SafeSetCVar("advancedCombatLogging", "0")
                            CAS.SafeSetCVar("advancedCombatLoggingMovement", "0")
                        end,
                    },
                    {
                        label = "Standard",
                        width = 76,
                        minVersion = 12403, minVersionStr = "v1.24.3",
                        tip = "classicCombatLogging=1, advanced=0, movement=0 (Classic Era format).",
                        func = function()
                            CAS.SafeSetCVar("classicCombatLogging", "1")
                            CAS.SafeSetCVar("advancedCombatLogging", "0")
                            CAS.SafeSetCVar("advancedCombatLoggingMovement", "0")
                        end,
                    },
                    {
                        label = "Advanced",
                        width = 80,
                        minVersion = 12403, minVersionStr = "v1.24.3",
                        tip = "classicCombatLogging=1, advanced=1, movement=0 (includes unit stats & positions).",
                        func = function()
                            CAS.SafeSetCVar("classicCombatLogging", "1")
                            CAS.SafeSetCVar("advancedCombatLogging", "1")
                            CAS.SafeSetCVar("advancedCombatLoggingMovement", "0")
                        end,
                    },
                    {
                        label = "Adv + Move",
                        width = 88,
                        minVersion = 12403, minVersionStr = "v1.24.3",
                        tip = "classicCombatLogging=1, advanced=1, movement=1 (full 3D /replay recording).",
                        func = function()
                            CAS.SafeSetCVar("classicCombatLogging", "1")
                            CAS.SafeSetCVar("advancedCombatLogging", "1")
                            CAS.SafeSetCVar("advancedCombatLoggingMovement", "1")
                        end,
                    },
                },
            },
            {
                kind = "slider",
                key = "combatLogRetentionTime",
                label = "Combat Log Retention (sec)",
                desc = "Number of seconds the combat log retains entries (default 300).",
                min = 60, max = 1800, step = 30, fmt = "%ds",
            },
            {
                kind = "bool",
                key = "classicCombatLogging",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Classic Era Combat Log File",
                desc = "Writes the timestamped Classic Era format combat log file when /combatlog is active (default 1). Required for Advanced & Movement logs.",
            },
            {
                kind = "bool",
                key = "advancedCombatLogging",
                dependsOn = { { cvar = "classicCombatLogging", values = { "1" }, reason = "Classic Era Combat Log File is Off" } },
                label = "Advanced Combat Logging",
                desc = "Write unit health, power, position, and level into the Classic Era combat log file.",
            },
            {
                kind = "bool",
                key = "advancedCombatLoggingMovement",
                dependsOn = {
                    { cvar = "classicCombatLogging", values = { "1" }, reason = "Classic Era Combat Log File is Off" },
                    { cvar = "advancedCombatLogging", values = { "1" }, reason = "Advanced Combat Logging is Off" },
                },
                label = "Advanced Combat Log Movement File",
                desc = "Write unit movement tracks to a companion file while Classic & Advanced Combat Logging are on. Required for /replay.",
            },
            {
                kind = "actions",
                label = "Combat Log & Replay Actions",
                buttons = {
                    {
                        label = "Toggle /combatlog",
                        tip = "Start or stop writing combat log to disk.",
                        func = function()
                            if type(LoggingCombat) == "function" then
                                local cur = LoggingCombat()
                                LoggingCombat(not cur)
                                CAS.Print("Combat logging: " .. (LoggingCombat() and "|cff00ff00ON|r" or "|cffff5555OFF|r"))
                            else
                                CAS.RunSlash("/combatlog")
                            end
                        end,
                    },
                    {
                        label = "Open /replay",
                        tip = "Open ClassicAPI's 3D Encounter Replay window.",
                        func = function()
                            CAS.RunSlash("/replay")
                        end,
                    },
                },
            },
        },
    },
    {
        id = "perf",
        title = "Perf & UI",
        items = {
            { kind = "header", label = "Frame Rate & Profiling" },
            {
                kind = "bool",
                key = "useMaxFPS",
                label = "Limit Foreground FPS",
                desc = "Cap FPS to maxFPS while WoW is the active window. Watch for overlap with UnitXP SP3 FPScap.",
            },
            {
                kind = "slider",
                key = "maxFPS",
                dependsOn = { { cvar = "useMaxFPS", values = { "1" }, reason = "Limit Foreground FPS is Off" } },
                label = "Foreground Max FPS",
                desc = "Maximum foreground frame rate when Limit Foreground FPS is enabled (default 120).",
                min = 30, max = 300, step = 5, fmt = "%d",
            },
            {
                kind = "bool",
                key = "useMaxFPSBk",
                label = "Limit Background FPS",
                desc = "Cap FPS to maxFPSBk while WoW is in the background.",
            },
            {
                kind = "slider",
                key = "maxFPSBk",
                dependsOn = { { cvar = "useMaxFPSBk", values = { "1" }, reason = "Limit Background FPS is Off" } },
                label = "Background Max FPS",
                desc = "Maximum background frame rate when Limit Background FPS is enabled (default 30).",
                min = 10, max = 120, step = 5, fmt = "%d",
            },
            {
                kind = "slider",
                key = "maxFPSLoading",
                minVersion = 12309, minVersionStr = "v1.23.9",
                label = "Loading Screen Max FPS",
                desc = "Caps loading screen redraws per second (10-100, default 10). Lower values load faster with many addons.",
                min = 10, max = 100, step = 5, fmt = "%d",
            },
            {
                kind = "api_slider",
                key = "MaxAnimFramerate",
                label = "Max Animation Framerate (Session)",
                desc = "Calls SetMaxAnimFramerate(fps). Limits animation updates per second (default 30; 0 pauses until end).",
                min = 0, max = 120, step = 5, fmt = "%d",
                default = 30,
                get = function()
                    if type(GetMaxAnimFramerate) == "function" then
                        local ok, v = pcall(GetMaxAnimFramerate)
                        if ok and type(v) == "number" then return v end
                    end
                    return 30
                end,
                set = function(val)
                    if type(SetMaxAnimFramerate) == "function" then
                        pcall(SetMaxAnimFramerate, val)
                    end
                end,
            },
            {
                kind = "bool",
                key = "scriptProfile",
                label = "Enable Lua CPU Profiling (Requires /reload)",
                desc = "Enables *CPUUsage functions for /profiler. Adds CPU overhead; disable after profiling.",
            },
            {
                kind = "slider",
                key = "addonPerformanceMsgWarning",
                label = "AddOn Performance Warning Threshold (%)",
                desc = "Threshold (% of application performance) to warn when an addon uses excessive CPU (0 = disabled).",
                min = 0, max = 100, step = 5, fmt = "%d%%",
            },

            { kind = "header", label = "Default Nameplate Appearance" },
            {
                kind = "bool",
                key = "nameplateUseClassColorForFriendlyPlayerUnitNames",
                minVersion = 12309, minVersionStr = "v1.23.9",
                label = "Class-Color Friendly Player Nameplate Names",
                desc = "Colors friendly player names on default nameplates by class color.",
            },
            {
                kind = "slider",
                key = "nameplateSelectedAlpha",
                label = "Target Nameplate Alpha",
                desc = "Alpha of the target's default Blizzard nameplate (default 1.0).",
                min = 0.1, max = 1.0, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "nameplateNotSelectedAlpha",
                label = "Non-Target Nameplate Alpha (-1 = Off)",
                desc = "Alpha of non-target default nameplates when you have a target (default 0.5). Set negative (e.g. -1) to disable target dimming so nameplateOccludedAlphaMult applies with a target.",
                min = -1.0, max = 1.0, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "nameplateOccludedAlphaMult",
                minVersion = 12702, minVersionStr = "v1.27.2",
                label = "Occluded (Out-of-LoS) Nameplate Alpha Mult",
                desc = "Multiplies alpha of default nameplates behind walls/obstacles (default 1.0 = no fade, 0.4 = faint, 0 = hidden). Set nameplateNotSelectedAlpha to -1 to also apply while targeting.",
                min = 0.0, max = 1.0, step = 0.05, fmt = "%.2f",
            },

            { kind = "header", label = "Nameplate Distance & Stacking (v1.26.2+)" },
            {
                kind = "slider",
                key = "nameplateMaxDistance",
                minVersion = 12602, minVersionStr = "v1.26.2",
                label = "Nameplate Max Distance (yds)",
                desc = "Farthest distance in yards at which units show nameplates (default 41, engine supports 0-1000). Takes effect immediately.",
                min = 10, max = 120, step = 1, fmt = "%d",
            },
            {
                kind = "api_bool",
                key = "nameplateStackEnemy",
                minVersion = 12602, minVersionStr = "v1.26.2",
                label = "Stack Enemy Nameplates (nameplateStackingTypes)",
                desc = "Smoothly stacks overlapping enemy nameplates vertically instead of pushing them apart in all directions.",
                get = function()
                    if C_CVar and type(C_CVar.GetCVarBitfield) == "function" then
                        local bit = (Enum and Enum.NamePlateStackType and Enum.NamePlateStackType.Enemy) or 1
                        local ok, v = pcall(C_CVar.GetCVarBitfield, "nameplateStackingTypes", bit)
                        return ok and (v and true or false) or false
                    end
                    return false
                end,
                set = function(val)
                    if C_CVar and type(C_CVar.SetCVarBitfield) == "function" then
                        local bit = (Enum and Enum.NamePlateStackType and Enum.NamePlateStackType.Enemy) or 1
                        pcall(C_CVar.SetCVarBitfield, "nameplateStackingTypes", bit, val and true or false)
                    end
                end,
                default = false,
            },
            {
                kind = "api_bool",
                key = "nameplateStackFriendly",
                minVersion = 12602, minVersionStr = "v1.26.2",
                label = "Stack Friendly Nameplates (nameplateStackingTypes)",
                desc = "Smoothly stacks overlapping friendly nameplates vertically instead of pushing them apart.",
                get = function()
                    if C_CVar and type(C_CVar.GetCVarBitfield) == "function" then
                        local bit = (Enum and Enum.NamePlateStackType and Enum.NamePlateStackType.Friendly) or 2
                        local ok, v = pcall(C_CVar.GetCVarBitfield, "nameplateStackingTypes", bit)
                        return ok and (v and true or false) or false
                    end
                    return false
                end,
                set = function(val)
                    if C_CVar and type(C_CVar.SetCVarBitfield) == "function" then
                        local bit = (Enum and Enum.NamePlateStackType and Enum.NamePlateStackType.Friendly) or 2
                        pcall(C_CVar.SetCVarBitfield, "nameplateStackingTypes", bit, val and true or false)
                    end
                end,
                default = false,
            },
            {
                kind = "slider",
                key = "nameplateOverlapH",
                minVersion = 12602, minVersionStr = "v1.26.2",
                label = "Nameplate Horizontal Overlap Scale",
                desc = "Width multiplier for nameplate overlap detection (default 0.8). Smaller lets side-by-side plates sit closer.",
                min = 0.1, max = 2.0, step = 0.05, fmt = "%.2f",
            },
            {
                kind = "slider",
                key = "nameplateOverlapV",
                minVersion = 12602, minVersionStr = "v1.26.2",
                label = "Nameplate Vertical Overlap Scale",
                desc = "Height multiplier for stacked nameplate spacing (default 1.1). Smaller packs stacked plates tighter.",
                min = 0.1, max = 3.0, step = 0.05, fmt = "%.2f",
            },

            { kind = "header", label = "Nameplate Unit Filters (Engine-Level, v1.24.3+)" },
            {
                kind = "actions",
                label = "Filter Presets",
                buttons = {
                    {
                        label = "All Default",
                        width = 110,
                        minVersion = 12403, minVersionStr = "v1.24.3",
                        tip = "Restore all engine-level nameplate unit filters to ClassicAPI defaults.",
                        func = function()
                            CAS.SafeSetCVar("nameplateShowFriendlyPlayers", "1")
                            CAS.SafeSetCVar("nameplateShowFriendlyNpcs", "1")
                            CAS.SafeSetCVar("nameplateShowEnemyMinions", "1")
                            CAS.SafeSetCVar("nameplateShowFriendlyPlayerMinions", "1")
                            CAS.SafeSetCVar("nameplateShowFriendlyPlayerTotems", "0")
                        end,
                    },
                    {
                        label = "Raid FPS (Hide Minions)",
                        width = 165,
                        minVersion = 12403, minVersionStr = "v1.24.3",
                        tip = "Hide enemy & friendly player pets, guardians, and totems at engine level to reduce raid nameplate CPU overhead.",
                        func = function()
                            CAS.SafeSetCVar("nameplateShowEnemyMinions", "0")
                            CAS.SafeSetCVar("nameplateShowFriendlyPlayerMinions", "0")
                        end,
                    },
                },
            },
            {
                kind = "bool",
                key = "nameplateShowFriendlyPlayers",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Show Friendly Player Nameplates",
                desc = "Allow nameplates for friendly players (and their pets/guardians/totems) when friendly plates are enabled.",
            },
            {
                kind = "bool",
                key = "nameplateShowFriendlyNpcs",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Show Friendly NPC Nameplates",
                desc = "Allow nameplates for friendly NPCs when friendly plates are enabled.",
            },
            {
                kind = "bool",
                key = "nameplateShowEnemyMinions",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Show Enemy Minions (Master: Pets/Guardians/Totems)",
                desc = "Master switch that toggles enemy pets, guardians, and totems together.",
            },
            {
                kind = "bool",
                key = "nameplateShowEnemyPets",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "  Show Enemy Player Pets",
                desc = "Show nameplates on enemy player pets (default 1).",
            },
            {
                kind = "bool",
                key = "nameplateShowEnemyGuardians",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "  Show Enemy Player Guardians",
                desc = "Show nameplates on enemy player guardians (default 1).",
            },
            {
                kind = "bool",
                key = "nameplateShowEnemyTotems",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "  Show Enemy Player Totems",
                desc = "Show nameplates on enemy player totems (default 1).",
            },
            {
                kind = "bool",
                key = "nameplateShowFriendlyPlayerMinions",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "Show Friendly Player Minions (Master)",
                desc = "Master switch that toggles friendly player pets, guardians, and totems together.",
            },
            {
                kind = "bool",
                key = "nameplateShowFriendlyPlayerPets",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "  Show Friendly Player Pets",
                desc = "Show nameplates on friendly player pets (default 1).",
            },
            {
                kind = "bool",
                key = "nameplateShowFriendlyPlayerGuardians",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "  Show Friendly Player Guardians",
                desc = "Show nameplates on friendly player guardians (default 1).",
            },
            {
                kind = "bool",
                key = "nameplateShowFriendlyPlayerTotems",
                minVersion = 12403, minVersionStr = "v1.24.3",
                label = "  Show Friendly Player Totems",
                desc = "Show nameplates on friendly player totems (default 0).",
            },
            {
                kind = "bool",
                key = "SoftTargetNameplateEnemy",
                minVersion = 12403, minVersionStr = "v1.24.3",
                dependsOn = { { cvar = "SoftTargetEnemy", values = { "2", "3" }, reason = "Soft Enemy is Off" } },
                label = "Keep Nameplate on Soft Enemy",
                desc = "Keep showing a nameplate for softenemy even when enemy plates are filtered.",
            },
            {
                kind = "bool",
                key = "SoftTargetNameplateFriend",
                minVersion = 12403, minVersionStr = "v1.24.3",
                dependsOn = { { cvar = "SoftTargetFriend", values = { "2", "3" }, reason = "Soft Friend is Off" } },
                label = "Keep Nameplate on Soft Friend",
                desc = "Keep showing a nameplate for softfriend even when its friendly nameplate filter is off.",
            },
            {
                kind = "bool",
                key = "SoftTargetNameplateInteract",
                minVersion = 12403, minVersionStr = "v1.24.3",
                dependsOn = { { cvar = "SoftTargetInteract", values = { "2", "3" }, reason = "Soft Interact is Off" } },
                label = "Keep Nameplate on Soft Interact",
                desc = "Keep showing a nameplate for softinteract even when its friendly nameplate filter is off.",
            },

            { kind = "header", label = "Bag Sorting & Name AutoComplete" },
            {
                kind = "bool",
                key = "sortBagsRightToLeft",
                label = "Sort Bags Right-to-Left",
                desc = "Fill bags starting from the last slot of the last bag during C_Container.SortBags().",
            },
            {
                kind = "bool",
                key = "backpackAutosortDisabled",
                label = "Ignore Backpack on Sort",
                desc = "Keep items in your main backpack untouched when sorting bags.",
            },
            {
                kind = "bool",
                key = "bankAutosortDisabled",
                label = "Ignore Main Bank on Sort",
                desc = "Keep items in the main bank slots untouched when sorting bank bags.",
            },
            {
                kind = "bool",
                key = "autoCompleteResortNamesOnRecency",
                label = "AutoComplete: Sort by Recent Whispers",
                desc = "Place recently whispered players first in C_AutoComplete results (1) instead of alphabetical (0).",
            },
            {
                kind = "bool",
                key = "autoCompleteWhenEditingFromCenter",
                label = "AutoComplete: Match When Editing Mid-Name",
                desc = "Also match text after the cursor when editing inside a player name.",
            },
            {
                kind = "bool",
                key = "autoCompleteUseContext",
                label = "AutoComplete: Respect Context Flags",
                desc = "Apply includeFlags and excludeFlags filters in C_AutoComplete.",
            },

            { kind = "header", label = "Text-to-Speech (TTS)" },
            {
                kind = "tts_voice",
                key = "ttsVoice",
                label = "TTS Voice",
                desc = "Windows SAPI voice index used by C_VoiceChat.SpeakText.",
            },
            {
                kind = "slider",
                key = "ttsSpeed",
                label = "TTS Speech Rate",
                desc = "Speech rate from -10 (slowest) to 10 (fastest), default 0.",
                min = -10, max = 10, step = 1, fmt = "%d",
            },
            {
                kind = "slider",
                key = "ttsVolume",
                label = "TTS Volume",
                desc = "Speech volume from 0 to 100 (default 100).",
                min = 0, max = 100, step = 5, fmt = "%d%%",
            },
            {
                kind = "actions",
                label = "TTS Test",
                buttons = {
                    {
                        label = "Test Speak",
                        tip = "Speak a sample phrase using the selected TTS voice, speed, and volume.",
                        func = function()
                            if C_VoiceChat and type(C_VoiceChat.SpeakText) == "function" then
                                local voiceID = tonumber(CAS.SafeGetCVar("ttsVoice")) or 0
                                local rate = tonumber(CAS.SafeGetCVar("ttsSpeed")) or 0
                                local vol = tonumber(CAS.SafeGetCVar("ttsVolume")) or 100
                                pcall(C_VoiceChat.SpeakText, voiceID, "ClassicAPI Text to Speech test.", 0, rate, vol)
                            else
                                CAS.Print("C_VoiceChat.SpeakText is not available.")
                            end
                        end,
                    },
                    {
                        label = "Stop Speak",
                        tip = "Immediately stop any active or queued TTS playback.",
                        func = function()
                            if C_VoiceChat and type(C_VoiceChat.StopSpeakingText) == "function" then
                                pcall(C_VoiceChat.StopSpeakingText)
                            end
                        end,
                    },
                },
            },
        },
    },
    {
        id = "overlaps",
        title = "Overlaps",
        custom = true,
    },
    {
        id = "tools",
        title = "Tools",
        custom = true,
    },
}

-- Flat list of all ClassicAPI CVars managed by this addon (for Reset All & Profiles)
CAS.ManagedCVars = {}
do
    local t, i
    for t = 1, table.getn(CAS.Tabs) do
        local tab = CAS.Tabs[t]
        if tab.items then
            for i = 1, table.getn(tab.items) do
                local item = tab.items[i]
                if item.kind == "bool" or item.kind == "slider" or item.kind == "cycle" or item.kind == "tts_voice" then
                    table.insert(CAS.ManagedCVars, item.key)
                end
            end
        end
    end
end

-- Built-in presets
CAS.BuiltInPresets = {
    {
        id = "recommended_qol",
        label = "Recommended QoL",
        desc = "Enables Auto Stand/Dismount/Unshift, Expanded Cursors, Soft Interact (Always), and disables CPU profiling.",
        apply = function()
            CAS.SafeSetCVar("autoStand", "1")
            CAS.SafeSetCVar("autoDismount", "1")
            CAS.SafeSetCVar("autoUnshift", "1")
            CAS.SafeSetCVar("expandedCursors", "1")
            CAS.SafeSetCVar("SoftTargetInteract", "3")
            CAS.SafeSetCVar("SoftTargetIconInteract", "1")
            CAS.SafeSetCVar("scriptProfile", "0")
            if C_PlayerCache and type(C_PlayerCache.SetEnabled) == "function" then
                pcall(C_PlayerCache.SetEnabled, true)
            end
        end,
    },
    {
        id = "raid_perf",
        label = "Raid Performance",
        desc = "Disables scriptProfile, built-in Damage Meter, and movement logging for minimal raid CPU overhead.",
        apply = function()
            CAS.SafeSetCVar("scriptProfile", "0")
            CAS.SafeSetCVar("damageMeterEnabled", "0")
            CAS.SafeSetCVar("advancedCombatLoggingMovement", "0")
            CAS.SafeSetCVar("SoftTargetEnemy", "0")
            CAS.SafeSetCVar("SoftTargetFriend", "0")
        end,
    },
    {
        id = "combat_replay",
        label = "Combat Log & Replay",
        desc = "Enables Advanced Combat Logging + Movement file and raises retention time to 600s for /replay.",
        apply = function()
            CAS.SafeSetCVar("classicCombatLogging", "1")
            CAS.SafeSetCVar("advancedCombatLogging", "1")
            CAS.SafeSetCVar("advancedCombatLoggingMovement", "1")
            CAS.SafeSetCVar("combatLogRetentionTime", "600")
        end,
    },
}

function CAS.ResetTabToDefault(tabId)
    local count = 0
    local t, i
    for t = 1, table.getn(CAS.Tabs) do
        local tab = CAS.Tabs[t]
        if tab.id == tabId and tab.items then
            for i = 1, table.getn(tab.items) do
                local item = tab.items[i]
                if item.kind == "api_bool" or item.kind == "api_slider" then
                    if item.get() ~= item.default then
                        item.set(item.default)
                        count = count + 1
                    end
                elseif item.kind == "bool" or item.kind == "slider" or item.kind == "cycle" or item.kind == "tts_voice" then
                    local def = CAS.SafeGetCVarDefault(item.key)
                    if def ~= nil then
                        local cur = CAS.SafeGetCVar(item.key)
                        if cur ~= def then
                            if CAS.SafeSetCVar(item.key, def) then
                                count = count + 1
                            end
                        end
                    end
                end
            end
            break
        end
    end
    return count
end

function CAS.ResetAllCVarsToDefault()
    local count = 0
    local i
    for i = 1, table.getn(CAS.ManagedCVars) do
        local key = CAS.ManagedCVars[i]
        local def = CAS.SafeGetCVarDefault(key)
        if def ~= nil then
            local cur = CAS.SafeGetCVar(key)
            if cur ~= def then
                if CAS.SafeSetCVar(key, def) then
                    count = count + 1
                end
            end
        end
    end
    return count
end
