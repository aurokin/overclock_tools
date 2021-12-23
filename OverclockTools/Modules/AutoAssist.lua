local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local wa = oct.WeakAuras;
local AutoAssist = {};

function AutoAssist.Assist()
    for unit in util.LoopGroup() do
        local name = UnitName(unit);
        local isHealer = state.AutoAssist.healers and state.SpecSync["HEALER"][name] ~= nil;
        local isTank = state.AutoAssist.tanks and state.SpecSync["TANK"][name] ~= nil;
        if ((isHealer or isTank) and not util.IsGroupAssist(unit)) then
            PromoteToAssistant(unit);
        end
    end
end

function AutoAssist.AssistOne(name)
    for unit in util.LoopGroup() do
        if (UnitName(unit) == name and not util.IsGroupAssist(unit)) then
            PromoteToAssistant(unit);
        end
    end
end

function AutoAssist.CanPromote()
    return state.AutoAssist.loaded and util.IsGroupLead();
end

function AutoAssist.ManipulateEvents()
    local healers = oct.GetAutoAssistHealers();
    local tanks = oct.GetAutoAssistTanks();
    local loadEvents = healers or tanks;

    if (loadEvents) then
        oct:RegisterEvent("PARTY_LEADER_CHANGED");
    else
        oct:UnregisterEvent("PARTY_LEADER_CHANGED");
    end

    state.AutoAssist.healers = healers;
    state.AutoAssist.tanks = tanks;
    state.AutoAssist.loaded = loadEvents;
end

function AutoAssist.PARTY_LEADER_CHANGED()
    if (AutoAssist.CanPromote()) then
        AutoAssist.Assist();
    end
end

function AutoAssist.SpecSyncUpdate(name, data)
    if (AutoAssist.CanPromote() and data ~= nil) then
        local isHealer = state.AutoAssist.healers and data["role"] == "HEALER"
        local isTank = state.AutoAssist.tanks and data["role"] == "TANK"
        if (isHealer or isTank) then
            AutoAssist.AssistOne(name);
        end
    end
end

state.AutoAssist = {
    healers = false,
    loaded = false,
    tanks = false,
}

oct.Modules.AutoAssist = AutoAssist;