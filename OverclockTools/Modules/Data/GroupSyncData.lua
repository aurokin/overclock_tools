local oct = OverclockTools;
local util = oct.Utility;

-- Check Talents, Infer Role & Spec, Record Talent Data
local DPS = "DPS";
local TANK = "TANK";
local HEALER = "HEALER";

local DRUID = "DRUID";
local HUNTER = "HUNTER";
local MAGE = "MAGE";
local PALADIN = "PALADIN";
local PRIEST = "PRIEST";
local ROGUE = "ROGUE";
local SHAMAN = "SHAMAN";
local WARLOCK = "WARLOCK";
local WARRIOR = "WARRIOR";

-- Druid
local BALANCE = "BALANCE";
local FERAL = "FERAL";
local RESTORATION = "RESTORATION";

-- Hunter
local BEAST_MASTERY = "BEAST MASTERY";
local MARKSMANSHIP = "MARKSMANSHIP";
local SURVIVAL = "SURVIVAL";

-- Mage
local ARCANE = "ARCANE";
local FIRE = "FIRE";
local FROST = "FROST";

-- Paladin
local HOLY = "HOLY";
local PROTECTION = "PROTECTION";
local RETRIBUTION = "RETRIBUTION";

-- Priest
local DISCIPLINE = "DISCIPLINE"
-- HOLY
local SHADOW = "SHADOW";

-- Rogue
local ASSASSINATION = "ASSASSINATION";
local COMBAT = "COMBAT";
local SUBTLETY = "SUBTLETY";

-- Shaman
local ELEMENTAL = "ELEMENTAL";
local ENHANCEMENT = "ENHANCEMENT";
-- RESTORATION

-- Warlock
local AFFLICTION = "AFFLICTION";
local DEMONOLOGY = "DEMONOLOGY";
local DESTRUCTION = "DESTRUCTION";

-- Warrior
local ARMS = "ARMS";
local FURY = "FURY";
-- PROTECTION

local classData = {
    [DRUID] = {
        [BALANCE] = true,
        [FERAL] = true,
        [RESTORATION] = true,
    },
    [HUNTER] = {
        [BEAST_MASTERY] = true,
        [MARKSMANSHIP] = true,
        [SURVIVAL] = true,
    },
    [MAGE] = {
        [ARCANE] = true,
        [FIRE] = true,
        [FROST] = true,
    },
    [PALADIN] = {
        [HOLY] = true,
        [PROTECTION] = true,
        [RETRIBUTION] = true,
    },
    [PRIEST] = {
        [DISCIPLINE] = true,
        [HOLY] = true,
        [SHADOW] = true,
    },
    [ROGUE] = {
        [ASSASSINATION] = true,
        [COMBAT] = true,
        [SUBTLETY] = true,
    },
    [SHAMAN] = {
        [ELEMENTAL] = true,
        [ENHANCEMENT] = true,
        [RESTORATION] = true,
    },
    [WARLOCK] = {
        [AFFLICTION] = true,
        [DEMONOLOGY] = true,
        [DESTRUCTION] = true,
    },
    [WARRIOR] = {
        [ARMS] = true,
        [FURY] = true,
        [PROTECTION] = true,
    }
}

