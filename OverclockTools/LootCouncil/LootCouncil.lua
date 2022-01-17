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
        responses = {
            mainSpec = {},
            minorUpgrade = {},
            offSpec = {},
            pass = {},
        }
    }

    -- Emit Item, If Not In Group Set Locally [With Session Key]
end

function lcl.SetAdditionalItem(item)

end

function lcl.SetSession(session)
    opt.SetLootCouncilSession(session);
    state.LootCouncil.Logic.CurrentSession = session.key;
end


oct.LootCouncil = LootCouncil;