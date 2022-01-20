local oct = OverclockTools;
local aGUI = oct.AceGUI;
local fb = oct.FrameBuilder;
local opt = OverclockTools.Options;
local lcState = oct.State.LootCouncil.Logic;
local util = oct.Utility;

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
    lcfc:SetWidth(800);
    lcfc:SetCallback("OnClose", function(widget) lcf.ReleaseFrame(); end);
    lcfc:SetLayout("Fill");
    local scroll = fb.ScrollContainer(lcfc);
    lcf.BuildHeader(scroll);
    lcf.BuildExportFilter(scroll);
    lcf.BuildExportOutput(scroll);
end

function lcf.BuildHeader(parent)
    local g = aGUI:Create("InlineGroup");
    g:SetLayout("Flow");
    g:SetRelativeWidth(1.0)
    
    if (lcState.CurrentSession ~= nil) then
        lcf.BuildActiveHeader(g);
    else
        lcf.BuildInactiveHeader(g);
    end

    parent:AddChild(g);
end

function lcf.BuildActiveHeader(parent)
    local curSession = lcState.CurrentSession;
    local label = fb.BuildLabel(curSession, 0.5);
    local btn = aGUI:Create("Button");
    btn:SetText("End Session");
    btn:SetDisabled(false);
    -- Need to add OnHook for Click

    parent:AddChild(label);
    parent:AddChild(btn);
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
    -- Need to add OnHook for Click

    parent:AddChild(input);
    parent:AddChild(btn);
end

function lcf.BuildExportFilter(parent)
    local g = aGUI:Create("InlineGroup");
    g:SetLayout("Flow");
    g:SetRelativeWidth(1.0)

    local sessions = opt.GetLootCouncilSessions();
    local sorted = {};
    for key, s in pairs(sessions) do 
        table.insert(sorted, s);
    end
    table.sort(sorted, function(a, b) return a.serverTime <= b.serverTime; end);

    local sortedDisplay = {};
    for k, s in ipairs(sorted) do
        table.insert(sortedDisplay, sorted.key);
    end

    local export = fb.BuildDropdown(sortedDisplay, "Session");
    export:SetValue(state.ExportSessionKey);
    export:SetCallback("OnValueChanged", function(key)
        state.ExportSessionKey = key;
        exportButton:SetDisabled(state.ExportSessionKey == nil);
     end);
    export:SetRelativeWidth(0.5)

    local exportButton = aGUI:Create("Button")
    exportButton:SetText("Export");
    exportButton:SetDisabled(state.ExportSessionKey == nil);

    g:AddChild(export);
    g:AddChild(exportButton);

    parent:AddChild(g);
end

function lcf.BuildExportOutput(parent)
    local e = aGUI:Create("MultiLineEditBox");
    local lootExport = lcf.GenerateExportString();
    e:SetText(lootExport);
    e:SetFullHeight(true);
    e:SetFullWidth(true);
    e:SetLabel("Export");
    e:DisableButton(true);

    parent:AddChild(e);
end

function lcf.GenerateExportString()
    local str = "";
    local session = opt.GetLootCouncilSessionByKey(state.ExportSessionKey);
    if (session ~= nil) then
        local items = session.items;
        table.sort(items, function(a, b) return a.serverTime >= b.serverTime; end);

        for k, item in ipairs(items) do
            local itemName = GetItemInfo(item.itemId);

            if (itemName ~= nil) then
                local original = string.format("%s%s\n", str, itemName);
                str = string.format("%s%s\n", str, itemName);
                str = lcf.AddItemResponse(str, session.responses, "mainSpec");
                str = lcf.AddItemResponse(str, session.responses, "minorUpgrade");
                str = lcf.AddItemResponse(str, session.responses, "offSpec");

                if (str == original) then
                    str = string.format("%s--- Everyone Passed ---", str);
                end

                str = string.format("%s\n\n", str);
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

    if (r ~= nil) then
        local category = "Main Spec";
        if (key == "minorUpgrade") then
            category = "Minor Upgrade";
        elseif (key == "offSpec") then
            category = "Off Spec";
        elseif (key == "pass") then
            -- Do Nothing
        end

        local namesFound = false;
        local names = {};

        for obj in pairs(r) do
            namesFound = true;
            table.insert(names, obj.name);
        end

        if (namesFound) then
            table.sort(names, function(a, b) return a <= b; end);

            local s = "";

            for k, name in ipairs(names) do
                if (s == "") then
                    s = name;
                else
                    s = string.format("%s, %s", str, name);
                end
            end

            str = string.format("%\n%s", str, s);
            return str;
        end
    end

    return str;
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