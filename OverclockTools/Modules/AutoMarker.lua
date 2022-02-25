local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local wa = oct.WeakAuras;
local AutoMarker = {};

local ipairs, pairs = ipairs, pairs;
local CombatLogGetCurrentEventInfo, GetInstanceInfo, GetRaidTargetIndex, SetRaidTarget = CombatLogGetCurrentEventInfo, GetInstanceInfo, GetRaidTargetIndex, SetRaidTarget;
local UnitGUID, UnitIsDead = UnitGUID, UnitIsDead;
local NameplateGetNamePlates = C_NamePlate.GetNamePlates;

function AutoMarker.getMarkerSetForId(id, priority)
    if (state.AutoMarker.dungeonMode) then
        if (priority) then
            return { [1] = 7, [2] = 2, [3] = 3, [4] = 4, [5] = 5, [6] = 6 };
        else
            return { [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true };
        end
    else
        if (priority) then
            return state.AutoMarker.zone[id];
        else
            return state.AutoMarker.zoneNoPrio[id];
        end
    end
end

function AutoMarker.getMarkerForId(id, unit, guid)
    local markers = AutoMarker.getMarkerSetForId(id, true); -- state.AutoMarker.zone[id];
    local markersNoPrio = AutoMarker.getMarkerSetForId(id, false);
    if (markers == nil or markersNoPrio == nil) then
        return nil;
    end

    local curMarker = GetRaidTargetIndex(unit);

    if (UnitIsDead(unit)) then
        return nil, false;
    end

    local markedProperly = (curMarker ~= nil and markersNoPrio[curMarker] ~= nil);
    local isManualMarker = curMarker == 1 or curMarker == 8;
    if (isManualMarker or markedProperly or state.AutoMarker.guids[guid] ~= nil) then
        -- Star Marker or Skull Marker or Already Marked With Proper Marker
        return curMarker, markedProperly, state.AutoMarker.guids[guid];
    end

    for k, index in ipairs(markers) do
        if (not state.AutoMarker.inUse[index]) then
            return index, false, state.AutoMarker.guids[guid];
        end
    end

    return nil, false, nil;
end

function AutoMarker.isLoaded()
    return state.AutoMarker.loaded;
end

function AutoMarker.loadMarkers()
    local instanceInfo = {GetInstanceInfo()}
    local isDungeon = (instanceInfo[4] == "Normal" or instanceInfo[4] == "Heroic") and instanceInfo[5] == 5; -- Normal / Heroic & 5 Max Players
    local zoneId = instanceInfo[8];

    AutoMarker.resetMarkersInUse();

    -- Manipulate Events should really happen here (Well UPDATE_MOUSEOVER_UNIT, and CLEU) (The others should happen based on enabled settings)
    -- It would be nice if modules could independently register and unregister events
    -- Event Registry Module Inc -> That will handle all Registering & Unregistering Events
    -- Fn for Scanning all nameplates (maybe with reset option?), Called via Chat Cmd
    state.AutoMarker.zone = nil;
    state.AutoMarker.zoneNoPrio = nil;
    state.AutoMarker.dungeonMode = false;

    if (oct.GetAutoMarkerZone(zoneId)) then
        state.AutoMarker.zone = oct.AutoMarker.MarkersByZone.markers[zoneId];
        state.AutoMarker.zoneNoPrio = oct.AutoMarker.MarkersByZone.markersNoPrio[zoneId];
    elseif (isDungeon and oct.Options.GetAutoMarkerDungeons()) then
        state.AutoMarker.zone = {};
        state.AutoMarker.zoneNoPrio = {};
        state.AutoMarker.dungeonMode = true;
    end

    state.AutoMarker.loaded = state.AutoMarker.zone ~= nil and state.AutoMarker.zoneNoPrio ~= nil;
end

function AutoMarker.ManipulateEvents()
    local settings = oct.db.profile.AutoMarkerZones;
    local loadEvents = false;

    if oct.Options.GetAutoMarkerDungeons() then
        loadEvents = true;
    end

    for zoneId, enabled in pairs(settings) do
        if (enabled) then
            loadEvents = true;
        end
    end

    -- Will need to be re-modeled later
    if (loadEvents) then
        oct:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED");
        oct:RegisterEvent("UPDATE_MOUSEOVER_UNIT");
    else
        oct:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED");
        oct:UnregisterEvent("UPDATE_MOUSEOVER_UNIT");
    end

    AutoMarker.loadMarkers()
end

function AutoMarker.markMob(unit)
    if (AutoMarker.isLoaded()) then
        local guid = UnitGUID(unit);
        local id = util.getNpcIdFromUnit(unit, guid)

        if (id ~= 0) then
            local index, markedProperly, oldMarker = AutoMarker.getMarkerForId(id, unit, guid)

            if (index ~= nil) then
                state.AutoMarker.inUse[index] = true;
                state.AutoMarker.guids[guid] = index;

                if (not markedProperly) then
                    SetRaidTarget(unit, index);
                end
                
                if (oldMarker ~= nil and oldMarker ~= index) then
                    state.AutoMarker.inUse[oldMarker] = false;
                end
            end
        end
    end
end

function AutoMarker.markNameplates(withReset)
    if (AutoMarker.isLoaded()) then
        if (withReset) then
            AutoMarker.resetMarkersInUse();
        end

        for k, v in pairs(NameplateGetNamePlates()) do
            local unit = v["namePlateUnitToken"];
            AutoMarker.markMob(unit);
        end
    end
end

function AutoMarker.resetMarkersInUse()
    local inUse = {
        [8] = false,
        [7] = false,
        [6] = false,
        [5] = false,
        [4] = false,
        [3] = false,
        [2] = false,
        [1] = false,
    }

    state.AutoMarker.guids = {};
    state.AutoMarker.inUse = inUse;
end

function AutoMarker.COMBAT_LOG_EVENT_UNFILTERED(e)
    if (AutoMarker.isLoaded()) then
        local eventInfo = {CombatLogGetCurrentEventInfo()}
        local subEvent = eventInfo[2];
        if (subEvent == "UNIT_DIED") then
            local destGUID = eventInfo[8];
            local index = state.AutoMarker.guids[destGUID];
            if (index ~= nil) then
                state.AutoMarker.inUse[index] = false;
                state.AutoMarker.guids[destGUID] = nil;
            end
        end
    end
end

function AutoMarker.PLAYER_ENTERING_WORLD()
    AutoMarker.loadMarkers();
end

function AutoMarker.UPDATE_MOUSEOVER_UNIT()
    AutoMarker.markMob("mouseover");
end

function AutoMarker.ZONE_CHANGED_NEW_AREA()
    AutoMarker.loadMarkers();
end

state.AutoMarker = {
    guids = {},
    inUse = {},
    loaded = false,
    zone = nil,
    zoneNoPrio = nil,
}
AutoMarker.resetMarkersInUse();

oct.AutoMarker = AutoMarker;