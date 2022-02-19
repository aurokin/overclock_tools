local oct = OverclockTools;
local Utility = oct.Utility;

local format = format;
local LibDeflate, LibSerialize, LibStub = LibDeflate, LibSerialize, LibStub;
local UnitInParty, UnitInRaid = UnitInParty, UnitInRaid;

local wa = {
    ["Logic"] = {}
};

function wa.isPresent()
    -- Stub swap would be more efficient, have table of empty fns, swap it in when WAs is present
    -- Maybe metatable?
    if (oct.Cache.WeakAurasIsPresent ~= nil) then
        return oct.Cache.WeakAurasIsPresent
    else
        oct.Cache.WeakAurasIsPresent = WeakAuras ~= nil;
        return oct.Cache.WeakAurasIsPresent;
    end
end

function wa.SendData(data, where, channel, player)
    if (data ~= nil) then
        if (channel == nil) then
            channel = "OVERCLOCK_WA"
        end

        local Comm = LibStub:GetLibrary("AceComm-3.0")
        local LibDeflate = LibStub:GetLibrary("LibDeflate")
        local LibSerialize = LibStub("LibSerialize")
        
        local serialized = LibSerialize:Serialize(data)
        local compressed = LibDeflate:CompressDeflate(serialized)
        local encoded = LibDeflate:EncodeForWoWAddonChannel(compressed)

        local to = nil;
        if (UnitInRaid("player") and (where == "RAID" or where == "GROUP")) then
            to = "RAID";
        elseif (UnitInParty("player") and (where == "PARTY" or where == "GROUP")) then
            to = "PARTY";
        end

        if (to ~= nil) then
            Comm:SendCommMessage(channel, encoded, to);
        end

        if (where == "WHISPER" and player ~= nil) then
            Comm:SendCommMessage(channel, encoded, where, player);
        end
    end
end

function wa.SaveData(key, data, sDate)
    if (key ~= nil and data ~= nil) then
        local allData = oct.GetWeakAurasSaved();
        allData[key] = data;

        if (sDate ~= nil) then
            local dateKey = format("%s_date", key);
            allData[dateKey] = sDate;
        end

        return true;
    end

    return false;
end

function wa.GetData(key)
    local allData = oct.GetWeakAurasSaved();
    if (key ~= nil and allData[key] ~= nil) then
        return allData[key];
    end
    return nil;
end

function wa.ResetRaid()
    local data = {
        ["id"] = "OCT_RAID_RESET",
        ["forced"] = true,
        ["logicVersion"] = 1,
    }
    -- Send Data
    wa.SendData(data, "RAID");
end

oct.WeakAuras = wa;