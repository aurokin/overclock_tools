local oct = OverclockTools;
local util = oct.Utility;

local autoMarkerJsonStr = '{"334":{"18806":[7,4],"20031":[2,5,6],"20032":[3,2],"20033":[4,5],"20034":[7,6],"20036":[3,4,2],"20037":[7,4,3,2],"20039":[7,6,5,4],"20041":[7,2],"20042":[6,5],"20047":[7,4],"20048":[2,3],"20049":[5,6],"20052":[3,4]}}';
local function buildMarkerDb()
    local markersByZone = util.Json.DecodeJson(autoMarkerJsonStr);
    local converted = {};
    local convertedNoPrio = {};
    for zoneId, mobInfo in pairs(markersByZone) do
        local convertedMobs = {};
        local convertedMobsNoPrio = {};
        for mobId, markers in pairs(mobInfo) do
            local id = tonumber(mobId);
            convertedMobs[id] = markers;
            convertedMobsNoPrio[id] = {}

            for k, i in ipairs(markers) do
                convertedMobsNoPrio[id][i] = true;
            end
        end

        local zId = tonumber(zoneId);
        converted[zId] = convertedMobs;
        convertedNoPrio[zId] = convertedMobsNoPrio;
    end

    local tbl = {
        markers = converted,
        markersNoPrio = convertedNoPrio,
    }
    oct.AutoMarker.MarkersByZone = tbl;
end

buildMarkerDb();