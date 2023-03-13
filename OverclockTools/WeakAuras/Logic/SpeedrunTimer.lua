local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;

local floor, format, pairs, select, strsplit, tonumber, type = floor, format, pairs, select, strsplit, tonumber, type;
local GetInstanceInfo, GetTime, SecondsToClock, SetPortraitTextureFromCreatureDisplayID, UnitIsGhost = GetInstanceInfo, GetTime, SecondsToClock, SetPortraitTextureFromCreatureDisplayID, UnitIsGhost;
local TimerAfter = C_Timer.After;

local logicId = "OCT_SpeedrunTimer";
local logicName = "OCT Speedrun Timer";
local logicVersion = 4;

local speedrunTimer = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

local baseKey = "ocSplits";
local currentRunStartedKey = format("%s-curRunStart", baseKey);
local currentRunKey = format("%s-curRun", baseKey);
local currentZoneKey = format("%s-curZone", baseKey);
local splitsKey = format("%s-splits", baseKey);

-- Consider caching images for portraits, as well as moving this out of WAs

speedrunTimer.resetState = function(env, octReset, wagoVersion)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = speedrunTimer;
        speedrunTimer.enhanceZones(env, speedrunTimer.zonesDb);
        speedrunTimer.setupLogo(env);
    end

    env.timerKey = nil;
    env.runStarted = false;    
    env.runLoaded = false;
    env.currentRun = {};
    env.zoneTbl = {};
    env.splits = {};
    
    if (octReset) then
        wa.SaveData(currentRunStartedKey, nil);
        wa.SaveData(currentRunKey, nil);
        wa.SaveData(currentZoneKey, nil);
    end
end

function speedrunTimer.startTimer(env, s, e, ...)
    -- OCT_TIMER_START, OCT_TIMER_STOP, OCT_TIMER_HIDE
    -- Continue Later, Move Timer Out Of Core WA, Fed By Core WA
end

