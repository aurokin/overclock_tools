local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;
local specSync = oct.SpecSync;

local format, pairs, select = format, pairs, select;
local GetRaidTargetIndex, GetTime = GetRaidTargetIndex, GetTime;
local UnitDetailedThreatSituation, UnitGUID, UnitName = UnitDetailedThreatSituation, UnitGUID, UnitName;

local logicId = "OCT_AoeThreatMeter";
local logicName = "OCT AOE Threat Meter";
local logicVersion = 1;

local aoeThreatMeter = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

local bannedMobs = {
    ["Vekniss Borer"] = true,
    ["Vekniss Drone"] = true,
    ["Embalming Slime"] = true,
    ["Coilfang Frenzy"] = true,
    ["Charming Patron"] = true,
    ["Temple Acolyte"] = true,
    ["Greater Shadowfiend"] = true,
};

local smallMobs = {
    ["Aqueous Spawn"] = true,
    ["Apprentice Star Scryer"] = true,
    ["Novice Astromancer"] = true,
    ["Tidewalker Depth-Seer"] = true,
    ["Tidewalker Harpooner"] = true,
    ["Tidewalker Hydromancer"] = true,
    ["Tidewalker Lurker"] = true,
    ["Tidewalker Shaman"] = true,
    ["Tidewalker Warrior"] = true,
    ["Solarium Agent"] = true,
};

function aoeThreatMeter.resetState(env, wagoVersion)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = aoeThreatMeter;
    end

    env.targetGUID = nil;
    env.lastAlert = nil;
    env.lastClean = nil;
    env.recentDead = {};
    env.aboveThresh = false;
end

function aoeThreatMeter.trigger(env, s, e, ...)
    -- UNIT_THREAT_LIST_UPDATE, CLEU:UNIT_DIED, CLEANUP_AOE_THREAT, RAID_TARGET_UPDATE, PLAYER_REGEN_DISABLED, PLAYER_TARGET_CHANGED
    if (e == "UNIT_THREAT_LIST_UPDATE") then
        local unit = select(1, ...);
        if (unit ~= nil) then
            local guid = UnitGUID(unit);
            local name = UnitName(unit);
            if (guid ~= nil and env.recentDead[guid] == nil and not bannedMobs[name]) then
                local isTanking, threatStatus, scaledPerc, rawPerc, rawThreat = UnitDetailedThreatSituation("player", unit);
                if (rawThreat ~= nil) then
                    local now = GetTime();
                    local miniRawThreat = aoeThreatMeter.rawThreatMinify(rawThreat);
                    local maxThreatInfo = aoeThreatMeter.findThreatTarget(unit);
                    local marker = aoeThreatMeter.parseMarker(unit);
                    
                    local show = true;
                    
                    if (env.config.ignoreThreatThreshold) then
                        show = not aoeThreatMeter.hideSmallMob(env, name, scaledPerc, maxThreatInfo["unit"]);
                    end
                    
                    if (env.config.threatThreshold and show) then
                        show = aoeThreatMeter.shouldShow(env, scaledPerc, maxThreatInfo["rawThreatNum"], maxThreatInfo["unit"]);
                    end
                    
                    if ((env.config.showFilter == 2 and not show) or env.config.showFilter == 3) then
                        show = not aoeThreatMeter.isTank(nil, maxThreatInfo["unit"]);
                    end

                    if (env.config.shortenName) then
                        name = util.ShortenName(name);
                    end
                    
                    if (show) then
                        s[guid] = {
                            show = show,
                            changed = true,
                            progressType = "static",
                            name = name,
                            mName = maxThreatInfo["name"],
                            value = scaledPerc,
                            total = 100,
                            rawPerc = rawPerc,
                            rawThreat = rawThreat,
                            marker = marker,
                            hasMarker = marker ~= "None",
                            mMarker = maxThreatInfo["marker"],
                            hasMMarker = maxThreatInfo["marker"] ~= "None",
                            miniRawThreat = miniRawThreat,
                            mMiniRawThreat = maxThreatInfo["rawThreat"],
                            unit = unit,
                            isTarget = guid == env.targetGUID,
                            lastUpdate = now;
                        };
                        
                        if (aoeThreatMeter.shouldSendAlert(env, scaledPerc)) then
                            aoeThreatMeter.sendAlert(env);
                        end
                        
                    elseif (s[guid] ~= nil) then
                        s[guid] = { show = false, changed = true }
                    end
                    
                    aoeThreatMeter.checkThreshold(env, s);
                    
                    return true;
                end
            end
            
        end
    elseif (e == "PLAYER_TARGET_CHANGED") then
        local changed = false;

        local lastGUID = env.targetGUID;
        env.targetGUID = UnitGUID("target");

        if (env.targetGUID and s[env.targetGUID] and s[env.targetGUID].show) then
            s[env.targetGUID].changed = true;
            s[env.targetGUID].isTarget = true;
            changed = true;
        end

        if (lastGUID and s[lastGUID] and s[lastGUID].show) then
            s[lastGUID].changed = true;
            s[lastGUID].isTarget = false;
            changed = true;
        end

        return changed;
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "UNIT_DIED") then
            local guid = select(8, ...);
            if (guid ~= nil and s[guid] ~= nil) then
                env.recentDead[guid] = GetTime();
                s[guid] = { show = false, changed = true };
                return true;
            end
        end
    elseif (e == "CLEANUP_AOE_THREAT") then
        local now = GetTime();
        local updated = false;
        for guid, v in pairs(s) do
            if (s[guid]["lastUpdate"] ~= nil and s[guid]["lastUpdate"] + env.config.activity < now) then
                s[guid] = { show = false, changed = true };
                updated = true;
            end
        end
        
        for guid, time in pairs(env.recentDead) do
            if (time + env.config.activity < now) then
                env.recentDead[guid] = nil;
            end 
        end
        
        return updated;
    elseif (e == "PLAYER_REGEN_DISABLED") then
        local alertDelay = env.config.alertDelay;
        local alertLength = env.config.alertLength;
        
        if (alertDelay ~= 0 and alertLength > alertDelay) then
            env.lastAlert = GetTime() + (alertDelay - alertLength);
        end
    end
