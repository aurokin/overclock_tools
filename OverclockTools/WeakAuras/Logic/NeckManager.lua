local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;

local format, ipairs, pairs, select, sort, tinsert = format, ipairs, pairs, select, sort, tinsert;
local GetItemCooldown, GetItemCount, GetRaidRosterInfo, GetTime, IsEquippedItem = GetItemCooldown, GetItemCount, GetRaidRosterInfo, GetTime, IsEquippedItem;
local UnitAffectingCombat, UnitGUID, UnitInParty, UnitInRaid, UnitIsDeadOrGhost, UnitName = UnitAffectingCombat, UnitGUID, UnitInParty, UnitInRaid, UnitIsDeadOrGhost, UnitName;
local TimerAfter = C_Timer.After;

local logicId = "OCT_NeckManager";
local logicName = "OCT Neck Manager";
local logicVersion = 4;

local neckManager = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

local neckInfo = {
    ["jade"] = {
        ["buffId"] = 25607,
        ["itemId"] = 20966,
        ["icon"] = 133288,
        ["name"] = "Jade Pendant of Blasting",
        ["order"] = 3,
    },
    ["chain"] = {
        ["buffId"] = 31035,
        ["itemId"] = 24121,
        ["icon"] = 133340,
        ["name"] = "Chain of the Twilight Owl",
        ["order"] = 2,
    },
    ["eye"] = {
        ["buffId"] = 31033,
        ["itemId"] = 24116,
        ["icon"] = 133316,
        ["name"] = "Eye of the Night",
        ["order"] = 1,
    },
}

local buffIds = {};
for key, info in pairs(neckInfo) do
    buffIds[info["buffId"]] = true;
end

local itemIdToKey = {};
for key, info in pairs(neckInfo) do
    itemIdToKey[info.itemId] = key;
end

function neckManager.resetState(env, wagoVersion)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = neckManager;
    end

    env.currentGroup = nil;
    env.currentKeys = {};
    env.playerNeckState = {};
    env.groupNeckState = {};
    env.cdTimers = {};
end

