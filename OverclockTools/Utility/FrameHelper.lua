local oct = OverclockTools;
local aGUI = OverclockTools.AceGUI;

local format, ipairs, pairs, tinsert, tremove = format, ipairs, pairs, tinsert, tremove;
local CreateFrame = CreateFrame;

local FrameBuilder = {};
local FramePool = {
    Default = {},
    BackdropTemplate = {},
    UIPanelButtonTemplate = {},
};
local TotalFrames = 0;

function FrameBuilder.BuildHeader(container, group, history)
    local h = aGUI:Create("Label");
    h:SetText(wrap(" " .. history["name"], gold));
    h:SetFontObject(GameFontHighlightLarge);
    container:AddChild(BuildLabel(" ", 1.0));
    container:AddChild(h);
  end

function FrameBuilder.BuildLabel(text, width)
    local l = aGUI:Create("Label");
    l:SetText(text);
    l:SetRelativeWidth(width);
    return l;
end

function FrameBuilder.BuildDropdownGroup(list)
    local f = aGUI:Create("DropdownGroup");
    f:SetTitle("Select Date");
    f:SetGroupList(list);
    
    return f;
end

function FrameBuilder.BuildDropdown(list, label, order)
    local f = aGUI:Create("Dropdown");
    f:SetLabel(label);
    

    if (order ~= nil) then
        f:SetList(list, order);
    else
        f:SetList(list);
    end

    return f;
end

function FrameBuilder.CreateFrame(type, template)
    local fp = FramePool.Default;

    if (template == "BackdropTemplate") then
        fp = FramePool.BackdropTemplate;
    elseif (template == "UIPanelButtonTemplate") then
        fp = FramePool.UIPanelButtonTemplate;
    end

    if (fp[1] == nil) then
        -- Create Frame
        TotalFrames = TotalFrames + 1;
        local fName = format("OCTFrame%d", TotalFrames);
        local f = CreateFrame(type, fName, UIParent, template);
        f.userdata = {};
        f.scripts = {};
        f.template = template;

        return f;
    else
        local f = fp[1];
        tremove(fp, 1);
        return f;
    end
end

function FrameBuilder.ReleaseFrame(f)
    local children = { f:GetChildren() }

    for i, child in ipairs(children) do
        FrameBuilder.ReleaseFrame(child);
    end

    -- Actual Hiding Frame
	f:Hide();

    for script, enabled in pairs(f.scripts) do
        f:SetScript(script, nil);
    end

    f.userdata = {};
    f.scripts = {};
	f:ClearAllPoints();
	f:Hide();
	f:SetParent(UIParent);
	f.width = nil;
	f.height = nil;
    f:SetMouseClickEnabled(false);
    f:SetMouseMotionEnabled(false);
    f:EnableMouse(false);
    f:SetMovable(false);

    if (f.text ~= nil) then
        f.text:SetText("");
    end

    if (f.texture ~= nil) then
        f.texture:SetTexture(nil);
        -- f.texture:SetColorTexture(1, 1, 1, 1);
        f.texture:SetAllPoints(nil);
    end

    local fp = FramePool.Default;
    if (f.template == "BackdropTemplate") then
        f:SetBackdrop(nil);
        fp = FramePool.BackdropTemplate;
    elseif (f.template == "UIPanelButtonTemplate") then
        f:SetAttribute("OnClick", nil);
        fp = FramePool.UIPanelButtonTemplate;
    end

    tinsert(fp, f);
end

function FrameBuilder.ScrollContainer(container)
    local scrollContainer = aGUI:Create("SimpleGroup") -- "InlineGroup" is also good
    scrollContainer:SetFullWidth(true)
    scrollContainer:SetFullHeight(true)
    scrollContainer:SetLayout("Fill")

    container:AddChild(scrollContainer)

    scroll = aGUI:Create("ScrollFrame")
    scroll:SetLayout("Flow")
    scroll:SetFullWidth(true)
    scroll:SetFullHeight(true)
    scrollContainer:AddChild(scroll)
    return scroll;
end

oct.FrameBuilder = FrameBuilder;