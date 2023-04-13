local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;

local LibStub = LibStub;
local tonumber, type = tonumber, type;
local GetTime, PlaySoundFile = GetTime, PlaySoundFile;

local logicId = "OCT_Alerts";
local logicName = "OCT Alerts";
local logicVersion = 1;

local alerts = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
};

function alerts.resetState(env, wagoVersion, soundOverrides)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = alerts;
    end

    env.lastSound = GetTime();
    env.soundOverrides = {};
    if (soundOverrides ~= nil) then
        env.soundOverrides = soundOverrides;
    end
end

function alerts.trigger(env, s, e, msg, icon, time, sound, options, isIcon)
    local isAlert = e == "OCT_REMOTE_ALERT_SHOW" or e == "OCT_ALERT_SHOW";

    if (e == "OCT_REMOTE_ALERT_SHOW" and msg ~= nil and type(msg) == "table") then
        local data = msg;
        msg = data["msg"];
        icon = data["icon"];
        time = data["length"];
        sound = data["sound"];
        options = data["options"];
    end

    if (isAlert and msg ~= nil and icon ~= nil and time ~= nil) then
        local color = nil;
        if (options ~= nil and options.color ~= nil) then
            color = options.color; 
        end

        order = 1;
        if (isIcon) then
            order = 2;
        end
        
        s[msg] = {
            show = true,
            changed = true,
            name = msg,
            progressType = "timed",
            duration = time,
            icon = icon,
            color = color,
            sound = sound,
            expirationTime = GetTime() + time,
            autoHide = true,
            icon = icon,
            order = order,
        } 
        
        return true;
    elseif (e == "OCT_ALERT_HIDE" and msg ~= nil and s[msg] ~= nil) then
        s[msg] = {
            show = false,
            changed = true,
        }

        return true;
    end
end

function alerts.onShow(env) 
    if (env.state ~= nil) then
        if (env.state.sound ~= nil and env.config.sound) then
            local sound = env.state.sound;
            local msg = env.state.name;

            local overrideSound = env.soundOverrides[msg];
            if (overrideSound ~= nil) then
                sound = overrideSound;
            end

            local path = "";
            local numSound = tonumber(sound);
            if (numSound ~= nil) then
                path = numSound;
            else
                path = LibStub("LibSharedMedia-3.0"):Fetch("sound", sound);
            end

            local now = GetTime();
            if (env.lastSound ~= nil and env.lastSound + 1 < now) then
                env.lastSound = now;
                PlaySoundFile(path, "Master"); 
            end
        end
        
        local region = WeakAuras.GetRegion(env.id, env.cloneId);
        if (env.state.color ~= nil and region ~= nil and env.config.color) then
            local color = env.state.color;
            region:Color(color.r, color.g, color.b, color.a);
        end
    end
end

wa.RegisterLogic(alerts);