function neckManager.trigger(env, s, e, ...)
    -- OC_NECK_INFO, PLAYER_ENTERING_WORLD, OC_UPDATE_NECK_INFO, GROUP_ROSTER_UPDATE, PLAYER_EQUIPMENT_CHANGED, CLEU:SPELL_CAST_SUCCESS, CLEU:SPELL_AURA_REMOVED, CLEU:UNIT_DIED, OC_NECK_STATE_UPDATE, OC_NECK_READY, OC_NECK_READY_ALERT, PLAYER_REGEN_ENABLED
    if (e == "OC_NECK_INFO") then
        -- Receieved Update
        local data = select(1, ...);
        if (data ~= nil) then
            local oldPlayerData = env.groupNeckState[data["name"]];
            neckManager.addPlayerToGroupState(env, data);

            if (oldPlayerData ~= nil) then
                if (data["name"] ~= UnitName("player")) then
                    neckManager.manageDeadNeckInGroup(env, oldPlayerData["neckState"], data["neckState"]);
                end
            end

            WeakAuras.ScanEvents("OC_NECK_STATE_UPDATE", true);
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        local isInitialLogin = select(1, ...);

        -- Should handle Logging In, Reloading, Closing WAs, ZONE_CHANGED_NEW_AREA for moving zones
        neckManager.askForNeckState();
    elseif (e == "OC_UPDATE_NECK_INFO") then
        local data = select(1, ...);
        if (data ~= nil) then
            neckManager.buildStateAndSend(env, data["forced"])
        end
    elseif (e == "GROUP_ROSTER_UPDATE") then
        local oldGroup = env.currentGroup;
        neckManager.setCurrentGroup(env);
        local removed = false;
        if (oldGroup ~= nil) then
            -- Remove Players Who Left Group, Or All Players If New Group
            removed = neckManager.removePlayersWhoLeft(env)
        end
        if (oldGroup == nil or oldGroup ~= env.currentGroup) then
            -- Group Has Changed or Converted To Raid
            -- Need To Throttle This, 2s Delay Is Fine
            -- Use Time Of Request
            neckManager.askForNeckState();
        end

        if (removed) then
            WeakAuras.ScanEvents("OC_NECK_STATE_UPDATE", true);
        end
    elseif (e == "PLAYER_EQUIPMENT_CHANGED") then
        local slot = select(1, ...);
        if (slot == 2) then -- Neck
            WeakAuras.ScanEvents("OC_UPDATE_NECK_INFO", { ["forced"] = false });
        end
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent ~= nil) then
            local guid = UnitGUID("player");
            if (subEvent == "SPELL_CAST_SUCCESS") then
                local sourceGUID = select(4, ...);
                local spellId = select(12, ...);
                if (guid == sourceGUID and buffIds[spellId] ~= nil) then
                    -- Need to verify spell_cast_success is the same as the buff id
                    util.DebugPrint(format("Neck Casted By You - %d", spellId));
                    TimerAfter(0.5, function() WeakAuras.ScanEvents("OC_UPDATE_NECK_INFO", { ["forced"] = false }) end)
                end
            elseif (subEvent == "SPELL_AURA_REMOVED") then
                local destGUID = select(8, ...);
                local spellId = select(12, ...);
                if (guid == destGUID and buffIds[spellId] ~= nil) then
                    -- Should really only be doing this if this was an activeBuff of yours
                    WeakAuras.ScanEvents("OC_UPDATE_NECK_INFO", { ["forced"] = false })
                end
            elseif (subEvent == "UNIT_DIED") then
                local destGUID = select(8, ...);
                if (guid == destGUID) then
                    WeakAuras.ScanEvents("OC_UPDATE_NECK_INFO", { ["forced"] = false })
                end
            end
        end
    elseif (e == "PLAYER_REGEN_ENABLED") then
        neckManager.manageDeadNeckAlert(env);
    elseif (e == "OC_NECK_READY") then
        local itemId = select(1, ...);
        if (itemId ~= nil) then
            env.cdTimers[itemId] = nil;
            WeakAuras.ScanEvents("OC_UPDATE_NECK_INFO", { ["forced"] = false })
            WeakAuras.ScanEvents("OC_NECK_READY_ALERT", itemId);
        end
    elseif (e == "OC_NECK_READY_ALERT") then
        local itemId = select(1, ...);
        neckManager.managePopNeckAlert(env, itemId);
    elseif (e == "OC_NECK_STATE_UPDATE") then
        -- Edit State
        local run = select(1, ...);
        if (run == nil) then
            return false;
        end

        -- Build State
        env.currentKeys = {};
        local sortedNames = {};
        for name, info in pairs(env.groupNeckState) do
            tinsert(sortedNames, name);
        end
        sort(sortedNames);

        local updated = false;

        for order, name in ipairs(sortedNames) do
            local info = env.groupNeckState[name];
            local neckState = info["neckState"];

            if (neckState == nil) then
                break;
            end

            for key, _ in pairs(neckState) do
                updated = neckManager.addNeckToState(env, s, info, key, order) or updated;
            end
        end

        for key, value in pairs(s) do
            if (env.currentKeys[key] == nil) then
                updated = true;
                s[key] = { show = false, changed = true };
            end
        end

        return updated;
    end

    return false;
end

function neckManager.askForNeckState()
    local data = {
        ["id"] = "OC_UPDATE_NECK_INFO",
        ["forced"] = true,
    }
    -- Send Data
    wa.SendData(data, "PARTY");
end

function neckManager.addPlayerToGroupState(env, data)
    local name = data["name"];
    local neckState = data["neckState"];

    env.groupNeckState[name] = {
        ["neckState"] = neckState,
        ["name"] = name,
        ["coloredName"] = data["coloredName"],
        ["updatedAt"] = GetTime(),
    }
end

function neckManager.setCurrentGroup(env)
    local index = UnitInRaid("player");
    if (index ~= nil) then
        local _, _, newGroup = GetRaidRosterInfo(index);
        env.currentGroup = newGroup;
    elseif (UnitInParty("player")) then
        env.currentGroup = 0;
    else
        env.currentGroup = nil;
    end
