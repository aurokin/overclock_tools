local oct = OverclockTools;
local fb = oct.FrameBuilder;
local opt = oct.Options;
local util = oct.Utility;

local CreateFrame, GetItemInfo, GetServerTime, GetTime = CreateFrame, GetItemInfo, GetServerTime, GetTime;
local floor, format, ipairs, tinsert, tremove, type = floor, format, ipairs, tinsert, tremove, type;
local UnitAffectingCombat = UnitAffectingCombat;

local lc = oct.LootCouncil;
local lcpf = lc.PromptFrame;
local lcpfc = nil;
local mover = nil;

local height = 58;
local width = 340;
local offset = 10;

oct.State.LootCouncil.PromptFrame = {
    activeItems = {},
    keys = {},
    testItems = 9000,
}; 
local state = oct.State.LootCouncil.PromptFrame;

function lcpf.AddPromptFrame(item)
    if (type(item) == "table" and item.key ~= nil) then
        local key = item.key;

        local alreadyExists = false;

        for k, aItem in ipairs(state.activeItems) do
            if (aItem.key == key) then
                alreadyExists = true;
                break;
            end
        end

        if (not alreadyExists) then
            tinsert(state.activeItems, key);
        end

        state.keys[key] = item;

        lcpf.BuildPromptContainer();
    end
end

function lcpf.BuildPromptContainer()
    lcpf.ReleaseFrame();

    if (state.activeItems[1] ~= nil and not UnitAffectingCombat("player")) then
        local curPoint = opt.GetLootCouncilPromptFramePoint();
        local movable = opt.GetMoveLootCouncilPromptFrame();
        lcpfc = fb.CreateFrame("Frame");
        lcpfc:SetWidth(width + 2);
        lcpfc:SetPoint(curPoint.point, UIParent, curPoint.relativePoint, curPoint.x, curPoint.y);
        lcpfc:IsMovable(movable);

        if (movable) then
            lcpfc:EnableMouse(true);
            lcpfc:SetMovable(true);
            lcpfc:SetScript("OnMouseDown", function(self, button) 
                if (button == "LeftButton" and not self.userdata.isMoving) then
                    self.userdata.isMoving = true;
                    self:StartMoving();
                end
            end)
            lcpfc:SetScript("OnMouseUp", function(self, button) 
                if (button == "LeftButton" and self.userdata.isMoving) then
                    self:StopMovingOrSizing();
                    self:ClearAllPoints();

                    local x = self:GetLeft();
                    local y = self:GetTop();
                    local t = {
                        point = "TOPLEFT",
                        relativePoint = "BOTTOMLEFT",
                        x = x,
                        y = y,
                    };

                    opt.SetLootCouncilPromptFramePoint(nil, t);
                end
            end)

            lcpfc.scripts["OnMouseDown"] = true;
            lcpfc.scripts["OnMouseUp"] = true;
        end

        local parent = lcpfc;
        local first = true;
        local total = 0;

        local frames = {};
        for k, key in ipairs(state.activeItems) do
            local item = state.keys[key];
            if (item ~= nil) then
                local itemId = item.itemId;
                if (itemId ~= nil) then
                    local f = lcpf.BuildPromptFrame(key, itemId, parent, first);
                    if (f ~= nil) then
                        parent = f;
                        total = total + 1;
                        first = false;
                        tinsert(frames, f);
                    end
                end
            end
        end

        local newHeight = total * height + ((total - 1) * offset);
        lcpfc:SetHeight(newHeight);
        lcpfc:Show();

        for k, frame in ipairs(frames) do
            local left = frame:GetLeft();
            local right = frame.userdata.passFrame:GetRight();

            if (left ~= nil and right ~= nil) then
                local width = floor(right - left);
                frame:SetWidth(width + 2);
            end
        end
    end
end

