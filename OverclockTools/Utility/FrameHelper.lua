local oct = OverclockTools;
local aGUI = OverclockTools.AceGUI;
local FrameBuilder = {};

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

function FrameBuilder.BuildDropdown(list, label)
    local f = aGUI:Create("Dropdown");
    f:SetLabel(label);
    f:SetList(list);

    return f;
end

function FrameBuilder.ScrollContainer(container)
    local scrollContainer = aGUI:Create("SimpleGroup") -- "InlineGroup" is also good
    scrollContainer:SetFullWidth(true)
    scrollContainer:SetFullHeight(true)
    scrollContainer:SetLayout("Fill")

    container:AddChild(scrollContainer)

    scroll = aGUI:Create("ScrollFrame")
    scroll:SetLayout("List")
    scroll:SetFullWidth(true)
    scroll:SetFullHeight(true)
    scrollContainer:AddChild(scroll)
    return scroll;
end

oct.FrameBuilder = FrameBuilder;