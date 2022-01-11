local oct = OverclockTools;
local raids = oct.Data.Raids;
local opt = oct.Options;
local AutoLoot = {};

function AutoLoot.ManipulateEvents()
    local passOnLoot = opt.GetAutoLoot();
    local passOnMiscLoot = opt.GetAutoLootMisc(); -- Need To Handle Pass/Need
    local loadEvents = passOnLoot or passOnMiscLoot;

    -- Will need to be re-modeled later
    if (loadEvents) then
        oct:RegisterEvent("START_LOOT_ROLL");
    else
        oct:UnregisterEvent("START_LOOT_ROLL");
    end
end

function AutoLoot.START_LOOT_ROLL(id)

end

oct.Modules.AutoLoot = AutoLoot;