function speedrunTimer.trigger(env, s, e, ...)
    -- CLEU:UNIT_DIED:SPELL_AURA_APPLIED:RANGE_DAMAGE:SPELL_DAMAGE:SWING_DAMAGE, PLAYER_ENTERING_WORLD, OC_SPLITS_UPDATE, OC_SPLITS_FORCE_RESET, OCT_RAID_RESET, OC_SPLITS_NEW_AREA, CHAT_MSG_MONSTER_EMOTE, CHAT_MSG_MONSTER_YELL, OC_SPLITS_UPDATE_TIMER, ENCOUNTER_END, ZONE_CHANGED_NEW_AREA, ZONE_CHANGED, ZONE_CHANGED_INDOORS
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        if (env.runLoaded and env.runStarted) then
            local subEvent = select(2, ...);
            if (subEvent == "UNIT_DIED") then
                -- Update State
                local destGUID = select(8, ...);
                local destId = speedrunTimer.getNpcIdFromGUID(destGUID)
                local key = env.zoneTbl["interactables"][destId]
                
                if (key ~= nil) then
                    if (env.currentRun["bossIds"][destId]) then
                        env.currentRun["bosses"][key]["current"] = 1;
                        env.currentRun["bosses"][key]["completeTime"] = GetTime();
                    elseif (env.currentRun["trashIds"][destId]) then
                        env.currentRun["trash"][key]["current"] = env.currentRun["trash"][key]["current"] + 1;
                    end
                    speedrunTimer.backupCurrentRun(env.currentRun, env.runStarted);
                    WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
                end
            end
        elseif (env.runLoaded and not env.runStarted) then
            local subEvent = select(2, ...);
            -- Get SourceGUID and DestGUID, Check if it Qualifies, If it is -> Start Timer
            local sourceGUID = select(4, ...);
            local sourceId = speedrunTimer.getNpcIdFromGUID(sourceGUID)
            
            local destGUID = select(8, ...);
            local destId = speedrunTimer.getNpcIdFromGUID(destGUID)

            
            if (env.zoneTbl["starters"][sourceId] ~= nil or env.zoneTbl["starters"][destId] ~= nil) then
                local validStart = true;
                -- print(startId, destId, subEvent);
                if (subEvent == "SPELL_AURA_APPLIED") then
                    local spellId = select(12, ...);
                    -- print(spellId);
                    if (speedrunTimer.bannedSpells[spellId] ~= nil) then
                        validStart = false;
                    else
                        util.DebugPrint(format("%d - Valid SpellId For Starting Run", spellId));
                    end
                end
                if (validStart) then
                    util.DebugPrint(format("%s - Valid Start", subEvent));
                    util.DebugPrint(sourceId);
                    util.DebugPrint(destId);
                    env.runStarted = true;
                    env.currentRun["startTime"] = GetTime();
                    speedrunTimer.backupCurrentRun(env.currentRun, env.runStarted);
                    WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
                end
            end
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        local isInitialLogin = select(1, ...);
        local isReloadingUi = select(2, ...);
        local genuine = isInitialLogin ~= nil;
        local instanceInfo = {GetInstanceInfo()}
        local zoneId = instanceInfo[8];
        if (genuine) then
            local freshZone = not isInitialLogin and not isReloadingUi;
            if (freshZone and not UnitIsGhost("player")) then
                -- Setup Fresh State
                -- Ask For Current Run From Others
                util.DebugPrint(format("%s - Fresh Zone and Not Ghost", e));
                speedrunTimer.setupRunState(env, zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            else
                -- Login / Reload
                -- Check Saved Cache for CurrentRun If Valid Zone
                -- Wipe Saved Cache for CurrentRun If Invalid Zone
                -- Ask For Current Run From Others
                util.DebugPrint(format("%s - Login or Reload", e));
                speedrunTimer.setupRunState(env, zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        else
            -- Closing WA's
            -- Load from Saved Cache
            if (speedrunTimer.loadZone(zoneId) ~= nil) then
                util.DebugPrint(format("%s - Closing WAs", e));
                speedrunTimer.setupRunState(env, zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif ((e == "ZONE_CHANGED_NEW_AREA" or e == "ZONE_CHANGED_INDOORS" or e == "ZONE_CHANGED") and env.runLoaded) then
        local mapId = C_Map.GetBestMapForUnit("player");
        env.currentRun["mapId"] = mapId;
        -- Load the trash that is set to show
        speedrunTimer.updateTrash(env, mapId);
        WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
    elseif (e == "CHAT_MSG_MONSTER_YELL") then
        local text = select(1, ...);
        if (text ~= nil and env.runLoaded and env.runStarted) then
            util.DebugPrint(e);
            util.DebugPrint(text);
            if (env.zoneTbl["zoneId"] == 580 and env.currentRun["bosses"]["kalcegos"] ~= nil and text == env.zoneTbl["bosses"]["kalcegos"]["emote"]) then -- Is SWP
                env.currentRun["bosses"]["kalcegos"]["current"] = 1;
                env.currentRun["bosses"]["kalcegos"]["completeTime"] = GetTime();
                speedrunTimer.backupCurrentRun(env.currentRun, env.runStarted);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "CHAT_MSG_MONSTER_EMOTE") then
        local text = select(1, ...);
        if (text ~= nil and env.runLoaded and env.runStarted) then
            if (env.zoneTbl["zoneId"] == 332 and env.currentRun["special"]["console"] ~= nil and text == env.zoneTbl["special"]["console"]["emote"]) then -- Is SSC
                env.currentRun["special"]["console"]["current"] = env.currentRun["special"]["console"]["current"] + 1;
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "ENCOUNTER_END") then
        local eId, _, _, _, success = select(1, ...);
        if (eId == 744 and success == 1 and env.runLoaded) then
            -- Start Timer
            env.runStarted = true;
            env.currentRun["startTime"] = GetTime();
            speedrunTimer.backupCurrentRun(env.currentRun, env.runStarted);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
        elseif (eId ~= nil and success ~= nil and env.runLoaded and env.runStarted) then
            local key = env.currentRun["encounterIds"][eId];
            if (key ~= nil and success == 1) then
                env.currentRun["bosses"][key]["current"] = 1;
                env.currentRun["bosses"][key]["completeTime"] = GetTime();
                speedrunTimer.backupCurrentRun(env.currentRun, env.runStarted);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "OC_SPLITS_NEW_AREA") then
        local run = select(1, ...);
        if (run ~= nil and not UnitIsGhost("player")) then
            local instanceInfo = {GetInstanceInfo()};
            local zoneId = instanceInfo[8];
            util.DebugPrint(e);
            speedrunTimer.setupRunState(env, zoneId, false);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
        end
    elseif (e == "OC_SPLITS_FORCE_RESET" or e == "OCT_RAID_RESET") then
        local run = select(1, ...);
        if (run ~= nil and (run == true or (type(run) == "table" and run.logicVersion ~= nil))) then
            local instanceInfo = {GetInstanceInfo()};
            local zoneId = instanceInfo[8];
            util.DebugPrint(e);
            speedrunTimer.setupRunState(env, zoneId, true);
            local mapId = C_Map.GetBestMapForUnit("player");
            env.currentRun["mapId"] = mapId;
            speedrunTimer.updateTrash(env, mapId);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", true);
        end
    elseif (e == "OC_SPLITS_UPDATE_TIMER") then
        local timerKey = select(1, ...);
        if (timerKey ~= nil and timerKey == env.timerKey and s["timer"] ~= nil) then
            s["timer"]["changed"] = true;
            s["timer"]["lastUpdate"] = GetTime();
            TimerAfter(env.config.timerRate, function() WeakAuras.ScanEvents("OC_SPLITS_UPDATE_TIMER", timerKey) end)
            return true;
        end
    elseif (e == "OC_SPLITS_UPDATE") then
        local forced = select(1, ...);
        if (forced ~= nil) then
            if (forced) then
                for k, v in pairs(s) do
                    s[k] = { ["show"] = true, ["changed"] = true };
                end
            end
            if (env.runLoaded) then
                -- Make sure this isn't from WA's Closing
                local curRun = env.currentRun;
                local complete = true;
                
                for key, info in pairs(curRun["special"]) do
                    if (s[key] == nil or info["current"] ~= s[key]["value"]) then
                        local specialTbl = env.zoneTbl["special"][key];
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1,
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = specialTbl["displayId"],
                            ["displayTime"] = bTime,
                            ["isPositive"] = false,
                            ["isNegative"] = false,
                            ["isTimer"] = false,
                            ["isBoss"] = false,
                            ["isTrash"] = false,
                            ["isSpecial"] = true,
                        } 
                    end
                end
                
                for key, info in pairs(curRun["bosses"]) do
                    if (s[key] == nil or info["current"] ~= s[key]["value"]) then
                        local bossTbl = env.zoneTbl["bosses"][key];
                        local bTime = "?"
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1 + curRun["totalSpecials"],
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = bossTbl["displayId"],
                            ["isTimer"] = false,
                            ["isBoss"] = true,
                            ["isTrash"] = false,
                            ["isSpecial"] = false,
                        } 
                        
                        if (info["current"] == 1) then
                            local duration = info["completeTime"] - curRun["startTime"];
                            bTime = format("%s", SecondsToClock(duration));
                            s[key]["isPositive"] = true;
                            
                            if (env.splits["bosses"] ~= nil) then
                                local completeTime = env.splits["bosses"][key]
                                if (duration > completeTime) then
                                    s[key]["isPositive"] = false;
                                    s[key]["isNegative"] = true;
                                    bTime = format("%s (-%s)", bTime, SecondsToClock(duration - completeTime));
                                else
                                    bTime = format("%s (+%s)", bTime, SecondsToClock(completeTime - duration));
                                end
                            end
                            
                            s[key]["displayTime"] = bTime;
                        end
                    end
                    
                    if (info["current"] < 1) then
                        complete = false;
                    end
                end
                
                for key, info in pairs(curRun["trash"]) do
                    local trashTbl = env.zoneTbl["trash"][key];
                    -- env.config.hideCompleteTrash
                    -- if (info["current"] >= info["total"]) then
                    -- Will need to handle any problems with order (does it matter if we skip, ex) 1 -> 2 -> 4
                    if (info["show"]) then
                        if (env.config.hideCompleteTrash and info["current"] >= info["total"]) then
                            s[key] = {
                                ["show"] = false,
                                ["changed"] = true,
                            } 
                        else
                            --  Complete should only be false if value is < total
                            if (complete and info["current"] < info["total"]) then
                                complete = false;
                            end
                            s[key] = {
                                ["show"] = true,
                                ["changed"] = true,
                                ["progressType"] = "static",
                                ["name"] = info["name"],
                                ["index"] = info["order"] + 1 + curRun["totalBosses"] + curRun["totalSpecials"],
                                ["value"] = info["current"],
                                ["total"] = info["total"],
                                ["displayId"] = trashTbl["displayId"],
                                ["isTimer"] = false,
                                ["isBoss"] = false,
                                ["isTrash"] = true,
                                ["isSpecial"] = false,
                            } 
                        end
                    elseif (s[key] and s[key].show) then
                        s[key] = {
                            ["show"] = false,
                            ["changed"] = true,
                        }
                    end
                end
                
                if (complete and curRun["endTime"] == nil) then
                    speedrunTimer.endRun(env);
                end

                local now = GetTime();
                
                if (s["timer"] == nil or s["timer"]["progressType"] == nil
                    or (s["timer"]["value"] == 0 and curRun["startTime"] ~= nil) 
                    or (s["timer"]["progressType"] == "timed" and curRun["endTime"] ~= nil)
                ) then
                    s["timer"] = {
                        ["show"] = true,
                        ["changed"] = true,
                        ["index"] = 1,
                        ["name"] = env.zoneTbl["zoneName"],
                        ["displayId"] = nil,
                        ["icon"] = env.logo,
                        ["isTimer"] = true,
                        ["isBoss"] = false,
                        ["isTrash"] = false,
                        ["isSpecial"] = false,
                    }
                    
                    if (curRun["startTime"] == nil or curRun["endTime"] ~= nil) then
                        s["timer"]["progressType"] = "static";
                        if (curRun["startTime"] == nil) then
                            s["timer"]["value"] = 0;
                            s["timer"]["total"] = 60*60;
                            -- Get End Time From Splits
                            s["timer"]["startFormatted"] = "00:00";
                            -- Calculate From End Time
                            local endFormatted = "60:00"
                            if (env.splits["runTime"] ~= nil) then
                                endFormatted = SecondsToClock(env.splits["runTime"]);
                            end
                            s["timer"]["endFormatted"] = endFormatted;
                        else
                            local runTime = curRun["endTime"] - curRun["startTime"];
                            local runTimeFormatted = SecondsToClock(runTime);
                            -- If Splits are available, total and endFormatted should be based on splits
                            s["timer"]["value"] = runTime;
                            s["timer"]["total"] = runTime;
                            s["timer"]["startFormatted"] = runTimeFormatted;
                            s["timer"]["endFormatted"] = runTimeFormatted;
                        end
                    else
                        local endTime = 60 * 60;
                        if (env.splits["runTime"] ~= nil) then
                            endTime = env.splits["runTime"];
                        end
                        
                        s["timer"]["progressType"] = "timed";
                        s["timer"]["autoHide"] = false;
                        s["timer"]["startTime"] = curRun["startTime"];
                        s["timer"]["lastUpdate"] = now;
                        s["timer"]["expirationTime"] = curRun["startTime"] + endTime;
                        s["timer"]["duration"] = endTime;
                        -- Render End Time in Formatted if Available from Splits
                        -- additionalProgress when it goes over?
                    end
                end

                if (s["timer"]["progressType"] == "timed") then
                    env.timerKey = now;
                    TimerAfter(env.config.timerRate, function() WeakAuras.ScanEvents("OC_SPLITS_UPDATE_TIMER", now) end)
                else
                    env.timerKey = nil;
                end
            else
                for k, info in pairs(s) do
                    s[k] = { ["show"] = false, ["changed"] = true };
                end
            end

            return true;
        end
    end
