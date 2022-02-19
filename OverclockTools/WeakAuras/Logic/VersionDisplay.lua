local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;

local format, ipairs, sort, tinsert, type = format, ipairs, sort, tinsert, type;
local UnitName = UnitName;

local logicId = "OCT_VersionDisplay";
local logicName = "OCT Version Checker";
local logicVersion = 1;

local versionDisplay = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

function versionDisplay.resetState(env, targetId, targetName, wagoVersion)
    if (targetId == nil or type(targetId) ~= "string") then
        targetId = "";
    end

    if (targetName == nil or type(targetName) ~= "string") then
        targetId = "";
    end

    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = versionDisplay;
    end

    env.currentId = targetId;
    env.currentName = targetName;
    env.text = targetId;
    env.players = {};
    env.sortedPlayers = {};
end

function versionDisplay.addName(env, unit)
    local uName = UnitName(unit);
    local coloredName = util.ColorName(unit)
    env.players[uName] = {
        ["id"] = env.currentId,
        ["coloredName"] = coloredName,
        ["player"] = uName,
        ["version"] = 0,
        ["wagoVersion"] = nil,
    };

    tinsert(env.sortedPlayers, uName);
    sort(env.sortedPlayers);
end

function versionDisplay.addIfUnitExists(env, name)
    if (env["players"][name] ~= nil) then
        return true;
    end

    for unit in util.LoopGroup() do
        if (name == UnitName(unit)) then
            versionDisplay.addName(env, unit);
            return true;
        end
    end

    return false;
end

function versionDisplay.renderText(env)
    local text = format("%s\n", env.currentName);
    for k, name in ipairs(env.sortedPlayers) do
        local info = env.players[name];
        if (info ~= nil) then
            local version = info["version"];
            local wagoVersion = info["wagoVersion"];

            if (version == nil or version == 0) then
                text = format("%s%s (?)\n", text, info["coloredName"]);
            else
                if (wagoVersion == nil) then
                    wagoVersion = "?";
                end

                text = format("%s%s (%d - %s)\n", text, info["coloredName"], version, wagoVersion);
            end
        end
    end

    env.text = text;
end

function versionDisplay.newRequest(env, data)
    if (data ~= nil) then
        local id = data["id"];
        if (id ~= env.currentId) then
            versionDisplay.resetState(env, id, data["name"])
            for unit in util.LoopGroup() do
                versionDisplay.addName(env, unit);
            end
        end

        if (env.currentName == id) then
            env.currentName = data["name"];
        end

        if (versionDisplay.addIfUnitExists(env, data["player"])) then
            local pTbl = env.players[data["player"]];
            pTbl["version"] = data["version"];
            pTbl["wagoVersion"] = data["wagoVersion"];
        end

        versionDisplay.renderText(env);
    end
end

wa.RegisterLogic(versionDisplay);