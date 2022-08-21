local oct = OverclockTools;

local ipairs = ipairs;
local LibStub = LibStub;

function oct.InitOptions()
  -- oct.LSM = LibStub:GetLibrary("LibSharedMedia-3.0");
  -- oct.LSM:Register("font", "Myriad Condensed Web", "Interface\\Addons\\OverclockTools\\MyriadCondensedWeb.ttf")
  local defaults = {
    profile = {
      DebugMode = false,
      Version = 0,
      AutoAssist = {
        Advisors = false,
        Healers = false,
        Tanks = false,
        Officers = false,
      },
      AutoMarkerZones = {},
      AutoMarkerDungeons = false,
      AutoLoot = {
        Default = false,
        Misc = "Nothing",
      },
      LootCollector = {},
      LootCouncil = {
        Logic = {
          AutoAddLoot = false,
          CurrentSession = {},
          Sessions = {},
        },
        Frame = {},
        PromptFrame = {
          Move = false,
          Point = {
            point = "TOPLEFT",
            relativePoint = "TOPLEFT",
            x = 0,
            y = 0,
          },
          Scale = 1,
        },
      },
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
        order = 1,
        name = "Core Features",
        type = "group",
        args = {
          Export = {
            order = 1,
            name = "Character Export",
            desc = "Overclock Tools Character Export",
            type = "execute",
            func = oct.CharacterExport.ShowCharacterExport,
          },
          RaidExport = {
            order = 2,
            name = "Raid Export",
            desc = "Overclock Tools Raid Export",
            type = "execute",
            func = oct.RaidExport.ShowFrame,
          },
          Changelog = {
            order = 3,
            name = "Changelog",
            desc = "Overclock Tools Changelog",
            type = "execute",
            func = oct.Changelog,
          },
          DebugMode = {
            order = 4,
            type = "toggle",
            name = "Debug Mode",
            desc = "Enables Debug Mode",
            get = oct.GetDebugMode,
            set = oct.SetDebugMode,
          },
          DiscordLink = {
            order = 5,
            name = "Join OC GDKP",
            desc = "Overclock GDKP Discord",
            -- image = "Interface\\AddOns\\OverclockTools\\Assets\\outline_gdkp_logo.tga",
            -- width = "full",
            type = "execute",
            func = oct.GDKP.Discord.ShowDiscordLinkFrame,
          },
        },
      },
      aa = {
        order = 2,
        name = "Auto Assist",
        type = "group",
        args = {
          Advisors = {
            order = 1,
            name = "Auto Assist Advisors",
            desc = "Auto Assist Advisors",
            type = "toggle",
            get = oct.Options.GetAutoAssistAdvisors,
            set = oct.Options.SetAutoAssistAdvisors,
          },
          Healers = {
            order = 2,
            name = "Auto Assist Healers",
            desc = "Auto Assist Healers",
            type = "toggle",
            get = oct.Options.GetAutoAssistHealers,
            set = oct.Options.SetAutoAssistHealers,
          },
          Tanks = {
            order = 3,
            name = "Auto Assist Tanks",
            desc = "Auto Assist Tanks",
            type = "toggle",
            get = oct.Options.GetAutoAssistTanks,
            set = oct.Options.SetAutoAssistTanks,
          },
          Officers = {
            order = 4,
            name = "Auto Assist Officers",
            desc = "Auto Assist Officers",
            type = "toggle",
            get = oct.Options.GetAutoAssistOfficers,
            set = oct.Options.SetAutoAssistOfficers,
          },
        },
      },
      am = {
        order = 3,
        name = "Auto Marker",
        type = "group",
        args = {
          Dungeons = {
            order = 1,
            name = "Dungeons",
            desc = "Auto Marker Dungeons with a default priority",
            type = "toggle",
            get = oct.Options.GetAutoMarkerDungeons,
            set = oct.Options.SetAutoMarkerDungeons,
          },
        },
      },
      al = {
        order = 3,
        name = "Auto Loot",
        type = "group",
        args = {
          General = {
            order = 1,
            name = "Pass General Loot",
            desc = "Automatically pass most items in a raid",
            type = "toggle",
            get = oct.Options.GetAutoLoot,
            set = oct.Options.SetAutoLoot,
          },
          Misc = {
            order = 2,
            name = "Misc Loot",
            desc = "Roll On Misc Loot like Marks / Gems",
            type = "select",
            values = {
              nothing = "Nothing",
              pass = "Pass",
              need = "Need",
            },
            sorting = {
              [1] = "nothing",
              [2] = "pass",
              [3] = "need",
            },
            style = "dropdown",
            get = oct.Options.GetAutoLootMisc,
            set = oct.Options.SetAutoLootMisc,
          },
        },
      },
      lootCollector = {
        order = 4,
        name = "Loot Collector",
        type = "group",
        args = {
          LootFrame = {
            order = 1,
            name = "Show Loot Log",
            desc = "Shows Loot Overclock Tools Has Recorded",
            type = "execute",
            func = oct.LootCollectorFrame.createFrame,
          },
          LootLogging = {
            order = 2,
            type = "toggle",
            name = "Loot Logging",
            desc = "Enables Logging Loot",
            get = oct.Options.GetLootLogging,
            set = oct.Options.SetLootLogging,
          },
        }
      },
      lootCouncil = {
        order = 5,
        name = "Loot Council",
        type = "group",
        args = {
          MoveLootCouncilFrame = {
            order = 1,
            name = "Move Loot Council Frame",
            desc = "Enables you to move the loot council frames",
            type = "toggle",
            get = oct.Options.GetMoveLootCouncilPromptFrame,
            set = oct.Options.SetMoveLootCouncilPromptFrame,
          },
          Test = {
            order = 2,
            name = "Open Test Frame",
            desc = "Shows One Test Frame",
            type = "execute",
            func = oct.LootCouncil.PromptFrame.TestFrame,
          },
          Scale = {
            order = 3,
            name = "Loot Council Frame Scale",
            desc = "Scale the loot council frame up and down",
            type = "range",
            min = 0.1,
            max = 2.0,
            step = 0.1,
            get = oct.Options.GetLootCouncilPromptFrameScale,
            set = oct.Options.SetLootCouncilPromptFrameScale,
          },
        }

      }
    },
  };

  oct.CreateAutoMakerOptions(options)

  oct.db = LibStub("AceDB-3.0"):New("OcToolsDB", defaults, true);
  LibStub("AceConfig-3.0"):RegisterOptionsTable("OverclockTools", options);
  oct.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions("OverclockTools", "OverclockTools");
end