end

function neckManager.getStateForNeck(env, neckKey)
    local info = neckInfo[neckKey];
    local neckBuffId = info["buffId"];
    local neckId = info["itemId"];

    local hasItem = GetItemCount(neckId) > 0;
    local isEquipped = IsEquippedItem(neckId);
    local cooldown, cdDuration = GetItemCooldown(neckId);
    local whenReady = 0;
    local isReady = cooldown == 0;
    if (not isReady) then
        whenReady = cooldown + cdDuration - GetTime();
        if (env.cdTimers[neckId] == nil) then
            TimerAfter(whenReady + 0.2, function()
                WeakAuras.ScanEvents("OC_NECK_READY", neckId);
            end)
            env.cdTimers[neckId] = true;
        end
    end
    local isActive = false;
    local activeDuration = 0;
    local activeLeft = 0;
    if (isEquipped) then
        local _, _, _, _, activeDur, expTime, source = util.GetUnitBuff("player", neckBuffId)
        if (source ~= nil) then
            isActive = UnitGUID(source) == UnitGUID("player");
            activeDuration = activeDur;
            activeLeft = expTime - GetTime();
        end
    end
    local charges = 10;

    local neckState = {
        ["hasItem"] = hasItem,
        ["isEquipped"] = isEquipped,
        ["isReady"] = isReady,
        ["cdDuration"] = cdDuration,
        ["whenReady"] = whenReady,
        ["isActive"] = isActive,
        ["activeDuration"] = activeDuration,
        ["activeLeft"] = activeLeft,
        ["charges"] = charges
    }

    return neckState;
end

function neckManager.getStateForNecks(env)
    local t = {};
    for key, info in pairs(neckInfo) do
        t[key] = neckManager.getStateForNeck(env, key);
    end
    
    local hasUpdated = false;
    for key, info in pairs(t) do
        local savedInfo = env.playerNeckState[key];
        if (savedInfo == nil) then
            hasUpdated = true;
            break;
        end
        
        for prop, val in pairs(info) do
            if (savedInfo[prop] == nil or savedInfo[prop] ~= val) then
                hasUpdated = true; 
                break;
            end
        end
    end

    if (hasUpdated) then
        env.playerNeckState = t;
    end

    return hasUpdated;
end

function neckManager.buildStateAndSend(env, forced)
    -- If Forced, If State Cached, Do We Need To Rebuild?
    local hasUpdated = neckManager.getStateForNecks(env);

    if (hasUpdated) then
        -- Check For Neck Ready To Pop
    end

    if (hasUpdated or forced) then
        local name = UnitName("player");
        local coloredName = util.ColorName("player");
        local data = {
            ["id"] = "OC_NECK_INFO",
            ["neckState"] = env.playerNeckState,
            ["name"] = name,
            ["coloredName"] = coloredName,
        }
        -- Send Data
        wa.SendData(data, "PARTY");
    end
end

function neckManager.removePlayersWhoLeft(env)
    if (UnitInParty("player")) then
        local playersFound = {};
        for unit in util.LoopGroup(false, true) do
            -- Loop Party
            local unitName = UnitName(unit);
            playersFound[unitName] = true;
        end

        local removed = false;
        for name, info in pairs(env.groupNeckState) do
            if (playersFound[name] == nil) then
                env.groupNeckState[name] = nil;
                removed = true;
            end
        end

        return removed;
    else
        neckManager.resetState(env);
        return true;
    end
end

function neckManager.buildStateKey(key, name)
    return format("%s-%s", key, name);
end

