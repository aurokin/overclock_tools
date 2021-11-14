local oct = OverclockTools;
local Utility = oct.Utility;
local wa = {};

function wa.SendData(data, where)
    if (data ~= nil) then
        local Comm = LibStub:GetLibrary("AceComm-3.0")
        local LibDeflate = LibStub:GetLibrary("LibDeflate")
        local LibSerialize = LibStub("LibSerialize")
        
        local serialized = LibSerialize:Serialize(data)
        local compressed = LibDeflate:CompressDeflate(serialized)
        local encoded = LibDeflate:EncodeForWoWAddonChannel(compressed)

        local to = nil;
        if (UnitInRaid("player") and where == "RAID") then
            to = where;
        end

        if (UnitInParty("player") and where == "PARTY") then
            to = where;
        end

        if (to ~= nil) then
            Comm:SendCommMessage("OVERCLOCK_WA", encoded, to);
        end
    end
end

function wa.SaveData(key, data, sDate)
    if (key ~= nil and data ~= nil) then
        local allData = oct.GetWeakAurasSaved();
        allData[key] = data;

        if (sDate ~= nil) then
            local dateKey = string.format("%s_date", key);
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

oct.WeakAuras = wa;