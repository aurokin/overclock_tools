local oct = OverclockTools;
local state = oct.State;
local util = oct.Utility;
local comms = oct.Modules.Comms;
local GroupSync = {};

-- Define Globals Here =)
local wipe = wipe;

local ADD_PLAYER_EVENT_TYPE = "A";
local REMOVE_PLAYER_EVENT_TYPE = "R";
local GROUP_SYNC_UPDATE_EVENT = "OCT_GSYNC_UPDATE";

function GroupSync.buildPlayer(unit, name)
    if (unit) then
        if (name == nil) then
            name = UnitName(unit);
        end

        local _, class = UnitClass(unit);
        local role = "DPS"; -- Role is defined elsewhere >.>

        if (name and class) then
            return {
                name = name,
                class = class,
                role = role,
            }
        end
    end

    return nil;
end

function GroupSync.parsePlayer() 
    -- Parse incoming player from AddonMessage
    -- Update if present
    -- Emit Event if new
end

function GroupSync.resetClasses()
    wipe(state.GroupSync.classes);
    state.GroupSync.classes = {
        ["DRUID"] = {},
        ["HUNTER"] = {},
        ["MAGE"] = {},
        ["PALADIN"] = {},
        ["PRIEST"] = {},
        ["ROGUE"] = {},
        ["SHAMAN"] = {},
        ["WARLOCK"] = {},
        ["WARRIOR"] = {},
    }
end

function GroupSync.resetRoles()
    wipe(state.GroupSync.roles);
    state.GroupSync.roles = {
        ["DPS"] = {},
        ["HEALER"] = {},
        ["TANK"] = {},
    }
end

function GroupSync.scanForChanges()
    -- Use on Init
    -- Check for Group Size
    local groupSize = GetNumGroupMembers();
    -- If change in size
    if (groupSize ~= state.GroupSync.currentGroupSize) then
        -- Update State
        local groupUpdateType = REMOVE_PLAYER_EVENT_TYPE;
        local changes = {};
        if (groupSize == 0) then
            -- Remove All
           for name, info in pairs(state.GroupSync.players) do
            changes[name] = true;
           end

           wipe(state.GroupSync.players);
           GroupSync.resetClasses();
           GroupSync.resetRoles();
        elseif (groupSize < state.GroupSync.currentGroupSize) then
            -- Remove
            for name, info in pairs(state.GroupSync.players) do
                changes[name] = true;
            end

            for unit in util.LoopGroup() do
                local name = UnitName(unit);
                if (name) then
                    changes[name] = nil;
                end
            end

            for name, _ in pairs(changes) do
                local pInfo = state.players[name];
                state.GroupSync.classes[pInfo.class][name] = nil;
                state.GroupSync.roles[pInfo.role][name] = nil;
                state.players[name] = nil;
            end
        else
            -- Add
            groupUpdateType = ADD_PLAYER_EVENT_TYPE;

            -- Only add if player is not already present
            for unit in util.LoopGroup() do
                local name = UnitName(unit);
                if (name and state.GroupSync.players[name] == nil) then
                    local player = GroupSync.buildPlayer(unit, name);
                    if (player) then
                        state.GroupSync.players[name] = player;
                        state.GroupSync.classes[player.class][name] = true;
                        state.GroupSync.roles[player.role][name] = true;
                        changes[name] = true;
                    end
                end
            end
        end
        
        -- Emit Event Describing What Happened To WeakAuras
        state.GroupSync.currentGroupSize = groupSize;
        if (WeakAuras) then
            WeakAuras.ScanEvents(GROUP_SYNC_UPDATE_EVENT, groupUpdateType, changes);
        end
    end
end

-- Fill Classes and Roles
state.GroupSync = {
    currentGroupSize = 0,
    players = {},
    classes = {},
    roles = {},
}

GroupSync.resetClasses();
GroupSync.resetRoles();

oct.Modules.GroupSync = GroupSync;