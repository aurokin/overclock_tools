local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local comms = oct.Modules.Comms;
local LocationHelper = {};

local GetTime, SendChatMessage = GetTime, SendChatMessage;

local locationHelperData = {
    ["id"] = "LOCATION_HELPER"
};
function LocationHelper.askForLocation()
    comms.SendData(locationHelperData, "PARTY");
end

function LocationHelper.emitLocation()
    local now = GetTime();
    if (state.LocationHelper.lastEmit == nil or state.LocationHelper.lastEmit + 3 < now) then
        SendChatMessage("{Star}{Star}{Star}" ,"PARTY");
        state.LocationHelper.lastEmit = now;
    end
end

state.LocationHelper = {
    lastEmit = nil,
}

oct.Modules.LocationHelper = LocationHelper;