end

aoeThreatMeter.checkThreshold = function(env, s)
    if (env.config.alert) then
        env.aboveThresh = false;
        for guid, info in pairs(s) do
            if (info.value ~= nil and info.value >= env.config.alertThresh) then
                env.aboveThresh = true;
                break;
            end
        end     
    end
end

aoeThreatMeter.findThreatTarget = function(unit)
    local ttUnit = format("%starget", unit);
    local isTanking, threatStatus, scaledPerc, rawPerc, rawThreat = UnitDetailedThreatSituation(ttUnit, unit); 
    if (isTanking) then
        -- Return Target
        return {
            ["name"] = util.ColorName(ttUnit),
            ["rawThreat"] = aoeThreatMeter.rawThreatMinify(rawThreat),
            ["rawThreatNum"] = rawThreat,
            ["marker"] = aoeThreatMeter.parseMarker(ttUnit),
            ["unit"] = ttUnit,            
        };
    else
        for gUnit in util.LoopGroup() do
            local isTanking, threatStatus, scaledPerc, rawPerc, rawThreat = UnitDetailedThreatSituation(gUnit, unit); 
            if (isTanking) then
                -- Return Target 
                return {
                    ["name"] = util.ColorName(gUnit),
                    ["rawThreat"] = aoeThreatMeter.rawThreatMinify(rawThreat),
                    ["rawThreatNum"] = rawThreat,
                    ["marker"] = aoeThreatMeter.parseMarker(gUnit),
                    ["unit"] = gUnit,
                };
            end
        end
        
        -- Return Unknown
        return {
            ["name"] = "?",
            ["rawThreat"] = "?",
            ["rawThreatNum"] = 0,
            ["marker"] = "None",
            ["unit"] = nil,
        };
    end
end

aoeThreatMeter.hideSmallMob = function(env, mName, scaledPerc, tUnit)
    return smallMobs[mName] and scaledPerc < env.config.minPercent and aoeThreatMeter.isTank(nil, tUnit);
end

aoeThreatMeter.isTank = function(name, unit)
    if (name == nil and unit ~= nil) then
        name = UnitName(unit);
    end
    
    return OverclockTools.State.SpecSync.TANK[name] ~= nil;
end

aoeThreatMeter.parseMarker = function(unit)
    local marker = GetRaidTargetIndex(unit);
    if (marker ~= nil) then
        return format("{rt%d}", marker);
    end 
    return "None";
end

aoeThreatMeter.rawThreatMinify = function(rawThreat)
    if (rawThreat < 99999) then
        return format("%d", rawThreat / 100);
    end
    return format("%.1fk", rawThreat / 100000);
end

aoeThreatMeter.sendAlert = function(env)
    local cColor = env.config.alertColor;
    local color = { r = cColor[1], g = cColor[2], b = cColor[3], a = cColor[4] };
    local options = { color = color };
    
    WeakAuras.ScanEvents("OCT_ALERT_SHOW","High Threat", env.config.alertIcon, env.config.alertLength, env.config.alertSound, options);
end

aoeThreatMeter.shouldSendAlert = function(env, scaledPerc)
    local shouldSendAlert = not env.aboveThresh and env.config.alert;
    if (shouldSendAlert) then
        local now = GetTime();
        local isTimeViable = env.lastAlert == nil or env.lastAlert + env.config.alertLength < now;
        if (isTimeViable and scaledPerc >= env.config.alertThresh) then
            env.lastAlert = now;
            return true;
        end
    end
    return false;
end

aoeThreatMeter.shouldShow = function(env, scaledPerc, rawThreat, unit)
    if (env.config.alwaysDps) then
        local isTank = aoeThreatMeter.isTank(nil, unit);
        if (not isTank) then
            return true; 
        end
    end
    
    local overByPerc = scaledPerc >= env.config.minPercent;
    local underThreatFloor = rawThreat < (env.config.minThreat * 100);
    local aboveThreshold = overByPerc or underThreatFloor;
    
    return aboveThreshold;
end

wa.RegisterLogic(aoeThreatMeter);