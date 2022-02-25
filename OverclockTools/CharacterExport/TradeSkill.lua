local oct = OverclockTools;
local Utility = oct.Utility;
local TradeSkill = {};

local strsplit = strsplit;
local tinsert, tonumber = tinsert, tonumber;
local GetTradeSkillInfo, GetTradeSkillItemLink, GetTradeSkillLine = GetTradeSkillInfo, GetTradeSkillItemLink, GetTradeSkillLine;
local UnitName = UnitName;

function TradeSkill.ScanCrafts()
    local currentCraftSkill = GetCraftDisplaySkillLine();
    local activeCraftSkill = currentCraftSkill ~= nil;

    if (activeCraftSkill) then
        local recipes = {};
        for i=1,GetNumCrafts() do
            local name, _, category = GetCraftInfo(i);
            if (category ~= "header") then
                local link = GetCraftItemLink(i)
                if (link ~= nil) then
                    local linkParsed = {strsplit(":", link)};
                    local splitLink = linkParsed[2];
                    if (splitLink ~= nil) then
                        local splitLinkParsed = {strsplit("|", splitLink)};
                        local strId = splitLinkParsed[1];
                        if (strId ~= nil) then
                            local id = tonumber(strId);
                            if (id ~= 0) then
                                local recipe = {
                                    ["id"] = id,
                                    ["name"] = name,
                                }
                                tinsert(recipes, recipe);
                            end
                        end
                    end
                end
            end
        end
        
        local TradeSkillRecipes = oct.GetTradeSkillRecipes()
        local unitName = UnitName("player");
        if (TradeSkillRecipes[unitName] == nil) then
            TradeSkillRecipes[unitName] = {};
        end
        TradeSkillRecipes[unitName][currentCraftSkill] = recipes;
        oct.SetTradeSkillRecipes(nil, TradeSkillRecipes);
    end
end

function TradeSkill.ScanSkills()
    local currentTradeSkill = GetTradeSkillLine();
    local activeTradeSkill = currentTradeSkill ~= "UNKNOWN";

    if (activeTradeSkill) then
        local recipes = {};
        for i=1,GetNumTradeSkills() do
            local name, category = GetTradeSkillInfo(i);
            if (category ~= "header") then
                local link = GetTradeSkillItemLink(i)
                if (link ~= nil) then
                    local linkParsed = {strsplit(":", link)};
                    local strId = linkParsed[2];
                    if (strId ~= nil) then
                        local id = tonumber(strId);
                        if (id ~= 0) then
                            local recipe = {
                                ["id"] = id,
                                ["name"] = name,
                            }
                            tinsert(recipes, recipe);
                        end
                    end
                end
            end
        end
        
        local TradeSkillRecipes = oct.GetTradeSkillRecipes()
        local unitName = UnitName("player");
        if (TradeSkillRecipes[unitName] == nil) then
            TradeSkillRecipes[unitName] = {};
        end
        TradeSkillRecipes[unitName][currentTradeSkill] = recipes;
        oct.SetTradeSkillRecipes(nil, TradeSkillRecipes);
    end
end

oct.TradeSkill = TradeSkill;