local oct = OverclockTools;
local opt = OverclockTools.Options;
local state = oct.State;
local util = oct.Utility;

local LibStub, LibSerialize, LibDeflate = LibStub, LibSerialize, LibDeflate;
local UnitInParty, UnitInRaid = UnitInParty, UnitInRaid;

local Comms = {};

function Comms.SendData(data, where, channel, player)
    if (data ~= nil) then
        if (channel == nil) then
            channel = "OverclockTools"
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

oct.Modules.Comms = Comms;