function lcpf.TestFrame()
    local serverTime = GetServerTime();
    local itemId = 6220;
    local itemNum = oct.State.LootCouncil.PromptFrame.testItems + 1;
    oct.State.LootCouncil.PromptFrame.testItems = itemNum;

    local key = format("%d (%d - %d)", itemId, serverTime, itemNum);
    local testItem = {
        key = key,
        serverTime = serverTime;
        itemId = itemId,
        itemNum = itemNum,
        hasResponded = false,
        responses = {
            bis = {},
            majorUpgrade = {},
            minorUpgrade = {},
            offSpec = {},
            pvp = {},
            fl = {},
            pass = {},
            all = {},
        }
    }
    tinsert(state.activeItems, testItem.key);
    state.keys[testItem.key] = testItem;
    lcpf.BuildPromptContainer()
end

function lcpf.BuildPromptFrame(key, itemId, parent, first)
    local itemInfo = { GetItemInfo(itemId) }
    local itemName = itemInfo[1];

    if (itemName ~= nil) then
        local itemLink = itemInfo[2];
        local itemQuality = itemInfo[3];
        local itemIcon = itemInfo[10];

        local container = lcpf.BuildContainerFrame(parent, first);
        local item = lcpf.BuildItemFrame(container, itemLink, itemIcon);
        local itemName = lcpf.BuildItemNameFrame(item, itemName, itemQuality);
        local passFrame = lcpf.BuildActionFrames(item, key);

        container.userdata.passFrame = passFrame;

        return container;
    end
    
    return nil;
end

function lcpf.BuildContainerFrame(parent, first)
    local f = fb.CreateFrame("Frame", "BackdropTemplate");

    local scaledHeight = floor(opt.GetLootCouncilPromptFrameScale() * height);
    local scaledWidth = floor(opt.GetLootCouncilPromptFrameScale() * width);

    f:SetParent(parent);
    f:SetHeight(scaledHeight);
    f:SetWidth(scaledWidth);
    local x = 0;
    local y = -1 * offset;
    local relativeAnchor = "BOTTOMLEFT"

    if (first) then
        y = 0;
        relativeAnchor = "TOPLEFT"
    end

    f:SetPoint("TOPLEFT", parent, relativeAnchor, x, y);

    local edgeSize = 1;
    local tileSize = 1;

    local backdropInfo = {
        bgFile = "Interface\\AddOns\\OverclockTools\\Assets\\Textures\\Flat.tga",
        edgeFile = "Interface\\AddOns\\OverclockTools\\Assets\\Textures\\Flat.tga",
        tile = true,
        tileEdge = true,
        edgeSize = edgeSize,
        tileSize = tileSize,
    }

    f:SetBackdrop(backdropInfo);
    f:SetBackdropColor(0, 0, 0, 0.4);
    f:SetBackdropBorderColor(0, 0, 0, 1);

    f:Show();

    return f;
end

