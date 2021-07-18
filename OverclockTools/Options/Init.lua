local oct = OverclockTools;

function oct.InitOptions()
  oct.LSM = LibStub:GetLibrary("LibSharedMedia-3.0");
  oct.LSM:Register("font", "Myriad Condensed Web", "Interface\\Addons\\OverclockTools\\MyriadCondensedWeb.ttf")
  local defaults = {
    profile = {
      DebugMode = false,
      Version = 0,
      LootCollector = {},
    },
  }
  local options = {
    name = "Overclock Tools",
    handler = oct,
    type = "group",
    args = {
      cms = {
        name = "Core Features",
        type = "group",
        args = {
          Changelog = {
            order = 1,
            name = "Changelog",
            desc = "Overclock Tools Changelog",
            type = "execute",
            func = oct.Changelog,
          },
        },
      },
    },
  };
  oct.db = LibStub("AceDB-3.0"):New("OcToolsDB", defaults, true);
  LibStub("AceConfig-3.0"):RegisterOptionsTable("OverclockTools", options);
  oct.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions("OverclockTools", "OverclockTools");
end
