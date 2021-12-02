local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;
local specSync = oct.SpecSync;

local logicId = "OCT_AutoPromote";
local logicName = "OCT Auto Promote";
local logicVersion = 1;

local autoPromote = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

function autoPromote.resetState(env, wagoVersion)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = autoPromote;
    end
end

-- OCT_SPEC_SYNC_UPDATE
function autoPromote.trigger(env, e, ...)
    -- Need To Check If In Raid and Can Promote
    if (e == "OCT_SPEC_SYNC_UPDATE" and UnitInRaid("player")) then
        local name, data = select(1, ...);
        if (name ~= nil and data ~= nil) then
            for unit in pairs(util.LoopGroup()) do
                local uName = UnitName(unit);
                if (uName == name) then
                    local role = data["role"];
                    if (specSync.roles["TANK"] == role) then
                        -- Promote To Tank ?? Doesn't Seem To Be Lua Fn
                        -- https://wowpedia.fandom.com/wiki/API_UnitSetRole Doesn't Seem To Work
                        PromoteToAssistant(unit);
                    elseif (specSync.roles["HEALER"] == role)
                        PromoteToAssistant(unit);
                    end
                end
            end
        end
    -- Need To Run On Login (Scan Entire State, Maybe Not Because Syncs Will Come In)
    -- Need To Run On Convert To Raid (Scan Entire State)
    -- Need To Run When Promoted To Lead Or Assist (Scan Entire State)
    end
end

wa.RegisterLogic(autoPromote);