local oct = OverclockTools;
local Utility = oct.Utility;
local Bank = {};

local tinsert = tinsert;
local GetContainerItemID, GetTime = C_Container.GetContainerItemID, GetTime;
local UnitName = UnitName;

function Bank.ScanBank()
    local now = GetTime();
    if oct.State.LastBankScan == nil or oct.State.LastBankScan + 0.2 < now then
        local items = {};
        for bag=5,12 do
            for slot=1,22 do
                local itemId = GetContainerItemID(bag, slot);
                local item = oct.CharacterExport.parseItemIfGear(itemId)
    
                if (item ~= nil) then
                    tinsert(items, item);
                end
            end
        end
        local BankItems = oct.GetBankItems();
        local unitName = UnitName("player");
        if (BankItems[unitName] == nil) then
            BankItems[unitName] = {};
        end
        BankItems[unitName] = items;
        oct.SetBankItems(nil, BankItems);
        oct.State.LastBankScan = now;
    end
end

oct.Bank = Bank;