end

speedrunTimer.setupLogo = function(env)
    env.logo = "Interface\\AddOns\\OverclockTools\\Assets\\outline_gdkp_logo_w_bg.tga";

    if (env.config.logo ~= nil) then
        if (env.config.logo == 1) then
            env.logo = "Interface\\AddOns\\OverclockTools\\Assets\\logo.tga";
        elseif (env.config.logo == 2) then
            env.logo = "Interface\\AddOns\\OverclockTools\\Assets\\outline_gdkp_logo_w_bg.tga";
        elseif (env.config.logo == 3) then
            env.logo = "Interface\\AddOns\\OverclockTools\\Assets\\blobcatlove.tga";
        end
    end
end

speedrunTimer.enhanceZones = function(env, zones)
    for zoneId, info in pairs(zones) do
        info["zoneId"] = zoneId;
        info["interactables"] = {};
        
        if (zoneId == 550 and env.config.tk.bossesOnly) then
            info["trash"] = {};
        end
        
        for key, bossInfo in pairs(info["bosses"]) do
            info["interactables"][bossInfo["id"]] = key;
        end
        
        for key, trashInfo in pairs(info["trash"]) do
            for trashId, _ in pairs(trashInfo["ids"]) do
                info["interactables"][trashId] = key;
            end
        end
        
        if (zoneId == 548 and env.config.ssc.bossStart) then
            local bossIds = {};
            for key, bossInfo in pairs(info["bosses"]) do
                bossIds[bossInfo["id"]] = true;
            end
            info["starters"] = bossIds;
        end
    end