function neckManager.addNeckToState(env, s, info, neckKey, order)
    local updated = false;
    local key = neckManager.buildStateKey(neckKey, info["name"]);
    env.currentKeys[key] = true;

    if (s[key] == nil) then
        s[key] = {};
        updated = true;
    end

    local curNeckState = info["neckState"][neckKey];
    local dbNeckInfo = neckInfo[neckKey];

    local index = ((order - 1) * 3) + dbNeckInfo.order;
    
    local newNeckState = {
        show = true,
        changed = true,
        icon = dbNeckInfo.icon,
        index = index,
        autoHide = false,
        isFirst = dbNeckInfo.order == 1,
        name = info["coloredName"],
        progressType = "timed",
    }

    for prop, value in pairs(curNeckState) do
        newNeckState[prop] = value;
    end

    if (not newNeckState["hasItem"] or (newNeckState["isReady"] and not newNeckState["isActive"])) then
        -- Should be static, but WAs has a bug
        -- newNeckState["duration"] = 1;
        -- newNeckState["expirationTime"] = GetTime();
        newNeckState["progressType"] = "static";
        newNeckState["value"] = 1;
        newNeckState["total"] = 1;
    else
        local now = GetTime();
        if (newNeckState["isActive"]) then
            newNeckState["duration"] = newNeckState["activeDuration"];
            newNeckState["expirationTime"] = now + newNeckState["activeLeft"] - (now - info["updatedAt"]);
        else
            newNeckState["duration"] = newNeckState["cdDuration"];
            newNeckState["expirationTime"] = now + newNeckState["whenReady"] - (now - info["updatedAt"]);
        end
    end

    if (not updated) then
        for prop, value in pairs(newNeckState) do
            if (prop ~= "changed") then
                if (s[key][prop] == nil or s[key][prop] ~= value) then
                    updated = true;
                    break;
                end
            end
        end
    end

    -- For Debugging Purposes
    -- updated = true;
    if (updated) then
        s[key] = newNeckState;
    end

    return updated;
end

function neckManager.manageDeadNeckAlert(env)
    if (env.config.deadNeck ~= nil and env.config.deadNeck.enabled and env.playerNeckState ~= nil) then
        for key, neck in pairs(env.playerNeckState) do
            if (neck ~= nil and neck.isEquipped and not neck.isActive and not neck.isReady and neck.cdDuration > 30) then
                local msg = format("Replace %s!", neckInfo[key].name);
                local icon = neckInfo[key].icon;
                local length = 5;
                local sound = env.config.deadNeck.sound;

                neckManager.sendAlert(msg, icon, length, sound);
            end
        end
    end
end

function neckManager.managePopNeckAlert(env, itemId)
    local key = itemIdToKey[itemId];
    if (key ~= nil and env.config.popNeck ~= nil and env.config.popNeck.enabled) then
        local neck = env.playerNeckState[key];
        if (neck ~= nil and neck.isEquipped and not neck.isActive and neck.isReady) then
            if (not UnitIsDeadOrGhost("player")) then
                local msg = format("Pop %s!", neckInfo[key].name);
                local icon = neckInfo[key].icon;
                local length = 5;
                local sound = env.config.popNeck.sound;

                neckManager.sendAlert(msg, icon, length, sound);
            end

            -- Loop
            local delay = 15;
            if (not UnitAffectingCombat("player")) then
                delay = 60;
            end

            TimerAfter(delay, function() WeakAuras.ScanEvents("OC_NECK_READY_ALERT", itemId); end);
        end
    end
end

function neckManager.manageDeadNeckInGroup(env, old, new)
    if (env.config.deadNeckInGroup ~= nil and env.config.deadNeckInGroup.enabled) then
        local neckIsDead = function(info)
            return not info.isReady and not info.isActive and info.isEquipped and info.cdDuration > 30;
        end

        for key, info in pairs(old) do
            if (not neckIsDead(info) and neckIsDead(new[key])) then
                local msg = format("%s Dead (Group)!", neckInfo[key].name);
                local icon = neckInfo[key].icon;
                local length = 5;
                local sound = env.config.deadNeckInGroup.sound;
                neckManager.sendAlert(msg, icon, length, sound);
            end
        end
    end
end

function neckManager.sendAlert(msg, icon, length, sound)
    WeakAuras.ScanEvents("OCT_ALERT_SHOW", msg, icon, length, sound);
end

wa.RegisterLogic(neckManager);