local oct = OverclockTools;
local constants = oct.Constants;
local utility = oct.Utility;
local version = constants.VersionName;
local aGUI = oct.AceGUI;

local InterfaceOptionsFrameCancel = InterfaceOptionsFrameCancel;
local pairs, tinsert = pairs, tinsert;

function oct.Changelog()
  if (InterfaceOptionsFrameCancel ~= nil and InterfaceOptionsFrameCancel:IsVisible()) then
    InterfaceOptionsFrameCancel:Click();
  end
  
  if (oct.OpenChangelog ~= true) then
    oct.OpenChangelog = true;
    local f = aGUI:Create("Frame");
    f:SetTitle("Overclock Tools ChangeLog");
    f:SetStatusText("Overclock Tools v" .. version);
    f:SetCallback("OnClose", function(widget) aGUI:Release(widget); oct.OpenChangelog = false; end);
    f:SetLayout("Flow");

    local text = oct.GetChangeText();
    local t = aGUI:Create("MultiLineEditBox");
    t:SetRelativeWidth(1.0);
    t:SetFullHeight(true);
    t:SetDisabled(true);
    t:DisableButton(true);
    t:SetLabel("");
    t:SetText(text);
    f:AddChild(t);
  end
end

local changes = {};
tinsert(changes, "# v0.0.1");
tinsert(changes, "- First Release");

function oct.GetChangeText()
  local text = "";
  for i, v in pairs(changes) do
    text = text .. v .. "\n";
  end
  return text;
end