end

speedrunTimer.loadZone = function(zoneId)
    return speedrunTimer.zonesDb[zoneId];    
end

speedrunTimer.setupRunState = function(env, zoneId, forced)
    local zoneTbl = speedrunTimer.loadZone(zoneId);
    local mapId = C_Map.GetBestMapForUnit("player");
    if (zoneTbl ~= nil) then
        local backupLoaded = false;
        speedrunTimer.resetState(env, false, nil);
        
        if (not forced) then
            local run = wa.GetData(currentRunKey);
            local runStarted = wa.GetData(currentRunStartedKey);
            local zone = wa.GetData(currentZoneKey);
            
            if (run ~= nil and runStarted ~= nil and zone ~= nil and zone["zoneId"] == zoneId) then
                backupLoaded = true;
                env.currentRun = run;
                env.runStarted = runStarted;
                env.zoneTbl = zone;
                speedrunTimer.loadSplits(env, zoneId);
                env.runLoaded = true;
                -- loadRunStarted as well, and backup
            end
        end
        
        if (not backupLoaded) then
            local t = {
                ["startTime"] = nil,
                ["endTime"] = nil,
                ["mapId"] = mapId,
                ["bosses"] = {},
                ["trash"] = {},
                ["special"] = {},
                ["bossIds"] = {},
                ["trashIds"] = {},
                ["encounterIds"] = {},
                ["totalBosses"] = 0,
                ["totalSpecials"] = 0,
            };
            
            for key, info in pairs(zoneTbl["special"]) do
                t["special"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = info["amount"],
                }
                
                t["totalSpecials"] = t["totalSpecials"] + 1;
            end
            
            for key, info in pairs(zoneTbl["bosses"]) do
                local id = info["id"];
                t["bossIds"][id] = true;

                if (info["eId"] ~= nil) then
                    t["encounterIds"][info["eId"]] = key;
                end

                t["bosses"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = 1,
                    ["completeTime"] = nil,
                }

                t["totalBosses"] = t["totalBosses"] + 1;
            end
            
            for key, info in pairs(zoneTbl["trash"]) do
                local show = true;

                if (zoneId == 533 and env.config.naxx.showRel) then
                    show = info.mapIds[mapId] == true;
                end

                t["trash"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = info["amount"],
                    ["show"] = show,
                }
                
                for id, enabled in pairs(info["ids"]) do
                    if (enabled) then
                        t["trashIds"][id] = key;
                    end 
                end
            end
            
            env.currentRun = t;
            env.zoneTbl = zoneTbl;
            env.splits = {};
            env.runLoaded = true;
            
            wa.SaveData(currentRunStartedKey, env.runStarted);
            wa.SaveData(currentRunKey, t);
            wa.SaveData(currentZoneKey, zoneTbl);
            speedrunTimer.loadSplits(env, zoneId);
        end
        return true;
    else
        -- Probably should force reset if your in a valid zone, and the instance id is different
        -- Maybe reset local state here, force reset if your in valid zone and id doesn't match (and setup new state)
        speedrunTimer.resetState(env, true, nil);
        return false;
    end
