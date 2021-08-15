local oct = OverclockTools;
local Utility = oct.Utility;
local Bank = {};

function Bank.ScanBank()
    local now = GetTime();
    if oct.State.LastBankScan == nil or oct.State.LastBankScan + 0.2 < now then
        local items = {};
        for bag=5,12 do
            for slot=1,22 do
                local itemId = GetContainerItemID(bag, slot);
                local item = oct.CharacterExport.parseItemIfGear(itemId)
    
                if (item ~= nil) then
                    table.insert(items, item);
                end
            end
        end
        oct.SetBankItems(nil, items);
        oct.State.LastBankScan = now;
    end
end

oct.Bank = Bank;