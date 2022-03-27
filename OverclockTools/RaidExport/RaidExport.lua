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

    local refc = aGUI:Create("Frame");
    refc:SetTitle("Raid Export");
    refc:SetCallback("OnClose", function(widget) aGUI:Release(widget); end);
    refc:SetLayout("Flow");

    -- finalExport
    local exportStr = ref.GenerateExportString();
    local export = aGUI:Create("MultiLineEditBox");
    export:SetRelativeWidth(1.0);
    export:SetFullHeight(true);
    export:SetDisabled(false);
    export:DisableButton(true);
    export:SetLabel("");
    export:SetText(exportStr);
    export:HighlightText();
    export:SetFocus();
    refc:AddChild(export);
    refc.userdata.export = export;
end

function ref.GenerateExportString()
    local str = "";
    for unit in util.LoopGroup() do
        local index = UnitInRaid(unit);
        if (index ~= nil) then
            local _, _, newGroup = GetRaidRosterInfo(index);
            if (newGroup <= 5) then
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

function ref.RefreshExportFrame()
    if (ref ~= nil and ref.userdata.export ~= nil) then
        ref.userdata.export:SetText(ref.GenerateExportString());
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