end

speedrunTimer.updateTrash = function(env, mapId)
    local instanceInfo = {GetInstanceInfo()};
    local zoneId = instanceInfo[8];

    for key, info in pairs(env.zoneTbl["trash"]) do
        local show = true;

        if ((zoneId == 533 and env.config.naxx.showRel) or (zoneId == 603 and env.config.ulduar ~= nil and env.config.ulduar.showRel)) then
            show = info.mapIds[mapId] == true;
        end

        env.currentRun["trash"][key]["show"] = show;
    end
end

speedrunTimer.loadSplits = function(env, zoneId)
    local splits = wa.GetData(splitsKey);
    if (splits ~= nil and splits[zoneId] ~= nil) then
        env.splits = splits[zoneId];
    end
end

speedrunTimer.backupCurrentRun = function(run, runStarted)
    wa.SaveData(currentRunKey, run);
    wa.SaveData(currentRunStartedKey, runStarted)
end

speedrunTimer.endRun = function(env)
    if (env.runLoaded) then
        local curRun = env.currentRun;
        curRun["endTime"] = GetTime();
        
        local complete = true;
        
        local splits = {
            ["zoneId"] = env.zoneTbl["zoneId"],
            ["bosses"] = {},
            ["runTime"] = curRun["endTime"] - curRun["startTime"],
            ["logicVersion"] = logicVersion,
            ["version"] = env.zoneTbl["version"],
        };
        
        for key, info in pairs(curRun["bosses"]) do
            if (info["completeTime"] == nil) then
                complete = false;
                break;
            end
            
            splits["bosses"][key] = info["completeTime"] - curRun["startTime"];
        end
        
        for key, info in pairs(curRun["trash"]) do
            if (info["current"] < info["total"]) then
                complete = false;
                break;
            end
        end
        
        if (complete and (env.splits["runTime"] == nil or env.splits["runTime"] > splits["runTime"])) then
            -- Save Backup
            local splitsDb = wa.GetData(splitsKey);
            if (splitsDb == nil) then
                splitsDb = {};
            end
            splitsDb[env.zoneTbl["zoneId"]] = splits;
            wa.SaveData(splitsKey, splitsDb);
        end 
    end
    
end 

speedrunTimer.getNpcIdFromGUID = function(guid)
    if (type(guid) == "string") then
        local guidTbl = { strsplit("-", guid) }
        if (guidTbl[6] ~= nil) then
            local npcId = tonumber(guidTbl[6]);
            if (npcId ~= nil) then
                return npcId;
            end
        end
    end
    
    return 0;
end

speedrunTimer.customText = function(env)
    local now = GetTime();
    if (env.state.isTimer) then
        if (env.state.startTime ~= nil) then
            return SecondsToClock(now - env.state.startTime);
        end
    elseif (not env.state.isTimer) then
        speedrunTimer.setIcon(env);
    end
    
    return "";
end

speedrunTimer.setIcon = function(env)
    if (env.state ~= nil) then
        local displayId = env.state.displayId;
        if (displayId ~= nil and env.region.icon:GetTexture() == 134400) then
            SetPortraitTextureFromCreatureDisplayID(env.region.icon, displayId);
        end
    end
end

wa.RegisterLogic(speedrunTimer)