local oct = OverclockTools;
local data = oct.Data;
local raids = data.Raids;
local opt = oct.Options;

local pairs = pairs;
local strfind = strfind;
local GetInstanceInfo, GetLootRollItemLink, RollOnLoot = GetInstanceInfo, GetLootRollItemLink, RollOnLoot;

data.AutoLoot = {};
data.AutoLoot.DifficultyIds = {
    [1] = true,
    [3] = true,
    [4] = true,
    [9] = true,
    [148] = true,
    [173] = true,
    [174] = true,
    [176] = true,
}
data.AutoLoot.MiscItems = {
    -- Strat
    ["Frayed Abomination Stitching"] = true,
    -- BWL
    ["Hourglass Sand"] = true,
    ["Elementium Ore"] = true,
    -- AQ40
    ["Stone Scarab"] = true,
    ["Bone Scarab"] = true,
    ["Bronze Scarab"] = true,
    ["Clay Scarab"] = true,
    ["Crystal Scarab"] = true,
    ["Gold Scarab"] = true,
    ["Silver Scarab"] = true,
    ["Ivory Scarab"] = true,
    ["Idol of Death"] = true,
    ["Idol of Life"] = true,
    ["Idol of Night"] = true,
    ["Idol of Rebirth"] = true,
    ["Idol of Strife"] = true,
    ["Idol of the Sage"] = true,
    ["Idol of the Sun"] = true,
    ["Idol of War"] = true,
    ["Greater Scarab Coffer Key"] = true,
    -- Naxx
    ["Wartorn Cloth Scrap"] = true,
    ["Wartorn Chain Scrap"] = true,
    ["Wartorn Plate Scrap"] = true,
    ["Wartorn Leather Scrap"] = true,
    ["Word of Thawing"] = true,
    -- TBC
    ["Mark of the Illidari"] = true,
    -- T6
    ["Heart of Darkness"] = true,
    ["Empyrean Sapphire"] = true,
    ["Pyrestone"] = true,
    ["Lionseye"] = true,
    ["Seaspray Emerald"] = true,
    ["Shadowsong Amethyst"] = true,
    ["Crimson Spinel"] = true,
    -- SWP
    ["Sunmote"] = true,
};

local AutoLoot = {};

function AutoLoot.ManipulateEvents()
    local passOnLoot = opt.GetAutoLoot();
    local miscLootEnabled = AutoLoot.MiscLootEnabled();

    local _, _, difficulty = GetInstanceInfo();
    -- https://wowpedia.fandom.com/wiki/DifficultyID (10 Man Raid, 25 Man Raid, 40 Man Raid)
    -- Difficulty 148 (20 Man), Difficulty 173 (Normal Dungeon), Difficutly 174 (Heroic Dungeon)
    -- or difficulty == 148 or difficulty == 173 or difficulty 174 
    local isProperZone = data.AutoLoot.DifficultyIds[difficulty] == true;
    local isEnabled = passOnLoot or miscLootEnabled;

    local loadEvents = isEnabled and isProperZone;

    -- Will need to be re-modeled laterw
    if (loadEvents) then
        oct:RegisterEvent("START_LOOT_ROLL");
    else
        oct:UnregisterEvent("START_LOOT_ROLL");
    end
end

function AutoLoot.MiscLootEnabled()
    return opt.GetAutoLootMisc() ~= "nothing";
end

function AutoLoot.Roll(id)
    local itemLink = GetLootRollItemLink(id)

    local found = false;
    for itemName, _ in pairs(data.AutoLoot.MiscItems) do
        if strfind(itemLink, itemName) then
            found = true;
        end
    end

    local roll = 0;
    if (found) then
        if (AutoLoot.MiscLootEnabled()) then
            if (opt.GetAutoLootMisc() == "need") then
                roll = 1;
            end

            RollOnLoot(id, roll);
        end
    elseif (opt.GetAutoLoot()) then
        RollOnLoot(id, roll);
    end
end

function AutoLoot.START_LOOT_ROLL(id)
    AutoLoot.Roll(id);
end

function AutoLoot.PLAYER_ENTERING_WORLD()
    AutoLoot.ManipulateEvents();
end

function AutoLoot.UPDATE_INSTANCE_INFO()
    AutoLoot.ManipulateEvents();
end

function AutoLoot.ZONE_CHANGED_NEW_AREA()
    AutoLoot.ManipulateEvents();
end

oct.Modules.AutoLoot = AutoLoot;