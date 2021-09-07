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

oct.WeakAuras = wa;