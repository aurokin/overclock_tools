local oct = OverclockTools;
local Utility = oct.Utility;
local CharacterExport = {};

-- https://wowpedia.fandom.com/wiki/World_of_Warcraft_API

-- Items
-- https://wowpedia.fandom.com/wiki/API_GetContainerItemID
-- https://wowpedia.fandom.com/wiki/API_GetItemInfo
-- https://wowpedia.fandom.com/wiki/API_GetInventoryItemID
-- https://wowpedia.fandom.com/wiki/InventorySlotId

-- Bank
-- https://wowpedia.fandom.com/wiki/BAG_UPDATE
-- https://wowpedia.fandom.com/wiki/BANKFRAME_OPENED
-- https://wowpedia.fandom.com/wiki/BANKFRAME_CLOSED

-- Reputation
-- https://wowpedia.fandom.com/wiki/API_GetFactionInfo

function CharacterExport.exportCharacter()
    local data = {};
    data["name"] = UnitName("player");
    data["class"] = UnitClass("player");
    data["attunements"] = CharacterExport.buildAttunments();
    data["reputation"] = CharacterExport.buildReputation();
    data["items"] = CharacterExport.buildItems();
    data["octVersion"] = oct.Constants.Version;

    -- print(Utility.EncodeJson(data));

    return data;
end

function CharacterExport.buildAttunments()
    local attunements = {};

    local createAttune = function(name, totalSteps)
        local t = {};
        t["name"] = name;
        t["currentStep"] = 0;
        t["totalSteps"] = totalSteps
        return t;
    end

    local bumpStep = function(t, id)
        if (C_QuestLog.IsQuestFlaggedCompleted(id)) then
            t["currentStep"] = t["currentStep"] + 1;
        end

        return t;
    end

    local karazhan = createAttune("Karazhan", 1);
    bumpStep(karazhan, 9837);
    table.insert(attunements, karazhan);

    local ssc = createAttune("Serpentshrine Cavern", 1);
    bumpStep(ssc, 10901);
    table.insert(attunements, ssc);

    local tk = createAttune("Tempest Keep", 5)
    bumpStep(tk, 10883)
    bumpStep(tk, 10884)
    bumpStep(tk, 10885)
    bumpStep(tk, 10886)
    bumpStep(tk, 10888)
    table.insert(attunements, tk);

    return attunements;
end

function CharacterExport.buildReputation()
    local reputation = {};
    local validReputations = {
        [942] = true, -- Cenarion Expedition
        [946] = true, -- Honor Hold
        [1011] = true, -- Lower City
        [935] = true, -- The Sha'tar
        [989] = true, -- Keepers of Time,
        [932] = true, -- The Aldor
        [934] = true, -- The Scryer
        [967] = true, -- The Violet Eye
    };

    for factionIndex = 1, GetNumFactions() do
        local factionInfo = {GetFactionInfo(factionIndex)}
        local repId = factionInfo[14];
        if (validReputations[repId] ~= nil) then
            local name = factionInfo[1];
            local standing = getglobal("FACTION_STANDING_LABEL" .. factionInfo[3]);
            local currentRep = factionInfo[6] - factionInfo[4];
            local maxRep = factionInfo[5] - factionInfo[4];

            local rep = {};
            rep["id"] = repId;
            rep["name"] = name;
            rep["standing"] = standing;
            rep["currentRep"] = currentRep;
            rep["maxRep"] = maxRep;

            table.insert(reputation, rep);
        end
    end

    return reputation;
end

function CharacterExport.buildItems()
    local items = {};
    CharacterExport.buildBags(items)
    CharacterExport.buildGear(items)
    CharacterExport.buildBank(items)
    return items;
end

function CharacterExport.buildBags(items)
    for bag=0,4 do
        for slot=1,22 do
            local itemId = GetContainerItemID(bag, slot);
            local item = CharacterExport.parseItemIfGear(itemId)

            if (item ~= nil) then
                table.insert(items, item);
            end
        end
    end
end

function CharacterExport.buildBank(items)
    local bankItems = oct.GetBankItems();
    for k, item in ipairs(bankItems) do
        table.insert(items, item);
    end
end

function CharacterExport.buildGear(items)
    for slot=1,19 do
        local itemId = GetInventoryItemID("player", slot);
            local item = CharacterExport.parseItemIfGear(itemId)

            if (item ~= nil) then
                table.insert(items, item);
            end
    end
end

function CharacterExport.parseItemIfGear(itemId)
    if (itemId ~= nil) then
        local itemInfo = {GetItemInfo(itemId)};
        if (itemInfo[9] ~= "") then
            local item = CharacterExport.parseItem(itemInfo, itemId)
            return item;
        end
    end

    return nil;
end

function CharacterExport.parseItem(itemInfo, itemId)
    local name = itemInfo[1];
    local unparsedSlot = itemInfo[9];
    local slot = getglobal(CharacterExport.parseSlot(itemInfo[9]));
    local quality = getglobal("ITEM_QUALITY%d_DESC", itemInfo[4]);
    local item = {
        ["id"] = itemId,
        ["name"] = name,
        ["slot"] = slot,
        ["quality"] = quality,
    };
    return item;
end

function CharacterExport.parseSlot(slot)
    if (slot == "INVTYPE_RANGEDRIGHT") then
        return "INVTYPE_RANGED";
    end

    return slot;
end

oct.CharacterExport = CharacterExport;