local talentData = {
    [DRUID] = {
        -- 1, 19
        ["Improved Faerie Fire"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 19,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Force of Nature"] = {
            ["spellId"] = 33831,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 21,
            },
            ["role"] = DPS,
            ["spec"] = BALANCE,
            ["track"] = false,
        },
        ["Mangle"] = {
            ["spellId"] = 33987,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 21,
            },
            ["role"] = TANK,
            ["spec"] = FERAL,
            ["track"] = false,
        },
        ["Nature's Swiftness"] = {
            ["spellId"] = 17116,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 11,
            },
            ["role"] = HEALER,
            ["spec"] = RESTORATION,
            ["track"] = true,
        },
    },
    [HUNTER] = {
        ["Intimidation"] = {
            ["spellId"] = 19577,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 13,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Bestial Wrath"] = {
            ["spellId"] = 19574,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 18,
            },
            ["role"] = DPS,
            ["spec"] = BEAST_MASTERY,
            ["track"] = false,
        },
        ["Improved Hunter's Mark"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 3,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Scatter Shot"] = {
            ["spellId"] = 19503,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 12,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Scatter Shot"] = {
            ["spellId"] = 19503,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 12,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Trueshot Aura"] = {
            ["spellId"] = 27066,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 17,
            },
            ["role"] = DPS,
            ["spec"] = MARKSMANSHIP,
            ["track"] = false,
        },
        ["Silencing Shot"] = {
            ["spellId"] = 34490,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 20,
            },
            ["role"] = DPS,
            ["spec"] = MARKSMANSHIP,
            ["track"] = false,
        },
        ["Deterrence"] = {
            ["spellId"] = 19263,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 10,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Wyvern Sting"] = {
            ["spellId"] = 27068,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 20,
            },
            ["role"] = DPS,
            ["spec"] = SURVIVAL,
            ["track"] = true,
        },
        ["Expose Weakness"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 21,
            },
            ["role"] = DPS,
            ["spec"] = SURVIVAL,
            ["track"] = false,
        },
        ["Readiness"] = {
            ["spellId"] = 23989,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 23,
            },
            ["role"] = DPS,
            ["spec"] = SURVIVAL,
            ["track"] = true,
        },
    },
    [MAGE] = {
        ["Presence of Mind"] = {
            ["spellId"] = 12043,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 14,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Arcane Power"] = {
            ["spellId"] = 12042,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 20,
            },
            ["role"] = DPS,
            ["spec"] = ARCANE,
            ["track"] = true,
        },
        ["Combustion"] = {
            ["spellId"] = 11129,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 19,
            },
            ["role"] = DPS,
            ["spec"] = FIRE,
            ["track"] = true,
        },
        ["Dragon's Breath"] = {
            ["spellId"] = 33043,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 22,
            },
            ["role"] = DPS,
            ["spec"] = FIRE,
            ["track"] = true,
        },
        ["Icy Veins"] = {
            ["spellId"] = 12472,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 9,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Improved Blizzard"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 10,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Cold Snap"] = {
            ["spellId"] = 11958,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 15,
            },
            ["role"] = DPS,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Ice Barrier"] = {
            ["spellId"] = 33405,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 19,
            },
            ["role"] = DPS,
            ["spec"] = FROST,
            ["track"] = true,
        },
        ["Summon Water Elemental"] = {
            ["spellId"] = 31687,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 22,
            },
            ["role"] = DPS,
            ["spec"] = FROST,
            ["track"] = true,
        },
    },
    [PALADIN] = {
        ["Improved Lay on Hands"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 7,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Improved Blessing of Wisdom"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 10,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Holy Shock"] = {
            ["spellId"] = 33072,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 17,
            },
            ["role"] = HEALER,
            ["spec"] = HOLY,
            ["track"] = false,
        },
        ["Divine Illumination"] = {
            ["spellId"] = 31842,
            ["talents"] = {
                ["tabIndex"] = 1,
                ["talentIndex"] = 20,
            },
            ["role"] = HEALER,
            ["spec"] = HOLY,
            ["track"] = true,
        },
        ["Improved Hammer of Justice"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 11,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Blessing of Sanctuary"] = {
            ["spellId"] = 27168,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 14,
            },
            ["role"] = TANK,
            ["spec"] = PROTECTION,
            ["track"] = true,
        },
        ["Sacred Duty"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 16,
            },
            ["role"] = TANK,
            ["spec"] = PROTECTION,
            ["track"] = true,
        },
        ["Holy Shield"] = {
            ["spellId"] = 27179,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 19,
            },
            ["role"] = TANK,
            ["spec"] = PROTECTION,
            ["track"] = false,
        },
        ["Holy Shield"] = {
            ["spellId"] = 32700,
            ["talents"] = {
                ["tabIndex"] = 2,
                ["talentIndex"] = 22,
            },
            ["role"] = TANK,
            ["spec"] = PROTECTION,
            ["track"] = false,
        },
        ["Improved Blessing of Might"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 1,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Improved Seal of the Crusader"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 4,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Improved Retribution Aura"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 11,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Sanctity Aura"] = {
            ["spellId"] = 20218,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 14,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Improved Sanctity Aura"] = {
            ["spellId"] = nil,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 15,
            },
            ["role"] = nil,
            ["spec"] = nil,
            ["track"] = true,
        },
        ["Repentance"] = {
            ["spellId"] = 20066,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 19,
            },
            ["role"] = DPS,
            ["spec"] = RETRIBUTION,
            ["track"] = true,
        },
        ["Crusader Strike"] = {
            ["spellId"] = 35395,
            ["talents"] = {
                ["tabIndex"] = 3,
                ["talentIndex"] = 22,
            },
            ["role"] = DPS,
            ["spec"] = RETRIBUTION,
            ["track"] = false,
        },
    },
    [PRIEST] = {
        ["Divine Spirit"] = {
            ["spellId"] = 25312,
            ["talents"] = {},
            ["role"] = HEALER,
            ["spec"] = DISCIPLINE,
            ["track"] = false,
        },
        ["Circle of Healing"] = {
            ["spellId"] = 34866,
            ["talents"] = {},
            ["role"] = HEALER,
            ["spec"] = HOLY,
            ["track"] = false,
        }
    },
    [ROGUE] = {},
    [SHAMAN] = {
        ["Earth Shield"] = {
            ["spellId"] = 32594,
            ["talents"] = {},
            ["role"] = HEALER,
            ["spec"] = RESTORATION,
            ["track"] = false,
        },
        ["Mana Tide"] = {
            ["spellId"] = 16190,
            ["talents"] = {},
            ["role"] = HEALER,
            ["spec"] = RESTORATION,
            ["track"] = true,
        }
    },
    [WARLOCK] = {},
    [WARRIOR] = {
        ["Devastate"] = {
            ["spellId"] = 30022,
            ["talents"] = {},
            ["role"] = TANK,
            ["spec"] = PROTECTION,
            ["track"] = false,
        }
    },
}