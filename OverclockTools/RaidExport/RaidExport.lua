local oct = OverclockTools;
local util = OverclockTools.Utility;
local aGUI = OverclockTools.AceGUI;

local InterfaceOptionsFrameCancel = InterfaceOptionsFrameCancel;
local UnitName = UnitName;

local ref = {};
local refc = nil;

function ref.BuildFrame()
    ref.ReleaseFrame();

    if (InterfaceOptionsFrameCancel ~= nil and InterfaceOptionsFrameCancel:IsVisible()) then
        InterfaceOptionsFrameCancel:Click();
    end

    refc = aGUI:Create("Frame");
    refc.userdata = {};
    refc:SetTitle("Raid Export");
    refc:SetCallback("OnClose", function(widget) aGUI:Release(widget); refc = nil; end);
    refc:SetLayout("Flow");

    -- finalExport
    local exportStr = ref.GenerateExportString(false);
    local export = aGUI:Create("MultiLineEditBox");
    export:SetRelativeWidth(1.0);
    export:SetFullHeight(true);
    export:SetDisabled(false);
    export:DisableButton(true);
    export:SetLabel("");
    export:SetText(exportStr);
    export:HighlightText();
    export:SetFocus();

    local exportFullBtn = aGUI:Create("Button");
    exportFullBtn:SetRelativeWidth(1);
    exportFullBtn:SetText("Export Full Raid");
    exportFullBtn:SetDisabled(false);
    -- Need to add OnHook for Click
    exportFullBtn:SetCallback("OnClick", function() 
        ref.RefreshExportFrame(true);
    end)


    refc:AddChild(exportFullBtn);
    refc:AddChild(export);
    refc.userdata.export = export;
end

function ref.GenerateExportString(fullRaid)
    local totalGroups = 5;
    if (fullRaid) then
        totalGroups = 8;
    end

    local str = "";
    for unit in util.LoopGroup() do
        local index = UnitInRaid(unit);
        if (index ~= nil) then
            local _, _, newGroup = GetRaidRosterInfo(index);
            if (newGroup <= totalGroups) then
                local name = UnitName(unit);
                if (str == "") then
                    str = name;
                else
                    str = format("%s\n%s", str, name);
                end
            end
        end
    end

    return str;
end

function ref.RefreshFrame()
    if (refc ~= nil) then
        ref.ShowFrame();
    end
end

function ref.RefreshExportFrame(fullRaid)
    if (fullRaid == nil) then
        fullRaid = false;
    end

    if (refc ~= nil and refc.userdata.export ~= nil) then
        refc.userdata.export:SetText(ref.GenerateExportString(fullRaid));
    else
        ref.RefreshFrame()
    end
end


function ref.ReleaseFrame()
    if (refc ~= nil) then
        aGUI:Release(refc);
        refc = nil;
    end
end

function ref.ShowFrame()
    ref.BuildFrame();
end

oct.RaidExport = ref;