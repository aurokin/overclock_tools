local oct = OverclockTools;
local constants = oct.Constants;
local wa = oct.WeakAuras

local bannedSpells = {
    [35915] = true, -- Molten Armor
    [14325] = true, -- Hunter's Mark
    [25596] = true, -- Mind Soothe
    [26995] = true, -- Soothe Animal
    [10909] = true, -- Mind Vision
    [37935] = true, -- Cleaning Field
    [40076] = true, -- Electric Spur
    [27793] = true, -- Disease Cloud
    [28156] = true, -- Disease Cloud
};

local zonesDb = {
    -- SSC
    [548] = {
        ["zoneName"] = "SSC",
        ["zoneIcon"] = 17751,
        ["special"] = {
            ["console"] = {
                ["displayId"] = 17751,
                ["name"] = "Consoles",
                ["amount"] = 5,
                ["order"] = 1,
                ["emote"] = "You hear the sound of giant gears churning to life below the depths..."
            }
        },
        ["bosses"] = {
            ["lurker"] = {
                ["id"] = 21217,
                ["displayId"] = 20216,
                ["name"] = "The Lurker Below",
                ["order"] = 1,
            },
            ["hydross"] = {
                ["id"] = 21216,
                ["displayId"] = 20162,                
                ["name"] = "Hydross the Unstable",
                ["order"] = 2,
            },
            ["leo"] = {
                ["id"] = 21215,
                ["displayId"] = 20514,                
                ["name"] = "Leotheras the Blind",
                ["order"] = 3,
            },
            ["flk"] = {
                ["id"] = 21214,
                ["displayId"] = 20662,
                ["name"] = "Fathom-Lord Karathress",
                ["order"] = 4,
            },
            ["tide"] = {
                ["id"] = 21213,
                ["displayId"] = 20739,
                ["name"] = "Morogrim Tidewalker",
                ["order"] = 5,
            },
            ["vashj"] = {
                ["id"] = 21212,
                ["displayId"] = 20748,
                ["name"] = "Lady Vashj",
                ["order"] = 6,
            }
        },
        ["trash"] = {
            ["colossus"] = {
                ["ids"] = {
                    [21251] = true,
                },
                ["name"] = "Underbog Colossus",
                ["amount"] = 6,
                ["order"] = 1,
                ["displayId"] = 20812,
            },
            ["shatterer"] = {
                ["ids"] = {
                    [21301] = true,
                },
                ["name"] = "Coilfang Shatterers",
                ["amount"] = 14,
                ["order"] = 2,
                ["displayId"] = 20205,
            },
            ["tidecaller"] = {
                ["ids"] = {
                    [21229] = true,
                },
                ["name"] = "Greyheart Tidecallers",
                ["amount"] = 16,
                ["order"] = 3,
                ["displayId"] = 20640,
            },
            ["witch"] = {
                ["ids"] = {
                    [21299] = true,
                },
                ["name"] = "Coilfang Fathom-Witches",
                ["amount"] = 6,
                ["order"] = 4,
                ["displayId"] = 20641,
            },
            ["murloc"] = {
                ["ids"] = {
                    [21224] = true,
                    [21225] = true,
                    [21226] = true,
                    [21227] = true,
                    [21228] = true,
                },
                ["name"] = "Murlocs",
                ["amount"] = 20,
                ["order"] = 5,
                ["displayId"] = 5293,
            },
            ["honor"] = {
                ["ids"] = {
                    [21218] = true,
                },
                ["name"] = "Vashj'ir Honor Guards",
                ["amount"] = 6,
                ["order"] = 6,  
                ["displayId"] = 20200,              
            }
        },
        ["starters"] = {
            [21217] = true, -- Lurker
            [21216] = true, -- Hydross
            -- Need Stuff from Shatter Pack
            -- Need Stuff from Tide Pack
        },
        ["version"] = 1,
    },
    -- TK
    [550] = {
        ["zoneName"] = "TK",
        ["zoneIcon"] = 135739,
        ["special"] = {},
        ["bosses"] = {
            ["solarian"] = {
                ["id"] = 18805,
                ["displayId"] = 18239,
                ["name"] = "High Astromancer Solarion",
                ["order"] = 1,
            },
            ["alar"] = {
                ["id"] = 19514,
                ["displayId"] = 18945,
                ["name"] = "Al'ar",
                ["order"] = 2,
            },
            ["void"] = {
                ["id"] = 19516,
                ["displayId"] = 18951,
                ["name"] = "Void Reaver",
                ["order"] = 3,
            },
            ["kael"] = {
                ["id"] = 19622,
                ["displayId"] = 20023,
                ["name"] = "Kael'thas Sunstrider",
                ["order"] = 4,
            },
        },
        ["trash"] = {
            ["legionnaire"] = {
                ["ids"] = {
                    [20031] = true,
                },
                ["name"] = "Bloodwarder Legionnaire",
                ["amount"] = 11,
                ["order"] = 1,
                ["displayId"] = 19386,
            },
            ["vindicator"] = {
                ["ids"] = {
                    [20032] = true,
                },
                ["name"] = "Bloodwarder Vindicator",
                ["amount"] = 3,
                ["order"] = 2,
                ["displayId"] = 19388,
            },
            ["squire"] = {
                ["ids"] = {
                    [20036] = true,
                },
                ["name"] = "Bloodwarder Squire",
                ["amount"] = 12,
                ["order"] = 3,
                ["displayId"] = 19394,
            },
            ["falconer"] = {
                ["ids"] = {
                    [20037] = true,
                },
                ["name"] = "Tempest Falconer",
                ["amount"] = 4,
                ["order"] = 4,
                ["displayId"] = 19398,
            },
            ["hawk"] = {
                ["ids"] = {
                    [20039] = true,
                },
                ["name"] = "Phoenix-Hawk",
                ["amount"] = 4,
                ["order"] = 5,
                ["displayId"] = 19299,
            },
            ["devastator"] = {
                ["ids"] = {
                    [20040] = true,
                },
                ["name"] = "Crystalcore Devastator",
                ["amount"] = 4,
                ["order"] = 6,
                ["displayId"] = 19410,
            },
            ["sentinel"] = {
                ["ids"] = {
                    [20041] = true,
                },
                ["name"] = "Crystalcore Sentinel",
                ["amount"] = 10,
                ["order"] = 7,
                ["displayId"] = 19300,
            },
            ["lord"] = {
                ["ids"] = {
                    [20046] = true,
                },
                ["name"] = "Astromancer Lord",
                ["amount"] = 1,
                ["order"] = 8,
                ["displayId"] = 19423,
            },
            ["scryer"] = {
                ["ids"] = {
                    [20045] = true,
                },
                ["name"] = "Nether Scryer",
                ["amount"] = 2,
                ["order"] = 9,
                ["displayId"] = 19474,
            },
            ["mage"] = {
                ["ids"] = {
                    [20047] = true,
                },
                ["name"] = "Crimson Hand Battle Mage",
                ["amount"] = 4,
                ["order"] = 10,
                ["displayId"] = 19499,
            },
        },
        ["starters"] = {
            [20034] = true, -- Star Scryer
            [20032] = true, -- Bloodwarder Vindicator
            [20031] = true, -- Bloodwarder Legionnaire
            [20033] = true, -- Astromancer
            [20036] = true, -- Bloodwarder Squire
            [20035] = true, -- Bloodwarder Marshal
        },
        ["version"] = 1,
    },
    [564] = {
        ["zoneName"] = "Black Temple",
        ["zoneIcon"] = 135739,
        ["special"] = {},
        ["bosses"] = {
            ["najentus"] = {
                ["id"] = 22887,
                ["displayId"] = 21174,
                ["name"] = "High Warlord Naj'entus",
                ["order"] = 1,
            },
            ["supremus"] = {
                ["id"] = 22898,
                ["displayId"] = 21145,
                ["name"] = "Supremus",
                ["order"] = 2,
            },
            ["shade"] = {
                ["id"] = 22841,
                ["displayId"] = 21357,
                ["name"] = "Shade of Akama",
                ["order"] = 3,
            },
            ["gorefiend"] = {
                ["id"] = 22871,
                ["displayId"] = 21254,
                ["name"] = "Teron Gorefiend",
                ["order"] = 4,
            },
            ["bloodboil"] = {
                ["id"] = 22948,
                ["displayId"] = 21443,
                ["name"] = "Gurtogg Bloodboil",
                ["order"] = 5,
            },
            ["reliquary"] = {
                ["id"] = 23420,
                ["displayId"] = 21484,
                ["name"] = "Reliquary of Souls",
                ["order"] = 6,
            },
            ["mother"] = {
                ["id"] = 22947,
                ["displayId"] = 21252,
                ["name"] = "Mother Shahraz",
                ["order"] = 6,
            },
            ["council"] = {
                ["id"] = 22951,
                ["displayId"] = 21419,
                ["name"] = "Illidari Council",
                ["order"] = 7,
            },
            ["illidan"] = {
                ["id"] = 22917,
                ["displayId"] = 21135,
                ["name"] = "Illidan Stormrage",
                ["order"] = 8,
            },
        },
        ["trash"] = {
            ["spawns"] = {
                ["ids"] = {
                    [22883] = true,
                },
                ["name"] = "Aqueous Spawn",
                ["amount"] = 12,
                ["order"] = 1,
                ["displayId"] = 5492,
            },
            ["nightlords"] = {
                ["ids"] = {
                    [22855] = true,
                },
                ["name"] = "Illidari Nightlord",
                ["amount"] = 2,
                ["order"] = 2,
                ["displayId"] = 19991,
            },
            ["behemoths"] = {
                ["ids"] = {
                    [23196] = true,
                },
                ["name"] = "Bonechewer Behemoth",
                ["amount"] = 4,
                ["order"] = 3,
                ["displayId"] = 21490,
            },
            ["torments"] = {
                ["ids"] = {
                    [22956] = true,
                },
                ["name"] = "Priestess of Torment",
                ["amount"] = 4,
                ["order"] = 4,
                ["displayId"] = 21456,
            },
            ["acolytes"] = {
                ["ids"] = {
                    [22939] = true,
                    [22955] = true,
                },
                ["name"] = "Temple Acolyte",
                ["amount"] = 71,
                ["order"] = 5,
                ["displayId"] = 21449,
            },
            ["sentinels"] = {
                ["ids"] = {
                    [23394] = true,
                },
                ["name"] = "Promenade Sentinels",
                ["amount"] = 4,
                ["order"] = 6,
                ["displayId"] = 21460,
            }
        },
        ["starters"] = {
            [22884] = true, -- Leviathan 
        },
        ["version"] = 1,
    },
    [534] = {
        ["zoneName"] = "Mount Hyjal",
        ["zoneIcon"] = 135739,
        ["special"] = {},
        ["bosses"] = {
            ["winterchill"] = {
                ["id"] = 17767,
                ["displayId"] = 17444,
                ["name"] = "Rage Winterchill",
                ["order"] = 1,
            },
            ["antheron"] = {
                ["id"] = 17808,
                ["displayId"] = 21069,
                ["name"] = "Anetheron",
                ["order"] = 2,
            },
            ["kazrogal"] = {
                ["id"] = 17888,
                ["displayId"] = 17886,
                ["name"] = "Kaz'rogal",
                ["order"] = 3,
            },
            ["azgalor"] = {
                ["id"] = 17842,
                ["displayId"] = 18526,
                ["name"] = "Azgalor",
                ["order"] = 4,
            },
            ["archimonde"] = {
                ["id"] = 17968,
                ["displayId"] = 20939,
                ["name"] = "Archimonde",
                ["order"] = 5,
            },
        },
        ["trash"] = {},
        ["starters"] = {
            [17895] = true -- Ghoul
        },
        ["version"] = 1,
    },
    [580] = {
        ["zoneName"] = "Sunwell Plateau",
        ["zoneIcon"] = 18139,
        ["special"] = {},
        ["bosses"] = {
            ["kalcegos"] = {
                ["id"] = 24892,
                ["displayId"] = 23345,
                ["name"] = "Kalcegos",
                ["emote"] = "I'm never on the... losing... side!",
                ["eId"] = 724,
                ["order"] = 1,
            },
            ["brutallus"] = {
                ["id"] = 24882,
                ["displayId"] = 22711,
                ["name"] = "Brutallus",
                ["order"] = 2,
            },
            ["felmyst"] = {
                ["id"] = 25038,
                ["displayId"] = 22838,
                ["name"] = "Felmyst",
                ["order"] = 3,
            },
            ["eredarTwins"] = {
                ["id"] = 25166,
                ["displayId"] = 23334,
                ["name"] = "Eredar Twins",
                ["order"] = 4,
            },
            ["muru"] = {
                ["id"] = 25840,
                ["displayId"] = 23428,
                ["name"] = "M'uru",
                ["order"] = 5,
            },
            ["kilJaeden"] = {
                ["id"] = 25315,
                ["displayId"] = 23200,
                ["name"] = "Kil'jaeden",
                ["order"] = 6,
            },
        },
        ["trash"] = {
            ["protectors"] = {
                ["ids"] = {
                    [25507] = true,
                },
                ["name"] = "Sunblade Protector",
                ["amount"] = 5,
                ["order"] = 1,
                ["displayId"] = 23240,
            },
            ["sunblades"] = {
                ["ids"] = {
                    [25363] = true,
                    [25367] = true,
                    [25368] = true,
                    [25369] = true,
                    [25370] = true,
                    [25371] = true,
                },
                ["name"] = "Sunblade Enemies",
                ["amount"] = 65,
                ["order"] = 2,
                ["displayId"] = 23154,
            },
            ["shadowswords"] = {
                ["ids"] = {
                    [25373] = true,
                    [25483] = true,
                    [25486] = true,
                    [25506] = true,
                    [25837] = true,
                },
                ["name"] = "Shadowsword Enemies",
                ["amount"] = 26,
                ["order"] = 3,
                ["displayId"] = 23473,
            },
        },
        ["starters"] = {
            [25507] = true, -- Protector
            [25363] = true,
            [25367] = true,
            [25368] = true,
            [25369] = true,
            [25370] = true,
            [25371] = true,
        },
        ["version"] = 1,
    },
    [533] = {
        ["zoneName"] = "Naxxramas",
        ["zoneIcon"] = 17252,
        ["special"] = {},
        ["bosses"] = {
            ["razuvious"] = {
                ["id"] = 16061,
                ["displayId"] = 16582,
                ["name"] = "Instructor Razuvious",
                ["order"] = 1,
            },
            ["gothik"] = {
                ["id"] = 16060,
                ["displayId"] = 16279,
                ["name"] = "Gothik the Harvester",
                ["order"] = 2,
            },
            ["4hm"] = {
                ["id"] = 16063,
                ["displayId"] = 16154,
                ["name"] = "The Four Horsemen",
                ["order"] = 3,
            },
            ["patchwerk"] = {
                ["id"] = 16028,
                ["displayId"] = 16174,
                ["name"] = "Patchwerk",
                ["order"] = 4,
            },
            ["grobbulus"] = {
                ["id"] = 15931,
                ["displayId"] = 16035,
                ["name"] = "Grobbulus",
                ["order"] = 5,
            },
            ["gluth"] = {
                ["id"] = 15932,
                ["displayId"] = 16064,
                ["name"] = "Gluth",
                ["order"] = 6,
            },            
            ["thaddius"] = {
                ["id"] = 15928,
                ["displayId"] = 16137,
                ["name"] = "Thaddius",
                ["order"] = 7,
            },            
            ["noth"] = {
                ["id"] = 15954,
                ["displayId"] = 16590,
                ["name"] = "Noth the Plaguebringer",
                ["order"] = 8,
            },
            ["heigan"] = {
                ["id"] = 15936,
                ["displayId"] = 16309,
                ["name"] = "Heigan the Unclean",
                ["order"] = 9,
            },            
            ["loatheb"] = {
                ["id"] = 16011,
                ["displayId"] = 16110,
                ["name"] = "Loatheb",
                ["order"] = 10,
            },            
            ["anub"] = {
                ["id"] = 15956,
                ["displayId"] = 15931,
                ["name"] = "Anub'Rekhan",
                ["order"] = 11,
            },            
            ["faerlina"] = {
                ["id"] = 15953,
                ["displayId"] = 15940,
                ["name"] = "Grand Widow Faerlina",
                ["order"] = 12,
            },            
            ["maexxna"] = {
                ["id"] = 15952,
                ["displayId"] = 15928,
                ["name"] = "Maexxna",
                ["order"] = 13,
            },            
            ["sapphiron"] = {
                ["id"] = 15989,
                ["displayId"] = 16033,
                ["name"] = "Sapphiron",
                ["order"] = 14,
            },            
            ["kelthuzad"] = {
                ["id"] = 15990,
                ["displayId"] = 15945,
                ["name"] = "Kel'Thuzad",
                ["order"] = 15,
            },
        },
        ["trash"] = {
            ["gargoyles"] = {
                ["ids"] = {
                    [16168] = true,
                },
                ["name"] = "Stoneskin Gargoyle",
                ["amount"] = 6,
                ["order"] = 1,
                ["displayId"] = 14710,
                ["mapIds"] = {
                    [165] = true,
                },
            },
        },
        ["starters"] = {
            [15977] = true, -- Skitterer
            [15975] = true, -- Carrion Spinner
            [15974] = true, -- Carrion Creeper
            [16168] = true, -- Gargoyle
            [16244] = true, -- Ghoul
            [16243] = true, -- Slime
            [16164] = true, -- Shade
            [16165] = true, -- Mage
            [16146] = true, -- DK
            [16017] = true, -- Golem
            [16018] = true, -- Retcher
        },
        ["version"] = 1,
    }
}

local logic = wa.GetLogicById("OCT_SpeedrunTimer");
logic.bannedSpells = bannedSpells;
logic.zonesDb = zonesDb;