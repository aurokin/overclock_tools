local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local wa = oct.WeakAuras;
local AutoMarker = {};

function AutoMarker.getMarkerForId(id, unit)
    local markers = state.AutoMarker.zone[id];
    local markersNoPrio = state.AutoMarker.zoneNoPrio[id];
    if (markers == nil) then
        return nil;
    end

    local curMarker = GetRaidTargetIndex(unit);
    if (curMarker == 8 or (curMarker ~= nil and markersNoPrio[curMarker] ~= nil)) then
        -- Skull Marker or Already Marked With Proper Marker
        return nil;
    end

    for k, index in ipairs(markers) do
        if (not state.AutoMarker.inUse[index]) then
            return index;
        end
    end

    return nil;
end

function AutoMarker.isLoaded()
    return state.AutoMarker.loaded;
end

function AutoMarker.loadMarkers()
    local zoneId = C_Map.GetBestMapForUnit("player");

    AutoMarker.resetMarkersInUse();
    state.AutoMarker.guids = {};

    -- Manipulate Events should really happen here (Well UPDATE_MOUSEOVER_UNIT, and CLEU) (The others should happen based on enabled settings)
    -- It would be nice if modules could independently register and unregister events
    -- Event Registry Module Inc -> That will handle all Registering & Unregistering Events
    if (oct.GetAutoMarkerZone(zoneId)) then
        state.AutoMarker.zone = oct.AutoMarker.MarkersByZone.markers[zoneId];
        state.AutoMarker.zoneNoPrio = oct.AutoMarker.MarkersByZone.markersNoPrio[zoneId];
        state.AutoMarker.loaded = true;
    else
        state.AutoMarker.zone = nil;
        state.AutoMarker.zoneNoPrio = nil;
        state.AutoMarker.loaded = false;
    end
end

function AutoMarker.ManipulateEvents()
    local settings = oct.db.profile.AutoMarkerZones;
    local loadEvents = false;
    for zoneId, enabled in pairs(settings) do
        if (enabled) then
            loadEvents = true;
        end
    end

    -- Will need to be re-modeled later
    if (loadEvents) then
        oct:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED");
        oct:RegisterEvent("UPDATE_MOUSEOVER_UNIT");
        oct:RegisterEvent("ZONE_CHANGED_NEW_AREA");
    else
        oct:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED");
        oct:UnregisterEvent("UPDATE_MOUSEOVER_UNIT");
        oct:UnregisterEvent("ZONE_CHANGED_NEW_AREA");
    end

    AutoMarker.loadMarkers()
end

function AutoMarker.markMob(unit)
    if (AutoMarker.isLoaded()) then
        local id = util.getNpcIdFromUnit(unit)

        if (id ~= 0) then
            local index = AutoMarker.getMarkerForId(id, unit)

            if (index ~= nil) then
                local guid = UnitGUID("mouseover");
                state.AutoMarker.inUse[index] = true;
                state.AutoMarker.guids[guid] = index;
                SetRaidTarget(unit, index);
            end
        end
    end
end

function AutoMarker.resetMarkersInUse()
    local inUse = {
        [7] = false,
        [6] = false,
        [5] = false,
        [4] = false,
        [3] = false,
        [2] = false,
    }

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