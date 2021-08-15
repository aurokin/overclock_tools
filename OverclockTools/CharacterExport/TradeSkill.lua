local oct = OverclockTools;
local Utility = oct.Utility;
local TradeSkill = {};

function TradeSkill.ScanSkills()
    local activeTradeSkill = GetTradeSkillLine();
    if (activeTradeSkill ~= "UNKNOWN") then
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
                            table.insert(recipes, recipe);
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
        TradeSkillRecipes[unitName][activeTradeSkill] = recipes;
        oct.SetTradeSkillRecipes(nil, TradeSkillRecipes);
    end
end

oct.TradeSkill = TradeSkill;