-- ClassicAPISettings: Cross-Mod Detection & Overlap/Conflict Analyzer
-- Strict Lua 5.0 compatible.

ClassicAPISettings = ClassicAPISettings or {}
local CAS = ClassicAPISettings

CAS.TARGET_CLASSICAPI_VERSION = 12702
CAS.TARGET_CLASSICAPI_STRING = "v1.27.2"

CAS.Mods = {
    classicapi = false,
    classicapiVersion = nil,
    classicapiVersionNum = 0,
    classicapiOutdated = false,
    nampower = false,
    nampowerVersion = nil,
    unitxp = false,
    unitxpVersion = nil,
    superwow = false,
    superwowVersion = nil,
    weirdutils = false,
    weirdutilsModules = {},
}

CAS.Overlaps = {}
CAS.OverlapsByKey = {}

function CAS.FormatClassicAPIVersion(ver)
    if type(ver) ~= "number" then
        return tostring(ver or "unknown")
    end
    if ver >= 99999999 then
        return "dev"
    end
    local major = math.floor(ver / 10000)
    local minor = math.floor(math.mod(ver, 10000) / 100)
    local patch = math.mod(ver, 100)
    return string.format("v%d.%d.%d", major, minor, patch)
end

function CAS.SafeGetCVar(name)
    if not name or not GetCVar then return nil end
    local ok, val = pcall(GetCVar, name)
    if ok then return val end
    return nil
end

function CAS.SafeGetCVarDefault(name)
    if not name or not GetCVarDefault then return nil end
    local ok, val = pcall(GetCVarDefault, name)
    if ok then return val end
    return nil
end

function CAS.SafeSetCVar(name, val)
    if not name then return false end
    local strVal = tostring(val)
    if C_CVar and type(C_CVar.SetCVar) == "function" then
        local ok, res = pcall(C_CVar.SetCVar, name, strVal)
        return ok and (res ~= false)
    elseif SetCVar then
        local ok = pcall(SetCVar, name, strVal)
        return ok
    end
    return false
end

