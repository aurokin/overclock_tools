local oct = OverclockTools;
local opt = OverclockTools.Options;
local state = oct.State;
local util = oct.Utility;

local format, gmatch, ipairs, strsplit, tonumber, tinsert, tremove, type = format, gmatch, ipairs, strsplit, tonumber, tinsert, tremove, type;
local GetGuildInfo, GetServerTime = GetGuildInfo, GetServerTime;
local UnitInParty, UnitName = UnitInParty, UnitName;
local TimerAfter = C_Timer.After;

state.LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {
        AskingForSync = false,
        IsAdvisor = nil,
        LastSessionRequest = nil,
    },
}

local LootCouncil = {
    Frame = {},
    PromptFrame = {},
    Logic = {},
}
local lcl = LootCouncil.Logic;

function lcl.AddItem(itemLink)
    local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());
    if (type(itemLink) == "string" and type(session) == "table") then
        local linkSplit = { strsplit(":", itemLink) };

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
    local rawSessionName = state.LootCouncil.Frame.NewSessionName;
    if (type(rawSessionName) == "string") then
        local sessionName = util.TrimStr(rawSessionName);

        if (sessionName ~= "") then
            local serverTime = GetServerTime();

            local key = format("%s (%d)", sessionName, serverTime);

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
    end
end

function lcl.CreateItem(session, itemId)
    local itemNum = session.itemNum + 1;
    session.itemNum = itemNum;
    local serverTime = GetServerTime();

    local key = format("%d (%d - %d)", itemId, serverTime, itemNum);

    local i = {
        key = key,
        serverTime = serverTime;
        itemId = itemId,
        itemNum = itemNum,
        hasResponded = false,
        responses = {
            mainSpec = {},
            minorUpgrade = {},
            offSpec = {},
            pvp = {},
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
    if (key ~= nil and key ~= opt.GetLootCouncilCurrentSessionKey()) then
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
        lcl.DelaySyncRequest(data);
    elseif (data["id"] == "LC_SYNC_RESPONSE") then
        lcl.ProcessSyncRequest(data);
    end
end

function lcl.DispatchChat(inputSplit)
    if (lcl.IsAdvisor()) then
        if (inputSplit[2] ~= nil) then
            local itemsStr = inputSplit[2];
            for s in gmatch(itemsStr, "item[%-?%d:]+") do 
                lcl.AddItem(s);
            end

            return;
        end

        oct.LootCouncil.Frame.ShowFrame();
    else
        oct:Print("Loot Council -> Insufficient Permissions");
    end
end

function lcl.EndSession(data)
    if (type(data) == "table" and opt.GetLootCouncilCurrentSessionKey() == data.sessionKey) then
        -- Ending Here
        -- Re Render LC Window Here If Open
        opt.SetLootCouncilCurrentSessionKey(nil);
        LootCouncil.Frame.RefreshFrame();
        LootCouncil.PromptFrame.ReleaseFrame();
        state.LootCouncil.PromptFrame.activeItems = {};
        state.LootCouncil.PromptFrame.keys = {};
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

function lcl.LoadLastSession()
    local key = opt.GetLootCouncilCurrentSessionKey();

    if (type(key) == "string") then
        local session = opt.GetLootCouncilSessionByKey(key);

        if (type(session) == "table") then
            lcl.SetSession(session);

            for k, item in ipairs(session.items) do
                if (not item.hasResponded) then
                    lcl.ShowItem(item);
                end
            end
        end
    end
end

function lcl.SendEndSession()
    local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());
    if (type(session) == "table") then
        local data = {
            id = "LC_END_SESSION",
            module = "LC",
            sessionKey = session.key,
        }

        if (UnitInParty("player")) then
            oct.Modules.Comms.SendData(data, "GROUP");
        else
            lcl.EndSession(data);
        end
    end
end

function lcl.SendItemResponse(key, action)
    local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());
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
            session.items[index].hasResponded = true;

            -- Emit Response, If Not In Group Set Locally [With Session Key]
            if (item.itemId ~= 6220) then -- In Group
                local data = {
                    id = "LC_ITEM_RESPONSE",
                    module = "LC",
                    sessionKey = session.key,
                    itemKey = item.key,
                    action = action,
                };
                if (UnitInParty("player")) then
                    oct.Modules.Comms.SendData(data, "GROUP");
                else
                    lcl.SetResponse(data, util.GetPlayerName());
                end
            end
        end
    end
end

