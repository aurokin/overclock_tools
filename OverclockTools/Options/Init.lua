local oct = OverclockTools;

function oct.InitOptions()
  -- oct.LSM = LibStub:GetLibrary("LibSharedMedia-3.0");
  -- oct.LSM:Register("font", "Myriad Condensed Web", "Interface\\Addons\\OverclockTools\\MyriadCondensedWeb.ttf")
  local defaults = {
    profile = {
      DebugMode = false,
      Version = 0,
      AutoMarkerZones = {},
      LootCollector = {},
      LootLogging = false,
      BankItems = {},
      TradeSkillRecipes = {},
      WeakAurasSaved = {},
    },
  }

  for k, zoneId in ipairs(oct.Data.Raids.Order) do
    defaults.profile.AutoMarkerZones[zoneId] = false;
  end

  local options = {
    name = "Overclock Tools",
    handler = oct,
    type = "group",
    args = {
      cf = {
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
          Export = {
            order = 2,
            name = "Character Export",
            desc = "Overclock Tools Character Export",
            type = "execute",
            func = oct.CharacterExport.ShowCharacterExport,
          },
          LootFrame = {
            order = 3,
            name = "Show Loot Log",
            desc = "Shows Loot Overclock Tools Has Recorded",
            type = "execute",
            func = oct.LootCollectorFrame.createFrame,
          },
          LootLogging = {
            order = 4,
            type = "toggle",
            name = "Loot Logging",
            desc = "Enables Logging Loot",
            get = oct.GetLootLogging,
            set = oct.SetLootLogging,
          },
          DebugMode = {
            order = 5,
            type = "toggle",
            name = "Debug Mode",
            desc = "Enables Debug Mode",
            get = oct.GetDebugMode,
            set = oct.SetDebugMode,
          },
        },
      },
      am = {
        name = "Auto Marker",
        type = "group",
        args = {},
      }
    },
  };

  oct.CreateAutoMakerOptions(options)

  oct.db = LibStub("AceDB-3.0"):New("OcToolsDB", defaults, true);
  LibStub("AceConfig-3.0"):RegisterOptionsTable("OverclockTools", options);
  oct.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions("OverclockTools", "OverclockTools");
end
