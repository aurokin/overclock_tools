local oct = OverclockTools;
local aGUI = OverclockTools.AceGUI;

local CreateTextureMarkup = CreateTextureMarkup;
local format = format;

oct.State.OpenDiscordLink = false;
local link = "https://discord.gg/ocgdkp"

local GDKP = {
    Discord = {};
};

function GDKP.Discord.ShowDiscordLinkFrame()
    if (InterfaceOptionsFrameCancel ~= nil and InterfaceOptionsFrameCancel:IsVisible()) then
      InterfaceOptionsFrameCancel:Click();
    end
    
    if (oct.OpenDiscordLink ~= true) then
      oct.OpenCharacterExport = true;
      local f = aGUI:Create("Frame");
      local gdkpLogo = CreateTextureMarkup("Interface\\AddOns\\OverclockTools\\Assets\\gdkplogo.blp", 64, 64, 16, 16, 0, 1, 0, 1)
      local title = format("%s Join Overclock GDKP %s", gdkpLogo, gdkpLogo);
      f:SetTitle(title);
      local statusText = format("^^ %s", CreateTextureMarkup("Interface\\AddOns\\OverclockTools\\Assets\\blobcatlove.blp", 64, 64, 16, 16, 0, 1, 0, 1));
      f:SetStatusText(statusText);
      f:SetCallback("OnClose", function(widget) aGUI:Release(widget); oct.OpenDiscordLink = false; end);
      f:SetLayout("Flow");
  
      local t = aGUI:Create("EditBox");
      t:SetRelativeWidth(1.0);
      t:SetDisabled(false);
      t:DisableButton(true);
      t:SetLabel("");
      t:SetText(link);
      t:HighlightText();
      t:SetFocus();
      f:AddChild(t);
      f:SetHeight(100);
      f:SetWidth(270);
    end
  end

  oct.GDKP = GDKP;