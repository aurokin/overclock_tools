local oct = OverclockTools;
local state = oct.State;
local wa = oct.WeakAuras;
local SettingSync = {};

local UnitName = UnitName;

function SettingSync.GetInfoForId(id)
    if (id == "autoMarker") then
        local loaded = "No";
        if (state.AutoMarker.loaded) then
            loaded = "Yes";
        end

        return {
            ["id"] = id,
            ["name"] = "Auto Marker Enabled",
            ["version"] = 1,
            ["wagoVersion"] = loaded,
        }
    else
        return {
            ["id"] = id,
            ["name"] = id,
            ["version"] = 0,
            ["wagoVersion"] = nil,
        }
    end
    local info = { ["id"] = id, ["name"] = name, ["version"] = version, ["wagoVersion"] = wagoVersion };
end

function SettingSync.RequestInfoForSetting(id)
    if (id ~= nil) then
        local data = {
            ["id"] = "GET_OCT_SETTING",
            ["targetId"] = id,
        }
        wa.SendData(data, "GROUP", "OverclockTools")
    end
end

function SettingSync.SendInfoForSetting(id)
    local info = SettingSync.GetInfoForId(id);
    if (info == nil) then
        info = {
            ["id"] = id,
            ["name"] = id,
            ["version"] = 0,
            ["wagoVersion"] = nil,
        }
    end
    info["player"] = UnitName("player");

    local data = {
        ["id"] = "OCT_INFO_CHECK",
        ["info"] = info,
    }
    
    wa.SendData(data, "GROUP");
end

oct.Modules.SettingSync = SettingSync;