local oct = OverclockTools;
local opt = OverclockTools.Options;
local state = oct.State;
local util = oct.Utility;

state.LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {
        CurrentSession = nil,
        StoredItems = {},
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

function lcl.Dispatch(data, sender)
    if (data["id"] == "LC_END_SESSION") then
        lcl.EndSession(data);
    elseif (data["id"] == "LC_NEW_SESSION") then
        lcl.SetSession(data.session);
    elseif (data["id"] == "LC_NEW_ITEM") then
        lcl.SetAdditionalItem(data, sender);
    elseif (data["id"] == "LC_ITEM_RESPONSE") then
        lcl.SetResponse(data, sender);
    elseif (data["id"] == "LC_SYNC_REQUEST") then
        lcl.ResponseToSyncRequest(data, sender);
    elseif (data["id"] == "LC_SYNC_RESPONSE") then
        lcl.ProcessSyncRequest(data);
    end
end

function lcl.EndSession(data)
    if (type(data) == "table" and state.LootCouncil.Logic.CurrentSession == data.sessionKey) then
        state.LootCouncil.Logic.CurrentSession = nil;
    end
end

function lcl.SendEndSession()
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
    if (type(session) == "table") then
        local data = {
            id = "LC_END_SESSION",
            module = "LC",
            sessionKey = session.key,
        }
    end
end

function lcl.SendItemResponse(key, action)
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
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
                }

                oct.Modules.Comms.SendData(data, "GROUP"),
            end
        end
    end
end

function lcl.ProcessSyncRequest(data)
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
    if (type(data) == "table" and type(data.session) == "table") then
        local session = data.session; 
        lcl.SetSession(session);

        for k, item in ipairs(state.LootCouncil.Logic.StoredItems) do
            lcl.SetAdditionalItem({ sessionKey = session.key, item = item})
        end

        state.LootCouncil.Logic.StoredItems = {};
    end
end

function lcl.ResponseToSyncRequest(data, sender)
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
    if (type(data) == "table" and type(session) == "table") then
        local key = data.sessionKey;
        if (key ~= nil) then
            if (session.key == data.sessionKey) then
                local data = {
                    id = "LC_SYNC_RESPONSE",
                    module = "LC",
                    sessionKey = session.key,
                    session = session,
                }

                oct.Modules.Comms.SendData(data, "WHISPER", nil, sender);
            end
        end
    end
end

function lcl.SendSyncRequest(sessionKey, sender)
    local data = {
        id = "LC_SYNC_REQUEST",
        module = "LC",
        sessionKey = session.key
    }

    oct.Modules.Comms.SendData(data, "WHISPER", nil, sender);
end

function lcl.SetAdditionalItem(data, sender)
    if (type(data) == "table" and type(data.item) == "table") then
        local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
        if (data.sessionKey == session.key) then
            -- Set Item
            table.insert(session.items, data.item);
            LootCouncil.PromptFrame.AddPromptFrame(data.item);
        elseif (sender ~= nil) then
            lcl.ProcessSyncRequest(data.sessionKey, sender);
            oct:Print("Received new loot council item but your session is not synced");
        end
    else
        oct:Print("Attempt to decode new loot council item but data appears invalid");
    end
end

function lcl.SetResponse(data, sender)
        if (type(data) == "table") then
            local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
            if (data.sessionKey == session.key) then
                -- Set Item
                local index = nil;
                local item = nil;

                for i, loopItem in ipairs(session.items) do 
                    if (data.itemKey == loopItem.key) then
                        index = i;
                        item = loopItem;
                        break;
                    end
                end

                if (index ~= nil and item ~= nil) then
                    local category = "mainSpec";
                    if (data.action == "Minor Upgrade") then
                        category = "minorUpgrade";
                    elseif (data.action == "Off Spec") then
                        category = "offSpec";
                    elseif (data.action == "Pass") then
                        category = "pass";
                    end

                    item.responses[category] = {
                        name = sender,
                    }

                    session.items[index] = item;
                end
            else
                oct:Print("Received new loot council item but your session is not synced");
            end
        else
            oct:Print("Attempt to decode new loot council item but data appears invalid");
        end
    end
end

function lcl.SetSession(session)
    opt.SetLootCouncilSession(session);
    state.LootCouncil.Logic.CurrentSession = session.key;
end

-- Start Button
-- End Button
-- Sync Button
-- Show Items You Didn't Respond To On Reload / Login
-- Test Mode

oct.LootCouncil = LootCouncil;