function lcl.DelaySyncRequest(data)
    local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());
    if (type(data) == "table" and type(session) == "table") then
        local key = data.sessionKey;
        if (key ~= nil) then
            if (session.key == data.sessionKey) then
                local now = GetTime();
                state.LootCouncil.Logic.LastSessionRequest = now;
                TimerAfter(1.5, function()
                    OverclockTools.LootCouncil.Logic.ResponseToSyncRequest(now);
                end)
            end
        end
    end
end

function lcl.ProcessSyncRequest(data)
    if (type(data) == "table" and type(data.session) == "table" and (state.LootCouncil.Logic.AskingForSync or data.force)) then
        state.LootCouncil.Logic.AskingForSync = false;
        local pName = UnitName("player");
        local session = data.session;
        lcl.SetSession(session);

        for i, item in ipairs(session.items) do
            local hasResponded = item.responses.all[pName] ~= nil;

            if (not hasResponded) then
                item.hasResponded = false;
                lcl.ShowItem(item);
            end
        end
    end
end

function lcl.ResponseToSyncRequest(syncTime)
    if (state.LootCouncil.Logic.LastSessionRequest ~= nil and state.LootCouncil.Logic.LastSessionRequest == syncTime) then
        local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());
        if (type(session) == "table") then
            local data = {
                id = "LC_SYNC_RESPONSE",
                module = "LC",
                sessionKey = session.key,
                session = session,
                force = false,
            }
            state.LootCouncil.Logic.LastSessionRequest = nil;

            oct.Modules.Comms.SendData(data, "GROUP");
        end
    end
    
end

function lcl.SendSyncRequest(sessionKey, sender)
    state.LootCouncil.Logic.AskingForSync = true;
    local data = {
        id = "LC_SYNC_REQUEST",
        module = "LC",
        sessionKey = sessionKey,
    }

    oct.Modules.Comms.SendData(data, "WHISPER", nil, sender);
end

function lcl.SendSync()
    local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());
    if (type(session) == "table") then
        local data = {
            id = "LC_SYNC_RESPONSE",
            module = "LC",
            sessionKey = session.key,
            session = session,
            force = true,
        }

        if (UnitInParty("player")) then -- In Group
            oct.Modules.Comms.SendData(data, "GROUP");
        end
    end
end

function lcl.SetAdditionalItem(data, sender)
    if (type(data) == "table" and type(data.item) == "table") then
        local pName = UnitName("player");
        local session = opt.GetLootCouncilSessionByKey(opt.GetLootCouncilCurrentSessionKey());

        if (type(session) == "table" and data.sessionKey == session.key) then
            -- Set Item
            tinsert(session.items, data.item);
            session.itemNum = data.item.itemNum;
            opt.SetLootCouncilSession(session);

            lcl.ShowItem(data.item);
        elseif (sender ~= nil and sender ~= pName) then
            lcl.SendSyncRequest(data.sessionKey, sender);
            oct:Print("Received new loot council item but your session is not synced");
        end
    else
        oct:Print("Attempt to decode new loot council item but data appears invalid");
    end
end

function lcl.SetResponse(data, sender)
    if (type(data) == "table") then
        local session = opt.GetLootCouncilSessionByKey(data.sessionKey);
        if (type(session) == "table") then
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
                elseif (data.action == "PvP") then
                    category = "pvp";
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
                        tremove(item.responses[category], index);
                    end
                end

                tinsert(item.responses[category], { name = sender });
                item.responses["all"][sender] = category;

                session.items[index] = item;

                LootCouncil.Frame.RefreshExportFrame();
            end
        else
            util.DebugPrint("Received response for a different LC Session");
        end
    else
        oct:Print("Attempt to decode new loot council item but data appears invalid");
    end
end

function lcl.SetSession(session)
    -- Re Render LC Window If Open
    opt.SetLootCouncilSession(session);
    opt.SetLootCouncilCurrentSessionKey(session.key);
    state.LootCouncil.PromptFrame.activeItems = {};
    state.LootCouncil.PromptFrame.keys = {};
    LootCouncil.Frame.RefreshFrame();
end

function lcl.ShowItem(lcItem)
    local itemShell = Item:CreateFromItemID(lcItem.itemId);
    itemShell:ContinueOnItemLoad(function()
        LootCouncil.PromptFrame.AddPromptFrame(lcItem);
    end)
end

-- Check Box In LCFrame for automatically submitting loot when its put to roll

oct.LootCouncil = LootCouncil;