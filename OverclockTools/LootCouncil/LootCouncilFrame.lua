local oct = OverclockTools;
local aGUI = oct.AceGUI;
local fb = oct.FrameBuilder;
local opt = OverclockTools.Options;
local lcState = oct.State.LootCouncil.Logic;
local util = oct.Utility;

local format, ipairs, pairs, sort, tinsert, type = format, ipairs, pairs, sort, tinsert, type;
local GetItemInfo = GetItemInfo;

local lcl = oct.LootCouncil.Logic;
local lcf = oct.LootCouncil.Frame;
local lcfc = nil;

oct.State.LootCouncil.Frame = {
    NewSessionName = "",
    ExportSessionKey = nil,
}; 
local state = oct.State.LootCouncil.Frame;

function lcf.BuildFrame()
    lcf.ReleaseFrame();

    lcfc = aGUI:Create("Frame");
    lcfc:SetTitle("Overclock Loot Council");
    lcfc:SetHeight(900);
    lcfc:SetWidth(800);
    lcfc:SetCallback("OnClose", function(widget) lcf.ReleaseFrame(); end);
    lcfc:SetLayout("Flow");
    lcf.BuildHeader(lcfc);
    lcf.BuildExportFilter(lcfc);
    local exportOutput = lcf.BuildExportOutput(lcfc);
    lcfc.userdata.exportOutput = exportOutput;
end

function lcf.BuildHeader(parent)
    local g = aGUI:Create("InlineGroup");
    g:SetLayout("Flow");
    g:SetRelativeWidth(1.0)
    
    if (opt.GetLootCouncilCurrentSessionKey() ~= nil) then
        lcf.BuildActiveHeader(g);
    else
        lcf.BuildInactiveHeader(g);
    end

    parent:AddChild(g);
end

function lcf.BuildActiveHeader(parent)
    local curSession = opt.GetLootCouncilCurrentSessionKey();
    local label = fb.BuildLabel(curSession, 0.5);
    local btn = aGUI:Create("Button");
    btn:SetRelativeWidth(0.25);
    btn:SetText("End Session");
    btn:SetDisabled(false);
    -- Need to add OnHook for Click
    btn:SetCallback("OnClick", function() 
        lcl.SendEndSession();
    end)

    local syncBtn = aGUI:Create("Button");
    syncBtn:SetRelativeWidth(0.25);
    syncBtn:SetText("Sync Session");
    syncBtn:SetDisabled(false);
    -- Need to add OnHook for Click
    syncBtn:SetCallback("OnClick", function() 
        lcl.SendSync();
    end)

    parent:AddChild(label);
    parent:AddChild(btn);
    parent:AddChild(syncBtn);
end

function lcf.BuildInactiveHeader(parent)
    local input = aGUI:Create("EditBox");
    input:SetRelativeWidth(0.5);
    input:SetLabel("Session Name");
    input:SetText(state.NewSessionName);
    input:SetCallback("OnEnterPressed", function(self)
        state.NewSessionName = self:GetText();
    end);
    
    local btn = aGUI:Create("Button");
    btn:SetText("Start Session");
    btn:SetDisabled(false);
    btn:SetCallback("OnClick", function() 
        lcl.CreateSession();
    end)

    parent:AddChild(input);
    parent:AddChild(btn);
end

function lcf.BuildExportFilter(parent)
    local g = aGUI:Create("InlineGroup");
    g:SetLayout("Flow");
    g:SetRelativeWidth(1);

    local sessions = opt.GetLootCouncilSessions();
    local sorted = {};
    for key, s in pairs(sessions) do 
        tinsert(sorted, s);
    end
    sort(sorted, function(a, b) return a.serverTime >= b.serverTime; end);

    local sortedDisplay = {};
    local simpleSessions = {};
    for k, s in ipairs(sorted) do
        tinsert(sortedDisplay, s.key);
        simpleSessions[s.key] = s.key;
    end

    local exportButton = aGUI:Create("Button");
    exportButton:SetText("Export");
    exportButton:SetDisabled(state.ExportSessionKey == nil);
    exportButton:SetCallback("OnClick", function() 
        lcf.RefreshExportFrame();
    end)
    
    
    local deleteButton = aGUI:Create("Button");
    deleteButton:SetText("Delete");
    deleteButton:SetDisabled(state.ExportSessionKey == nil);
    deleteButton:SetCallback("OnClick", function() 
        lcl.DeleteSession();
        lcf.BuildFrame();
    end)

    local export = fb.BuildDropdown(simpleSessions, "Session", sortedDisplay);
    export:SetValue(state.ExportSessionKey);
    export:SetCallback("OnValueChanged", function(self, e, key)
        state.ExportSessionKey = key;
        exportButton:SetDisabled(state.ExportSessionKey == nil);
        deleteButton:SetDisabled(state.ExportSessionKey == nil);
     end);
    export:SetRelativeWidth(0.4)

    g:AddChild(export);
    g:AddChild(exportButton);
    g:AddChild(deleteButton);

    parent:AddChild(g);