function CAS.IsAddonActive(addonName)
    if not addonName then return false end
    if type(IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(IsAddOnLoaded, addonName)
        if ok and loaded then return true end
    end
    return false
end

function CAS.DetectMods()
    local m = CAS.Mods

    -- ClassicAPI
    if CLASSIC_API_VERSION ~= nil then
        m.classicapi = true
        m.classicapiVersionNum = tonumber(CLASSIC_API_VERSION) or 0
        m.classicapiVersion = CAS.FormatClassicAPIVersion(CLASSIC_API_VERSION)
        m.classicapiOutdated = (m.classicapiVersionNum > 0 and m.classicapiVersionNum < CAS.TARGET_CLASSICAPI_VERSION)
    else
        m.classicapi = false
        m.classicapiVersionNum = 0
        m.classicapiVersion = nil
        m.classicapiOutdated = false
    end

    -- Nampower
    if type(GetNampowerVersion) == "function" then
        local ok, maj, min, pat = pcall(GetNampowerVersion)
        m.nampower = true
        if ok and maj then
            m.nampowerVersion = string.format("v%d.%d.%d", maj, min or 0, pat or 0)
        else
            m.nampowerVersion = "detected"
        end
    else
        m.nampower = false
        m.nampowerVersion = nil
    end

    -- UnitXP SP3 (brues-code v94+ exposes UnitXP("version", "tag") -> "v94")
    m.unitxp = (type(UnitXP) == "function") and pcall(UnitXP, "nop", "nop") or false
    m.unitxpVersion = nil
    if m.unitxp then
        local okTag, tag = pcall(UnitXP, "version", "tag")
        if okTag and type(tag) == "string" and tag ~= "" then
            m.unitxpVersion = tag
        else
            m.unitxpVersion = "detected"
        end
    end

    -- SuperWoW
    if SUPERWOW_VERSION ~= nil then
        m.superwow = true
        m.superwowVersion = tostring(SUPERWOW_STRING or SUPERWOW_VERSION)
    else
        m.superwow = false
        m.superwowVersion = nil
    end

    -- WeirdUtils
    m.weirdutilsModules = {}
    if type(GetWeirdUtilsVersion) == "function" then
        m.weirdutils = true
        local ok, mods = pcall(GetWeirdUtilsVersion)
        if ok and type(mods) == "table" then
            for k, v in pairs(mods) do
                m.weirdutilsModules[string.lower(tostring(k))] = tostring(v)
            end
        end
    else
        m.weirdutils = false
    end

    return m
end

local function GetUnitXPFpsCap(cmd)
    if not CAS.Mods.unitxp then return 0 end
    -- UnitXP SP3 v94+ stores settings in UXP_* CVars
    local cvarName = (cmd == "FPScap") and "UXP_FPSCap" or ((cmd == "backgroundFPScap") and "UXP_BackgroundFPSCap" or nil)
    if cvarName then
        local cv = tonumber(CAS.SafeGetCVar(cvarName))
        if cv then
            return cv
        end
    end
    local ok, val = pcall(UnitXP, cmd)
    if ok and type(val) == "number" then
        return val
    end
    if type(UnitXP_SP3_Addon) == "table" and type(UnitXP_SP3_Addon[cmd]) == "number" then
        return UnitXP_SP3_Addon[cmd]
    end
    return 0
end

local function AddOverlap(severity, id, title, detail, keys, fixLabel, fixFunc)
    local entry = {
        severity = severity, -- "HIGH", "WARN", "INFO"
        id = id,
        title = title,
        detail = detail,
        keys = keys or {},
        fixLabel = fixLabel,
        fixFunc = fixFunc,
    }
    table.insert(CAS.Overlaps, entry)
    local i
    for i = 1, table.getn(entry.keys) do
        local key = entry.keys[i]
        if not CAS.OverlapsByKey[key] then
            CAS.OverlapsByKey[key] = {}
        end
        table.insert(CAS.OverlapsByKey[key], entry)
    end
end

function CAS.IsCVarSupported(name)
    if not name then return false end
    if C_CVar and type(C_CVar.DoesCVarExist) == "function" then
        local ok, exists = pcall(C_CVar.DoesCVarExist, name)
        if ok then return exists and true or false end
    end
    return CAS.SafeGetCVar(name) ~= nil
end

function CAS.GetItemSupportStatus(item)
    local m = CAS.Mods
    if not m.classicapi then
        return false, "ClassicAPI.dll is not installed. Install ClassicAPI " .. CAS.TARGET_CLASSICAPI_STRING .. "+."
    end
    if item.minVersion and m.classicapiVersionNum > 0 and m.classicapiVersionNum < item.minVersion then
        local reqStr = item.minVersionStr or CAS.FormatClassicAPIVersion(item.minVersion)
        return false, "Requires ClassicAPI " .. reqStr .. "+ (installed: " .. tostring(m.classicapiVersion) .. "). Update ClassicAPI.dll to use this setting."
    end
    if item.kind == "bool" or item.kind == "slider" or item.kind == "cycle" or item.kind == "tts_voice" then
        if not CAS.IsCVarSupported(item.key) then
            local reqStr = item.minVersionStr or CAS.TARGET_CLASSICAPI_STRING
            return false, "CVar '" .. tostring(item.key) .. "' is not available in your ClassicAPI build (installed: " .. tostring(m.classicapiVersion) .. "). Update to ClassicAPI " .. reqStr .. "+."
        end
    elseif item.kind == "api_bool" then
        if item.key == "C_PlayerCache" and (not C_PlayerCache or type(C_PlayerCache.IsEnabled) ~= "function") then
            return false, "C_PlayerCache API is unavailable in your ClassicAPI build."
        end
        if (item.key == "nameplateStackEnemy" or item.key == "nameplateStackFriendly") then
            if not C_CVar or type(C_CVar.GetCVarBitfield) ~= "function" or not CAS.IsCVarSupported("nameplateStackingTypes") then
                return false, "nameplateStackingTypes bitfield CVar requires ClassicAPI v1.26.2+."
            end
        end
    elseif item.kind == "api_slider" then
        if item.key == "MaxAnimFramerate" and type(SetMaxAnimFramerate) ~= "function" then
            return false, "SetMaxAnimFramerate API is unavailable in your ClassicAPI build."
        end
    end
    return true, nil
end

function CAS.ScanOverlaps()
    CAS.Overlaps = {}
    CAS.OverlapsByKey = {}

    local m = CAS.Mods
    if not m.classicapi then
        AddOverlap(
            "HIGH",
            "no_classicapi",
            "ClassicAPI.dll not detected (" .. CAS.TARGET_CLASSICAPI_STRING .. "+ required)",
            "ClassicAPI is not loaded. Download ClassicAPI " .. CAS.TARGET_CLASSICAPI_STRING .. "+, add ClassicAPI.dll to dlls.txt, and launch via VanillaFixes.exe.",
            {}
        )
        return CAS.Overlaps
    end

    if m.classicapiOutdated then
        AddOverlap(
            "WARN",
            "classicapi_outdated",
            "Outdated ClassicAPI detected (" .. tostring(m.classicapiVersion) .. " < " .. CAS.TARGET_CLASSICAPI_STRING .. ")",
            "This addon targets ClassicAPI " .. CAS.TARGET_CLASSICAPI_STRING .. "+. Newer APIs (ActionCam, zero-alloc buffers, solo SetRaidTarget, EditBox:SetReadOnly, C_QuestLog.GetQuestDialogInfo) require updating ClassicAPI.dll.",
            {}
        )
    end

    -- 1. WeirdUtils dpslog vs ClassicAPI CLEU / GetSpellInfo
    if m.weirdutils and m.weirdutilsModules["dpslog"] then
        AddOverlap(
            "HIGH",
            "weirdutils_dpslog",
            "WeirdUtils 'dpslog' overlaps ClassicAPI Combat Log",
            "Both ClassicAPI and WeirdUtils dpslog provide COMBAT_LOG_EVENT_UNFILTERED, CombatLogGetCurrentEventInfo, GetSpellInfo, and UnitCastingInfo. Disable dpslog.dll to avoid duplicate/conflicting hooks.",
            { "advancedCombatLogging", "combatLogRetentionTime", "damageMeterEnabled" }
        )
    end

    -- 2. Foreground FPS Cap: ClassicAPI useMaxFPS vs UnitXP SP3 FPScap
    local useMaxFPS = CAS.SafeGetCVar("useMaxFPS")
    if m.unitxp and useMaxFPS == "1" then
        local xpFps = GetUnitXPFpsCap("FPScap")
        if xpFps and xpFps > 0 then
            AddOverlap(
                "HIGH",
                "fps_cap_unitxp",
                "Double Foreground FPS Cap (ClassicAPI + UnitXP SP3)",
                string.format("ClassicAPI useMaxFPS=1 (%s FPS) and UnitXP SP3 FPScap=%d are both active. Keep only one FPS limiter enabled to prevent frame pacing jitter.", tostring(CAS.SafeGetCVar("maxFPS") or "120"), xpFps),
                { "useMaxFPS", "maxFPS" },
                "Disable ClassicAPI Cap",
                function()
                    CAS.SafeSetCVar("useMaxFPS", "0")
                end
            )
        end
    end

    -- 3. Background FPS Cap: ClassicAPI useMaxFPSBk vs UnitXP SP3 backgroundFPScap
    local useMaxFPSBk = CAS.SafeGetCVar("useMaxFPSBk")
    if m.unitxp and useMaxFPSBk == "1" then
        local xpBkFps = GetUnitXPFpsCap("backgroundFPScap")
        if xpBkFps and xpBkFps > 0 then
            AddOverlap(
                "WARN",
                "bg_fps_cap_unitxp",
                "Double Background FPS Cap (ClassicAPI + UnitXP SP3)",
                string.format("ClassicAPI useMaxFPSBk=1 (%s FPS) and UnitXP SP3 backgroundFPScap=%d are both active. Disable one of them.", tostring(CAS.SafeGetCVar("maxFPSBk") or "30"), xpBkFps),
                { "useMaxFPSBk", "maxFPSBk" },
                "Disable ClassicAPI BG Cap",
                function()
                    CAS.SafeSetCVar("useMaxFPSBk", "0")
                end
            )
        end
    end

    -- 4a. Advanced / Movement Combat Logging enabled while classicCombatLogging=0 (v1.24.3+)
    local classicLog = CAS.SafeGetCVar("classicCombatLogging")
    if classicLog == "0" and (CAS.SafeGetCVar("advancedCombatLogging") == "1" or CAS.SafeGetCVar("advancedCombatLoggingMovement") == "1") then
        AddOverlap(
            "WARN",
            "acl_classiclog_off",
            "Advanced/Movement Combat Log blocked by classicCombatLogging=0",
            "classicCombatLogging is 0, so the Classic Era combat log file and movement log are not written even though advanced/movement logging is enabled.",
            { "classicCombatLogging", "advancedCombatLogging", "advancedCombatLoggingMovement" },
            "Enable classicCombatLogging",
            function()
                CAS.SafeSetCVar("classicCombatLogging", "1")
            end
        )
    end

    -- 4b. Advanced Combat Logging Movement enabled without Advanced Combat Logging
    if CAS.SafeGetCVar("advancedCombatLoggingMovement") == "1" and CAS.SafeGetCVar("advancedCombatLogging") ~= "1" then
        AddOverlap(
            "WARN",
            "acl_movement_no_acl",
            "Movement Log enabled without Advanced Combat Logging",
            "advancedCombatLoggingMovement only writes movement data for /replay while advancedCombatLogging is also enabled.",
            { "advancedCombatLogging", "advancedCombatLoggingMovement" },
            "Enable Advanced Log",
            function()
                CAS.SafeSetCVar("advancedCombatLogging", "1")
            end
        )
    end

    -- 5. CPU Profiling active during normal play
    if CAS.SafeGetCVar("scriptProfile") == "1" then
        AddOverlap(
            "WARN",
            "script_profile_on",
            "CPU Profiling (scriptProfile) is enabled",
            "scriptProfile=1 adds measurable CPU overhead on every Lua call and event. Turn it off and /reload after finishing /profiler checks.",
            { "scriptProfile" },
            "Disable scriptProfile",
            function()
                CAS.SafeSetCVar("scriptProfile", "0")
            end
        )
    end

    -- 6. Cooldown countdown numbers vs pfUI / OmniCC / tullaCC
    if CAS.SafeGetCVar("countdownForCooldowns") == "1" then
        local cdAddons = {}
        if CAS.IsAddonActive("pfUI") then table.insert(cdAddons, "pfUI") end
        if CAS.IsAddonActive("OmniCC") then table.insert(cdAddons, "OmniCC") end
        if CAS.IsAddonActive("tullaCC") then table.insert(cdAddons, "tullaCC") end
        if table.getn(cdAddons) > 0 then
            AddOverlap(
                "WARN",
                "cooldown_numbers_overlap",
                "Cooldown Numbers overlap (" .. table.concat(cdAddons, ", ") .. ")",
                "countdownForCooldowns=1 draws native cooldown text on Cooldown frames, which may draw double numbers alongside " .. table.concat(cdAddons, ", ") .. ".",
                { "countdownForCooldowns" },
                "Disable Native Numbers",
                function()
                    CAS.SafeSetCVar("countdownForCooldowns", "0")
                end
            )
        end
    end

    -- 7. SoftTargetInteract vs WeirdUtils interact
    local softInteract = CAS.SafeGetCVar("SoftTargetInteract")
    if m.weirdutils and m.weirdutilsModules["interact"] and (softInteract == "2" or softInteract == "3") then
        AddOverlap(
            "INFO",
            "weirdutils_interact",
            "Soft Interact overlaps WeirdUtils 'interact'",
            "ClassicAPI SoftTargetInteract is active while WeirdUtils interact module is loaded. You can rely on ClassicAPI's native Interact Key binding instead.",
            { "SoftTargetInteract" }
        )
    end

    -- 8. Expanded Cursors vs WeirdUtils bigcursor
    if m.weirdutils and m.weirdutilsModules["bigcursor"] and CAS.SafeGetCVar("expandedCursors") == "1" then
        AddOverlap(
            "INFO",
            "weirdutils_bigcursor",
            "Expanded Cursors + WeirdUtils 'bigcursor'",
            "Both ClassicAPI expandedCursors and WeirdUtils bigcursor modify cursor appearance. Verify cursor scaling feels right in-game.",
            { "expandedCursors" }
        )
    end

    -- 9. Built-in Damage Meter vs Third-party Damage Meters
    if CAS.SafeGetCVar("damageMeterEnabled") == "1" then
        local meters = {}
        if CAS.IsAddonActive("GreedMeter") then table.insert(meters, "GreedMeter") end
        if CAS.IsAddonActive("DPSMate") then table.insert(meters, "DPSMate") end
        if CAS.IsAddonActive("ShaguDPS") then table.insert(meters, "ShaguDPS") end
        if CAS.IsAddonActive("Details") then table.insert(meters, "Details") end
        if table.getn(meters) > 0 then
            AddOverlap(
                "INFO",
                "damage_meter_overlap",
                "Built-in Damage Meter running alongside " .. table.concat(meters, ", "),
                "Running multiple damage meters simultaneously increases raid CPU/memory usage. Disable ClassicAPI damageMeterEnabled if you prefer " .. meters[1] .. ".",
                { "damageMeterEnabled" },
                "Disable Built-in Meter",
                function()
                    CAS.SafeSetCVar("damageMeterEnabled", "0")
                end
            )
        end
    end

    -- 10. autoStand / autoDismount / autoUnshift vs _LazyPig
    if CAS.IsAddonActive("_LazyPig") then
        if CAS.SafeGetCVar("autoDismount") == "1" or CAS.SafeGetCVar("autoStand") == "1" then
            AddOverlap(
                "INFO",
                "lazypig_autodismount",
                "Auto Stand/Dismount also handled by _LazyPig",
                "ClassicAPI native autoStand/autoDismount is enabled while _LazyPig is loaded. ClassicAPI handles this at the engine level, so you can disable the duplicate option in _LazyPig.",
                { "autoStand", "autoDismount", "autoUnshift" }
            )
        end
    end

    -- 11. Default Nameplate Alpha CVars when pfUI is active
    if CAS.IsAddonActive("pfUI") then
        local npSel = CAS.SafeGetCVar("nameplateSelectedAlpha")
        local npNot = CAS.SafeGetCVar("nameplateNotSelectedAlpha")
        local npSelDef = CAS.SafeGetCVarDefault("nameplateSelectedAlpha") or "1"
        local npNotDef = CAS.SafeGetCVarDefault("nameplateNotSelectedAlpha") or "0.5"
        if (npSel and npSel ~= npSelDef) or (npNot and npNot ~= npNotDef) then
            AddOverlap(
                "INFO",
                "pfui_nameplate_alpha",
                "Nameplate Alpha CVars vs pfUI Nameplates",
                "nameplateSelectedAlpha and nameplateNotSelectedAlpha apply to default Blizzard nameplates. If pfUI nameplates are enabled, configure alpha inside pfUI instead.",
                { "nameplateSelectedAlpha", "nameplateNotSelectedAlpha" }
            )
        end
    end

    -- 11b. nameplateMaxDistance (v1.26.2+) vs Nampower NP_NameplateDistance
    local capiNpDist = tonumber(CAS.SafeGetCVar("nameplateMaxDistance"))
    local npNpDist = tonumber(CAS.SafeGetCVar("NP_NameplateDistance"))
    if capiNpDist and npNpDist and math.abs(capiNpDist - npNpDist) > 0.5 then
        AddOverlap(
            "INFO",
            "nameplate_distance_mismatch",
            "Nameplate Distance mismatch (ClassicAPI vs Nampower)",
            string.format("ClassicAPI nameplateMaxDistance=%d differs from Nampower NP_NameplateDistance=%d. Whichever is set last takes effect; ClassicAPI applies on startup.", capiNpDist, npNpDist),
            { "nameplateMaxDistance" },
            "Sync Nampower to ClassicAPI",
            function()
                CAS.SafeSetCVar("NP_NameplateDistance", tostring(capiNpDist))
            end
        )
    end

    -- 11c. nameplateOccludedAlphaMult (v1.27.2+) vs UnitXP SP3 UXP_ModernNameplateDistance
    local npOcc = tonumber(CAS.SafeGetCVar("nameplateOccludedAlphaMult"))
    if m.unitxp and npOcc and npOcc < 1 and CAS.SafeGetCVar("UXP_ModernNameplateDistance") == "1" then
        AddOverlap(
            "WARN",
            "nameplate_occluded_uxp",
            "Occluded Nameplate Alpha overridden by UnitXP SP3",
            "nameplateOccludedAlphaMult (" .. string.format("%.2f", npOcc) .. ") fades out-of-LoS nameplates, but UnitXP SP3 UXP_ModernNameplateDistance=1 hides occluded nameplates completely. Set UXP_ModernNameplateDistance=0 to see them fade instead.",
            { "nameplateOccludedAlphaMult" },
            "Disable UXP Occlusion",
            function()
                CAS.SafeSetCVar("UXP_ModernNameplateDistance", "0")
            end
        )
    end

    -- 12. !BugGrabber active (ClassicAPI error window yields to BugGrabber)
    if CAS.IsAddonActive("!BugGrabber") then
        AddOverlap(
            "INFO",
            "buggrabber_active",
            "!BugGrabber captures Lua errors",
            "ClassicAPI's built-in Lua error popup automatically yields to !BugGrabber/BugSack so errors are not shown twice. Use /bugsack or /luaerrors manually if needed.",
            {}
        )
    end

    -- 13. ActionCam features enabled while CameraKeepCharacterCentered=1
    local acShoulder = tonumber(CAS.SafeGetCVar("test_cameraOverShoulder")) or 0
    local acPitch = tonumber(CAS.SafeGetCVar("test_cameraDynamicPitch")) or 0
    local acHead = tonumber(CAS.SafeGetCVar("test_cameraHeadMovementStrength")) or 0
    local acEnemy = tonumber(CAS.SafeGetCVar("test_cameraTargetFocusEnemyEnable")) or 0
    local anyActionCam = (acShoulder ~= 0) or (acPitch ~= 0) or (acHead ~= 0) or (acEnemy ~= 0)
    if anyActionCam and CAS.SafeGetCVar("CameraKeepCharacterCentered") == "1" then
        AddOverlap(
            "WARN",
            "actioncam_centered_blocked",
            "ActionCam blocked by CameraKeepCharacterCentered=1",
            "Over-the-Shoulder, Dynamic Pitch, Head Movement, and Enemy Focus do not operate while CameraKeepCharacterCentered is 1.",
            { "CameraKeepCharacterCentered", "test_cameraOverShoulder", "test_cameraDynamicPitch", "test_cameraHeadMovementStrength", "test_cameraTargetFocusEnemyEnable" },
            "Unlock Camera Center",
            function()
                CAS.SafeSetCVar("CameraKeepCharacterCentered", "0")
            end
        )
    end

    -- 14a. Double Camera Follow Target (ClassicAPI v1.25.2+ vs UnitXP SP3 v94+)
    if m.unitxp and CAS.SafeGetCVar("CameraFollowTarget") == "1" and CAS.SafeGetCVar("UXP_CameraFollowTarget") == "1" then
        AddOverlap(
            "WARN",
            "camera_follow_double",
            "Double Camera Follow Target (ClassicAPI + UnitXP SP3)",
            "Both ClassicAPI CameraFollowTarget=1 and UnitXP SP3 UXP_CameraFollowTarget=1 are active. Disable one to avoid competing camera rotation.",
            { "CameraFollowTarget" },
            "Disable ClassicAPI Follow",
            function()
                CAS.SafeSetCVar("CameraFollowTarget", "0")
            end
        )
    end

    -- 14b. ActionCam vs UnitXP SP3 Camera (check UXP_* CVars on v94+ as well)
    if m.unitxp and anyActionCam then
        local activeUxpCam = {}
        if CAS.SafeGetCVar("UXP_CameraFollowTarget") == "1" then table.insert(activeUxpCam, "UXP_CameraFollowTarget") end
        if CAS.SafeGetCVar("UXP_CameraOrganicSmooth") == "1" then table.insert(activeUxpCam, "UXP_CameraOrganicSmooth") end
        if (tonumber(CAS.SafeGetCVar("UXP_CameraVerticalDisplacement")) or 0) ~= 0 then table.insert(activeUxpCam, "UXP_CameraVerticalDisplacement") end
        if (tonumber(CAS.SafeGetCVar("UXP_CameraHorizontalDisplacement")) or 0) ~= 0 then table.insert(activeUxpCam, "UXP_CameraHorizontalDisplacement") end
        if (tonumber(CAS.SafeGetCVar("UXP_CameraPitch")) or 0) ~= 0 then table.insert(activeUxpCam, "UXP_CameraPitch") end
        local extra = (table.getn(activeUxpCam) > 0) and (" Active UnitXP CVars: " .. table.concat(activeUxpCam, ", ") .. ".") or ""
        AddOverlap(
            "INFO",
            "actioncam_unitxp_camera",
            "ClassicAPI ActionCam + UnitXP SP3 Camera",
            "UnitXP SP3 also offers camera displacement, pitch, follow-target, and organic smoothing. Avoid enabling conflicting camera offsets in both mods at the same time." .. extra,
            { "test_cameraOverShoulder", "test_cameraDynamicPitch", "test_cameraTargetFocusEnemyEnable", "cameraZSmooth" }
        )
    end

    -- 14c. Scored Tab-Targeting (v1.25.2+) + UnitXP SP3
    if m.unitxp and CAS.SafeGetCVar("TargetNearestUseNew") == "1" then
        AddOverlap(
            "INFO",
            "tab_target_unitxp",
            "ClassicAPI Scored Tab-Targeting + UnitXP SP3",
            "TargetNearestUseNew=1 upgrades standard Tab (TargetNearestEnemy) to ClassicAPI's scored list. UnitXP SP3's separate custom targeting keybinds remain unaffected.",
            { "TargetNearestUseNew" }
        )
    end

    -- 15. Soft Interact enabled without INTERACTTARGET key binding
    if (softInteract == "2" or softInteract == "3") and type(GetBindingKey) == "function" then
        local k1 = GetBindingKey("INTERACTTARGET")
        if not k1 then
            AddOverlap(
                "WARN",
                "softinteract_no_keybind",
                "Soft Interact enabled without 'Interact With Target' keybind",
                "SoftTargetInteract is active, but INTERACTTARGET has no key bound yet. Bind a key under Key Bindings -> Targeting Functions -> Interact With Target.",
                { "SoftTargetInteract" },
                "Open Key Bindings",
                function()
                    if CAS.OpenKeyBindings then CAS.OpenKeyBindings() end
                end
            )
        end
    end

    -- 16. Solo SetRaidTarget (ClassicAPI v1.24.2+ vs Nampower NP_EnableLocalSetRaidTarget / SuperWoW)
    if m.classicapiVersionNum >= 12402 then
        local npLocalMark = m.nampower and (CAS.SafeGetCVar("NP_EnableLocalSetRaidTarget") ~= "0")
        if npLocalMark or m.superwow then
            local others = {}
            if npLocalMark then table.insert(others, "Nampower (NP_EnableLocalSetRaidTarget)") end
            if m.superwow then table.insert(others, "SuperWoW") end
            AddOverlap(
                "INFO",
                "solo_raid_target_overlap",
                "Solo SetRaidTarget provided by multiple mods",
                "ClassicAPI v1.24.2+ natively supports client-side solo SetRaidTarget(unit, index) alongside " .. table.concat(others, " and ") .. ". Addons such as SoloRaidTargetIcons/BananaBar handle priority automatically, but keep only one solo-marking method in custom macros.",
                {}
            )
        end
    end

    return CAS.Overlaps
end

function CAS.GetOverlapCounts()
    local high, warn, info = 0, 0, 0
    local i
    for i = 1, table.getn(CAS.Overlaps) do
        local sev = CAS.Overlaps[i].severity
        if sev == "HIGH" then
            high = high + 1
        elseif sev == "WARN" then
            warn = warn + 1
        else
            info = info + 1
        end
    end
    return high, warn, info
end
