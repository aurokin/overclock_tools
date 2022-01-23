local oct = OverclockTools;
local opt = OverclockTools.Options;
local state = oct.State;
local util = oct.Utility;

state.LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {
        CurrentSession = nil,
        IsAdvisor = nil,
        StoredItems = {},
    },
}

local LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {},
}
local lcl = LootCouncil.Logic;

function lcl.AddItem(itemLink)
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
    if (type(itemLink) == "string" and type(session) == "table") then
        local linkSplit = { strsplit(":", itemLink) } ;

        local strId = linkSplit[2];
        local id = nil;
        if (type(strId) == "string") then
            id = tonumber(strId);
        end

        if (type(id) == "number" and id ~= 0) then
            lcl.CreateItem(session, id);
        end
    end
end

function lcl.Combat(active)
    if (active) then
        LootCouncil.PromptFrame.ReleaseFrame();
    else
        LootCouncil.PromptFrame.ShowFrame();
    end
end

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

function lcl.CreateItem(session, itemId)
    local itemNum = session.itemNum + 1;
    session.itemNum = itemNum;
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
            all = {},
        }
    }

    -- Emit Item, If Not In Group Set Locally [With Session Key]
    local data = {
        id = "LC_NEW_ITEM",
        module = "LC",
        sessionKey = session.key,
        item = i,
    }

    opt.SetLootCouncilSession(session);
    if (UnitInParty("player")) then -- In Group
        oct.Modules.Comms.SendData(data, "GROUP");
    end
end

function lcl.DeleteSession()
    local key = state.LootCouncil.Frame.ExportSessionKey;
    if (key ~= nil and key ~= state.LootCouncil.Logic.CurrentSession) then
        opt.DeleteLootCouncilSession(key);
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

function lcl.DispatchChat(inputSplit)
    if (lcl.IsAdvisor()) then
        if (inputSplit[2] ~= nil and string.find(inputSplit[2], "item")) then
            lcl.AddItem(inputSplit[2]);
        else
            oct.LootCouncil.Frame.ShowFrame();
        end
    else
        oct:Print("Loot Council -> Insufficient Permissions");
    end
end

function lcl.EndSession(data)
    if (type(data) == "table" and state.LootCouncil.Logic.CurrentSession == data.sessionKey) then
        -- Ending Here
        -- Re Render LC Window Here If Open
        state.LootCouncil.Logic.CurrentSession = nil;
        LootCouncil.Frame.RefreshFrame();
    end
end

function lcl.IsAdvisor()
    local isAdvisor = state.LootCouncil.Logic.IsAdvisor;
    if (isAdvisor ~= nil) then
        return isAdvisor;
    end

    local guildName, guildRankName, guildRank = GetGuildInfo("player");

    isAdvisor = guildName == "Overclock" and guildRank <= 2;
    state.LootCouncil.Logic.IsAdvisor = isAdvisor;

    return isAdvisor;
end

function lcl.SendEndSession()
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
    if (type(session) == "table") then
        local data = {
            id = "LC_END_SESSION",
            module = "LC",
            sessionKey = session.key,
        }

        oct.Modules.Comms.SendData(data, "GROUP");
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

        if (item ~= nil and index ~= nil) then
            session.items[index].hasResponsed = true;

            -- Emit Response, If Not In Group Set Locally [With Session Key]
            if (UnitInParty("player")) then -- In Group
                local data = {
                    id = "LC_ITEM_RESPONSE",
                    module = "LC",
                    sessionKey = session.key,
                    itemKey = item.key,
                    action = action,
                };

                oct.Modules.Comms.SendData(data, "GROUP");
            end
        end
    end
end

