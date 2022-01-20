local oct = OverclockTools;
local opt = OverclockTools.Options;
local state = oct.State;
local util = oct.Utility;

state.LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {
        CurrentSession = nil,
    },
}

local LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {},
}
local lcl = LootCouncil.Logic;

function lcl.CreateSession()
    local sessionName = state.LootCouncil.Frame.NewSessionName;
    local serverTime = GetServerTime();

    local key = string.format("%s (%d)", sessionName, serverTime);

    local s = {
        key = key,
        name = sessionName,
        serverTime = serverTime,
        items = {},
        itemNum = 0,
    }

    -- Emit Session, If Not In Group Set Locally
    local data = {
        id = "LC_NEW_SESSION",
        module = "LC",
        session = s,
        sessionKey = key,
    };

    if (UnitInParty("player")) then -- In Group
        oct.Modules.Comms.SendData(data, "GROUP");
    end
end

function lcl.CreateItem(session)
    session.itemNum = session.itemNum + 1;
    local itemNum = session.itemNum;
    local itemId = 0;
    local serverTime = GetServerTime();

    local key = string.format("%d (%d - %d)", itemId, serverTime, itemNum);

    local i = {
        key = key,
        serverTime = serverTime;
        itemId = itemId,
        itemNum = itemNum,
        hasResponsed = false,
        responses = {
            mainSpec = {},
            minorUpgrade = {},
            offSpec = {},
            pass = {},
        }
    }

    -- Emit Item, If Not In Group Set Locally [With Session Key]
    local data = {
        id = "LC_NEW_ITEM",
        module = "LC",
        sessionKey = session.key,
        item = i,
    }

    if (UnitInParty("player")) then -- In Group
        oct.Modules.Comms.SendData(data, "GROUP");
    end
end

function lcl.SendItemResponse(key, action)
    local session = opt.GetLootCouncilSession();
    if (type(session) == "table") then
        local index = nil;
        local item = nil;

        for i, loopItem in ipairs(session.items) do
            if (loopItem.key == key) then
                index = i;
                item = loopItem;
                break;
            end
        end

        if (item ~= nil and i ~= nil) then
            session.items[i].hasResponsed = true;

            -- Emit Response, If Not In Group Set Locally [With Session Key]
            if (UnitInParty("player")) then -- In Group
                local data = {
                    id = "LC_ITEM_RESPONSE",
                    module = "LC",
                    sessionKey = session.key,
                    itemKey = item.key,
                    action = action,
                    oct.Modules.Comms.SendData(data, "GROUP"),
                }
            end
        end
    end
end

function lcl.SetAdditionalItem(data)
    if (type(data) == "table" and type(data.item) == "table") then
        local session = opt.GetLootCouncilSession();
        if (data.sessionKey == session.key) then
            -- Set Item
            table.insert(session.items, data.item);
            LootCouncil.PromptFrame.AddPromptFrame(data.item);
        else
            oct:Print("Received new loot council item but your session is not synced");
        end
    else
        oct:Print("Attempt to decode new loot council item but data appears invalid");
    end
end

function lcl.SetSession(session)
    opt.SetLootCouncilSession(session);
    state.LootCouncil.Logic.CurrentSession = session.key;
end

-- Sync Button
-- Process New Session
-- Process Sync Session
-- Process End Session
-- Report Back What Session You're On
-- If Sessions Don't Sync, Ask Sender For Their Session, WHISPER For Their Session -> That Player Whispers Back, Compare the two sessions, and take the newer session! This will require an unresolved item cache
-- Show Items You Didn't Respond To On Reload / Login
-- Store Item Responses As Objects To Eventually Add Comments
-- Test Mode
-- End Session

oct.LootCouncil = LootCouncil;