end

function lcf.BuildExportOutput(parent)
    local c = aGUI:Create("InlineGroup");
    c:SetLayout("Fill");
    c:SetFullWidth(true);
    c:SetFullHeight(true);

    local e = aGUI:Create("MultiLineEditBox");
    local lootExport = lcf.GenerateExportString();
    e:SetText(lootExport);
    e:SetFullWidth(true);
    e:SetFullHeight(true);
    e:SetLabel("Export");
    e:DisableButton(true);
    
    c:AddChild(e);
    parent:AddChild(c);

    return e;
end

function lcf.GenerateExportString()
    local str = "";
    local session = opt.GetLootCouncilSessionByKey(state.ExportSessionKey);
    if (session ~= nil) then
        local items = session.items;
        sort(items, function(a, b) 
            if (a == nil or b == nil) then
                return true;
            end

            if (a.serverTime == b.serverTime) then
                return a.itemNum <= b.itemNum;
            end

            return a.serverTime <= b.serverTime; 
        end);

        for k, item in ipairs(items) do
            local itemName = GetItemInfo(item.itemId);

            if (itemName ~= nil) then
                local original = format("%s**%s**", str, itemName);
                str = original;
                str = lcf.AddItemResponse(str, item.responses, "bis");
                str = lcf.AddItemResponse(str, item.responses, "majorUpgrade");
                str = lcf.AddItemResponse(str, item.responses, "minorUpgrade");
                str = lcf.AddItemResponse(str, item.responses, "offSpec");
                str = lcf.AddItemResponse(str, item.responses, "pvp");
                str = lcf.AddItemResponse(str, item.responses, "fl");

                if (str == original) then
                    str = format("%s\n--- Everyone Passed ---", str);
                end

                str = format("%s\n\n", str);
            end
        end
    end

    return str;
end

function lcf.AddItemResponse(str, responses, key)
    if (key == "pass") then
        return str;
    end

    local r = responses[key];

    if (type(r) == "table") then
        local category = "BIS";
        if (key == "majorUpgrade") then
            category = "Major Upgrade";
        elseif (key == "minorUpgrade") then
            category = "Minor Upgrade";
        elseif (key == "offSpec") then
            category = "Off-spec";
        elseif (key == "pvp") then
            category = "PvP";
        elseif (key == "fl") then
            category = "FL";
        end

        local namesFound = false;
        local names = {};

        for k, obj in ipairs(r) do
            namesFound = true;
            tinsert(names, obj.name);
        end

        if (namesFound) then
            sort(names, function(a, b) return a <= b; end);

            local s = "";

            for k, name in ipairs(names) do
                if (k == 1) then
                    s = format("%s: %s", category, name);
                else
                    s = format("%s, %s", s, name);
                end
            end

            str = format("%s\n%s", str, s);

            return str;
        end
    end

    return str;
end

function lcf.RefreshFrame()
    if (lcfc ~= nil) then
        lcf.ShowFrame();
    end
end

function lcf.RefreshExportFrame()
    if (lcfc ~= nil and lcfc.userdata.exportOutput ~= nil) then
        lcfc.userdata.exportOutput:SetText(lcf.GenerateExportString());
    else
        lcf.RefreshFrame()
    end
end


function lcf.ReleaseFrame()
    if (lcfc ~= nil) then
        aGUI:Release(lcfc);
        lcfc = nil;
    end
end

function lcf.ShowFrame()
    lcf.BuildFrame();
end