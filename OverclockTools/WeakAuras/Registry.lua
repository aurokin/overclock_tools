local oct = OverclockTools;
local constants = oct.Constants;
local wa = oct.WeakAuras;

local UnitName = UnitName;

oct.Cache.WeakAurasRegistry = {};
oct.Cache.LogicRegistry = {};
local registry = oct.Cache.WeakAurasRegistry;
local logicRegistry = oct.Cache.LogicRegistry;


function wa.RegisterWA(id, name, version, wagoVersion)
    if (id ~= nil and name ~= nil and version ~= nil) then
        registry[id] = {
            ["id"] = id,
            ["name"] = name,
            ["version"] = version,
            ["wagoVersion"] = wagoVersion;
        }

        return true;
    end

    return false;
end
wa.RegisterWA("OCT_ADDON", "OverclockTools", constants.Version, constants.VersionName);

function wa.GetInfoForWA(id)
    -- Returns nil when empty
    return registry[id];
end

function wa.RequestInfoForWA(id)
    local data = {
        ["id"] = "GET_OCT_INFO",
        ["targetId"] = id,
    }
    wa.SendData(data, "GROUP", "OverclockTools")
end

function wa.SendInfoForWA(id)
    local info = wa.GetInfoForWA(id);
    if (info == nil) then
        info = {
            ["id"] = id,
            ["name"] = id,
            ["version"] = 0,
            ["wagoVersion"] = nil,
        }
    end

    -- Should Be Cached
    info["player"] = UnitName("player");

    local data = {
        ["id"] = "OCT_INFO_CHECK",
        ["info"] = info,
    }
    
    wa.SendData(data, "GROUP");
end

function wa.RegisterLogic(logic)
    if (logic ~= nil) then
        logicRegistry[logic.name] = {
            ["id"] = logic.id,
            ["name"] = logic.name,
            ["version"] = logic.version,
        }

        wa.Logic[logic.id] = logic;

        return true;
    end

    return false;
end

function wa.GetInfoForLogic(name)
    return logicRegistry[name];
end

function wa.GetLogicById(id)
    return wa.Logic[id];
end

function wa.PrintRegisteredLogic()
    for name, info in pairs(logicRegistry) do
        print(string.format("%s (%s) - v%d", name, info.id, info.version));
    end
end