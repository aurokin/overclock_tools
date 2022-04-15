local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;

local format = format;
local GetSpellInfo, GetTime = GetSpellInfo, GetTime;
local UnitName, UnitIsUnit = UnitName, UnitIsUnit;

local logicId = "OCT_TankCDTracker";
local logicName = "OCT Tank CD Tracker";
local logicVersion = 1;

local tankCDTracker = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

function tankCDTracker.resetState(env, wagoVersion)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = tankCDTracker;
    end

    env.spells = {
        [13241] = 5, -- "Goblin Sapper Charge"
        [30486] = 5, -- "Super Sapper Charge"
        [28508] = 15, -- "Destruction"
        [51953] = 20, -- Dark Iron Pipeweed
        [35163] = 20, -- Blessing of the Silver Crescent
        [43712] = 20, -- Mojo Madness
        [31884] = 20, -- Avenging Wrath
        [35166] = 20, -- Lust for Battle
        [51955] = 20, -- Dire Drunkard
        [43716] = 20, -- Call of the Berserker
        [40396] = 20, -- Fel Infusion
        [28507] = 15, -- Haste Potion
    }
    
    env.icon = {
        [30486] = 133035,
    }
end

function tankCDTracker.trigger(env, s, e, ...)
    -- UNIT_SPELLCAST_SUCCEEDED:group
    if (e == "UNIT_SPELLCAST_SUCCEEDED" and env.loaded) then
        local unit = select(1, ...);
        local spellId = select(3, ...);
        local duration = env.spells[spellId];
        if (duration and (unit == "player" or not UnitIsUnit(unit, "player"))) then
            local name = UnitName(unit);
            if (OverclockTools.State.SpecSync["TANK"][name] ~= nil) then
                local key = env.logic.getKey(name, spellId);
                local icon = env.logic.getIcon(env, spellId);
                local colorName = util.ColorName(name);
                
                if (colorName ~= "") then
                    name = util.Utf8Sub(colorName, 10 + env.config.charLimit);
                else
                    name = util.Utf8Sub(name, env.config.charLimit);
                end
                
                s[key] = {
                    show = true,
                    changed = true,
                    progressType = "timed",
                    expirationTime = GetTime() + duration,
                    duration = duration,
                    autoHide = true,
                    icon = icon,
                    name = name,
                    spellId = spellId
                }
                
                return true;
            end
        end
    end 
end

tankCDTracker.getIcon = function(env, spellId)
    if (env.icon[spellId] == nil) then
        local _, _, icon = GetSpellInfo(spellId);
        if (icon ~= nil) then
            env.icon[spellId] = icon; 
        end
    end
    
    return env.icon[spellId];
end

tankCDTracker.getKey = function(name, spellId)
    return format("%s-%d", name, spellId);
end

wa.RegisterLogic(tankCDTracker);