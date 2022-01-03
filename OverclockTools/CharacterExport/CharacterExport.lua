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
    data["level"] = UnitLevel("player");
    data["race"] = UnitRace("player");
    data["realm"] = GetRealmName();
    data["sex"] = UnitSex("player");
    data["attunements"] = CharacterExport.buildAttunments();
    data["reputation"] = CharacterExport.buildReputation();
    data["items"] = CharacterExport.buildItems();
    data["professions"] = CharacterExport.buildProfessions();
    data["secondarySkills"] = CharacterExport.buildSecondarySkills();
    data["weaponSkills"] = CharacterExport.buildWeaponSkills();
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

    local hyjal = createAttune("Mount Hyjal", 1);
    bumpStep(hyjal, 10445);
    table.insert(attunements, hyjal);

    local bt = createAttune("Black Temple", 5);
    bumpStep(bt, 10705); -- Arcatraz
    bumpStep(bt, 10944); -- FLK
    bumpStep(bt, 10946); -- Alar
    bumpStep(bt, 10947); -- Rage Winterchill
    bumpStep(bt, 10985); -- Medallion / Attuned
    table.insert(attunements, bt);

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
        [990] = true, -- Scale of the Sands
        [1012] = true, -- Ashtongue Deathsworn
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

function CharacterExport.buildProfessions()
    local professions = {};
    local professionsStarted = false;
    local TradeSkillRecipes = oct.GetTradeSkillRecipes()
    local unitName = UnitName("player");

    for i=1,GetNumSkillLines() do
        local info = {GetSkillLineInfo(i)}
        if (info[2] == 1) then
            professionsStarted = info[1] == "Professions";
        elseif (professionsStarted) then
            local profession = {
                ["name"] = info[1],
                ["currentLevel"]  = info[4],
                ["maxLevel"] = info[7],
                ["recipes"] = {},
            }

            if (profession["maxLevel"] < 375) then
                profession["maxLevel"] = 375;
            end

            if (TradeSkillRecipes[unitName] ~= nil and TradeSkillRecipes[unitName][profession["name"]] ~= nil) then
                profession["recipes"] = TradeSkillRecipes[unitName][profession["name"]];
            end

            table.insert(professions, profession);
        end
    end

    return professions;
end

function CharacterExport.buildSecondarySkills()
    local secondarySkills = {};
    local secondarySkillsStarted = false;

    for i=1,GetNumSkillLines() do
        local info = {GetSkillLineInfo(i)}
        if (info[2] == 1) then
            secondarySkillsStarted = info[1] == "Secondary Skills";
        elseif (secondarySkillsStarted) then
            local secondarySkill = {
                ["name"] = info[1],
                ["currentLevel"]  = info[4],
                ["maxLevel"] = info[7]
            }

            if (secondarySkill["name"] == "Riding") then
                secondarySkill["maxLevel"] = 300;
            elseif (secondarySkill["maxLevel"] < 375) then
                secondarySkill["maxLevel"] = 375;
            end

            table.insert(secondarySkills, secondarySkill);
        end
    end

    return secondarySkills;
end

function CharacterExport.buildWeaponSkills()
    local weaponSkills = {};
    local weaponSkillsStarted = false;

    for i=1,GetNumSkillLines() do
        local info = {GetSkillLineInfo(i)}
        if (info[2] == 1) then
            weaponSkillsStarted = info[1] == "Weapon Skills";
        elseif (weaponSkillsStarted) then
            local weaponSkill = {
                ["name"] = info[1],
                ["currentLevel"]  = info[4],
                ["maxLevel"] = info[7]
            }

            table.insert(weaponSkills, weaponSkill);
        end
    end

    return weaponSkills;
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
                local itemFound = false;
                for k, sItem in ipairs(items) do
                    if (item.id == sItem.id) then
                        itemFound = true;
                        sItem.copies = sItem.copies + 1;
                    end
                end

                if (not itemFound) then
                    table.insert(items, item);
                end
            end
        end
    end
end

function CharacterExport.buildBank(items)
    local bankItems = oct.GetBankItems();
    local unitName = UnitName("player");

    if (bankItems[unitName] ~= nil) then
        for k, item in ipairs(bankItems[unitName]) do
            local itemFound = false;
            for k, sItem in ipairs(items) do
                if (item.id == sItem.id) then
                    itemFound = true;
                    sItem.copies = sItem.copies + 1;
                end
            end

            if (not itemFound) then
                item.copies = 1;
                table.insert(items, item);
            end
        end
    end
end

function CharacterExport.buildGear(items)
    for slot=1,19 do
        local itemId = GetInventoryItemID("player", slot);
            local item = CharacterExport.parseItemIfGear(itemId)

            if (item ~= nil) then
                local itemFound = false;
                for k, sItem in ipairs(items) do
                    if (item.id == sItem.id) then
                        itemFound = true;
                        sItem.copies = sItem.copies + 1;
                    end
                end

                if (not itemFound) then
                    table.insert(items, item);
                end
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
    local levelRequired = itemInfo[5];
    local unparsedSlot = itemInfo[9];
    local slot = getglobal(CharacterExport.parseSlot(itemInfo[9]));
    local quality = getglobal("ITEM_QUALITY%d_DESC", itemInfo[4]);
    local item = {
        ["id"] = itemId,
        ["copies"] = 1,
        ["name"] = name,
        ["levelRequired"] = levelRequired,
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