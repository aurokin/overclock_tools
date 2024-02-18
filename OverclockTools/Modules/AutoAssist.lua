
local oct = OverclockTools;
local cache = oct.Cache;
local opt = oct.Options;
local state = oct.State;
local util = oct.Utility;
local wa = oct.WeakAuras;

local GetGuildInfo, PromoteToAssistant = GetGuildInfo, PromoteToAssistant;
local UnitName = UnitName;

local AutoAssist = {};

function AutoAssist.Assist()
    if (AutoAssist.CanPromote()) then
        for unit in util.LoopGroup() do
            local shouldAssist = AutoAssist.ShouldAssist(unit, nil);

            if (shouldAssist) then
                AutoAssist.Promote(unit);
            end
        end
    end
end

function AutoAssist.AssistOne(unit, name)
    if (unit == nil and name ~= nil) then
        unit = util.FindUnitByName(name);
    end

    if (unit ~= nil and not util.IsGroupAssist(unit)) then
        PromoteToAssistant(unit);
    end
end

function AutoAssist.CanPromote()
    return state.AutoAssist.loaded and util.IsGroupLead();
end

function AutoAssist.CheckRank()
    return state.AutoAssist.advisors or state.AutoAssist.officers;
end

function AutoAssist.ManipulateEvents()
    local advisors = opt.GetAutoAssistAdvisors();
    local officers = opt.GetAutoAssistOfficers();
    local loadEvents = advisors or officers;

    if (loadEvents) then
        oct:RegisterEvent("PARTY_LEADER_CHANGED");
    else
        oct:UnregisterEvent("PARTY_LEADER_CHANGED");
    end

    state.AutoAssist.advisors = advisors;
    state.AutoAssist.officers = officers;
    state.AutoAssist.loaded = loadEvents;
end

function AutoAssist.Promote(unit)
    if (unit ~= nil and not util.IsGroupAssist(unit)) then
        PromoteToAssistant(unit);
    end
end

function AutoAssist.ShouldAssist(unit, name)
    return AutoAssist.ShouldAssistByRank(unit, name);
end

function AutoAssist.ShouldAssistByRank(unit, name)
    if (AutoAssist.CheckRank() and IsInGuild()) then
        if (unit == nil and name ~= nil) then
            unit = util.FindUnitByName(name)
        end
    
        if (unit ~= nil) then
            local maxRank = 1;
    
            if (state.AutoAssist.advisors) then
                maxRank = 3;
            end
    
            local guild, _, rank = GetGuildInfo(unit);
            local pGuild = GetGuildInfo("player");
            return guild == pGuild and rank ~= nil and rank <= maxRank, unit;
        end
    end
    
    return false, nil;
end

function AutoAssist.PARTY_LEADER_CHANGED()
    AutoAssist.Assist();
end

function AutoAssist.SpecSyncUpdate(name)
    if (AutoAssist.CanPromote() and name ~= nil) then
        local shouldAssist, unit = AutoAssist.ShouldAssist(nil, name);

        if (shouldAssist) then
            AutoAssist.AssistOne(unit, name);
        end
    end
end

state.AutoAssist = {
    advisors = false,
    loaded = false,
    officers = false,
}

oct.Modules.AutoAssist = AutoAssist;