function lcpf.BuildItemFrame(parent, link, iconId, key)
    local f = fb.CreateFrame("Frame", "BackdropTemplate");
    local size = 50;
    local scaledSize = floor(opt.GetLootCouncilPromptFrameScale() * size);

    f:SetParent(parent);
    f:SetHeight(scaledSize);
    f:SetWidth(scaledSize);
    f:SetPoint("LEFT", parent, "LEFT", 4, 0);

    f.texture = f:CreateTexture();
    f.texture:SetAllPoints(f);
    f.texture:SetTexture(iconId);
    f.texture:SetTexCoord(0.1, 0.9, 0.1, 0.9);

    f:SetMouseMotionEnabled(true);
    f.userdata.showTooltip = function(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE");
        GameTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT");
        GameTooltip:SetHyperlink(link);
        GameTooltip:Show();
        self:SetScript("OnUpdate", f.userdata.onUpdate);
        -- https://wowwiki-archive.fandom.com/wiki/API_GameTooltip_SetHyperlink
    end
    f.userdata.hideTooltip = function(self)
        GameTooltip:Hide();
        self:SetScript("OnUpdate", nil);
        -- https://wowwiki-archive.fandom.com/wiki/API_GameTooltip_SetHyperlink
    end
    f.userdata.onUpdate = function(self, elapsed)
        local lastUpdate = self.userdata.lastUpdate;
        local now = GetTime();
        if (lastUpdate == nil or lastUpdate + 0.2 < now) then
            f.userdata.showTooltip(self);
            f.userdata.lastUpdate = now;
        end
    end

    f:SetScript("OnEnter", f.userdata.showTooltip);
    f:SetScript("OnLeave", f.userdata.hideTooltip);
    f.scripts["OnEnter"] = true;
    f.scripts["OnLeave"] = true;
    f.scripts["OnUpdate"] = true;

    
    local edgeSize = scaledSize + 1;
    local backdropInfo = {
        edgeFile = "Interface\\AddOns\\OverclockTools\\Assets\\Textures\\Flat.tga",
        tileEdge = true,
        edgeSize = edgeSize,
    }
    f:SetBackdrop(backdropInfo);
    f:SetBackdropColor(0, 0, 0, 0);
    f:SetBackdropBorderColor(0, 0, 0, 1);

    f:Show();

    return f;
end

function lcpf.BuildActionFrames(parent, key)
    local actions = {
        [1] = "BIS",
        [2] = "Major Upgrade",
        [3] = "Minor Upgrade",
        [4] = "Off-spec",
        [5] = "PvP",
        [6] = "FL",
        [7] = "Pass",
    }

    for k, action in ipairs(actions) do
        parent = lcpf.BuildActionFrame(parent, action, key);
    end

    return parent;
end

function lcpf.BuildActionFrame(parent, action, key)
    local f = fb.CreateFrame("Button", "UIPanelButtonTemplate");
    local size = 24;
    local scaledSize = floor(opt.GetLootCouncilPromptFrameScale() * size);

    f:SetParent(parent);
    f:SetHeight(scaledSize);
    f:SetPoint("BOTTOMLEFT", parent, "BOTTOMRIGHT", 3, 0);

    f.texture = f:CreateTexture();
    f.texture:SetAllPoints(f);
    f.texture:SetTexture("Interface\\AddOns\\OverclockTools\\Assets\\Textures\\Flat.tga");

    if (action == "Pass") then
        local r = 153 / 255;
        local g = 50 / 255;
        local b = 50 / 255;
        f.texture:SetColorTexture(r, g, b, 1);
    else
        f.texture:SetColorTexture(0, 0, 0, 1);
    end

    -- Scale Font String
    f:SetText(action);
    f:SetWidth(f.Text:GetWidth() + 10);

    f:SetMouseClickEnabled(true);
    f:SetMouseMotionEnabled(true);
    f:SetScript("OnClick", function()
        lcpf.PerformAction(key, action);
    end);
    f.scripts["OnClick"] = true;

    f:Show();

    return f;
end

function lcpf.BuildItemNameFrame(parent, itemName, itemQuality)
    local f = fb.CreateFrame("Frame", "BackdropTemplate");
    local size = 26;
    local scaledSize = floor(opt.GetLootCouncilPromptFrameScale() * size);

    f:SetParent(parent);
    f:SetHeight(scaledSize);
    f:SetWidth(340);
    f:SetPoint("TOPLEFT", parent, "TOPRIGHT");

    f.text = f:CreateFontString();
    f.text:SetFont("Fonts\\FRIZQT__.TTF", scaledSize, "OUTLINE"); -- Add Variable
    f.text:SetPoint("LEFT", 3, -1);
    
    local hex = ITEM_QUALITY_COLORS[itemQuality].hex;
    local colorName = format("%s%s", hex, itemName);
    f.text:SetText(colorName);

    f:Show();

    return f;
end

function lcpf.ReleaseFrame()
    if (lcpfc ~= nil) then
        fb.ReleaseFrame(lcpfc);
        lcpfc = nil;
    end
end

function lcpf.PerformAction(key, action)
    lc.Logic.SendItemResponse(key, action);
    lcpf.RemovePromptFrame(key);
end

function lcpf.RemovePromptFrame(key)
    local i = nil;
    for k, v in ipairs(state.activeItems) do
        if (key == v) then
            i = k;
        end
    end

    if (i ~= nil) then
        tremove(state.activeItems, i);
        state.keys[key] = nil;
        lcpf.BuildPromptContainer();
    end
end

function lcpf.ShowFrame()
    lcpf.BuildPromptContainer();
end