function lcl.ProcessSyncRequest(data)
    if (type(data) == "table" and type(data.session) == "table") then
        local pName = UnitName("player");
        local session = data.session;
        local oldSession = opt.GetLootCouncilSessionByKey(session.key);
        lcl.SetSession(session);

        -- if (type(oldSession) == "table") then
        --     for i, item in ipairs(session.items) do
        --         local hasResponded = item.responses.all[pName] ~= nil;

        --         if (not hasResponded) then
        --             item.hasResponsed = false;
        --             lcl.SetAdditionalItem({ sessionKey = session.key, item = item});
        --         end
        --     end

        --     state.LootCouncil.Logic.StoredItems = {};
        -- else
            for k, item in ipairs(state.LootCouncil.Logic.StoredItems) do
                local index = nil;
                local responses = nil;
                for i, obj in ipairs(session.items) do
                    if (obj.key == item.key) then
                        index = i;
                        responses = obj.responses;
                        break;
                    end
                end
                
                if (index ~= nil) then
                    table.remove(session.items, index);
                    item.responses = responses;
                end
    
                lcl.SetAdditionalItem({ sessionKey = session.key, item = item})
            end
    
            state.LootCouncil.Logic.StoredItems = {};
        -- end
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

function lcl.SendSyncRequest(sessionKey, sender, item)
    table.insert(state.LootCouncil.Logic.StoredItems, item);
    local data = {
        id = "LC_SYNC_REQUEST",
        module = "LC",
        sessionKey = sessionKey,
    }

    oct.Modules.Comms.SendData(data, "WHISPER", nil, sender);
end

function lcl.SendSync()
    local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
    if (type(session) == "table") then
        local data = {
            id = "LC_SYNC_RESPONSE",
            module = "LC",
            sessionKey = session.key,
            session = session,
        }

        if (UnitInParty("player")) then -- In Group
            oct.Modules.Comms.SendData(data, "GROUP");
        end
    end
end

function lcl.SetAdditionalItem(data, sender)
    if (type(data) == "table" and type(data.item) == "table") then
        local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
        if (type(session) == "table" and data.sessionKey == session.key) then
            -- Set Item
            table.insert(session.items, data.item);
            session.itemNum = data.item.itemNum;
            opt.SetLootCouncilSession(session);
            local itemShell = Item:CreateFromItemID(data.item.itemId);
            itemShell:ContinueOnItemLoad(function()
                LootCouncil.PromptFrame.AddPromptFrame(data.item);
            end)
            
        elseif (sender ~= nil) then
            lcl.SendSyncRequest(data.sessionKey, sender, data.item);
            oct:Print("Received new loot council item but your session is not synced");
        end
    else
        oct:Print("Attempt to decode new loot council item but data appears invalid");
    end
end

function lcl.SetResponse(data, sender)
    if (type(data) == "table") then
        local session = opt.GetLootCouncilSessionByKey(state.LootCouncil.Logic.CurrentSession);
        if (type(session) == "table" and data.sessionKey == session.key) then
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

                local oldResponse = item.responses["all"][sender];
                if (oldResponse ~= nil) then
                    local index = nil;
                    for k, obj in ipairs(item.responses[category]) do
                        if (obj.name == sender) then
                            index = k;
                            break;
                        end
                    end
                    
                    if (index ~= nil) then
                        table.remove(item.responses[category], index);
                    end
                end

                table.insert(item.responses[category], { name = sender });
                item.responses["all"][sender] = category;

                session.items[index] = item;
            end
        else
            oct:Print("Received new loot council item but your session is not synced");
        end
    else
        oct:Print("Attempt to decode new loot council item but data appears invalid");
    end
end

function lcl.SetSession(session)
    -- Re Render LC Window If Open
    opt.SetLootCouncilSession(session);
    state.LootCouncil.Logic.CurrentSession = session.key;
    LootCouncil.Frame.RefreshFrame();
end

-- Sync Button
-- Sync On Item Send Working
-- Load Last Session On Reload -> Show Items You Didn't Respond To On Reload / Login
-- Test Mode

oct.LootCouncil = LootCouncil;