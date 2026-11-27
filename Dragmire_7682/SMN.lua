local profile = {};
draginclude = gFunc.LoadFile('common\\draginclude.lua');

local Settings = {
    LateInitialized = {
        Initialized = false,
        TimeToUse = 0,
    },
    StatusArmorSwaps = {

    },
    CurrentLevel = 0,
    CutHP = false,
    GreedySpirit = false,
    FastCastValue = 0.04,
    MDT = false, -- /mdt
    PDT = false, -- /pdt
    DT = false,
    SpellSwap = true, -- Use this for if you don't want to gear swap while casting /swap
};

local sets = {
    Default_Priority = {
        Ammo = {'Hedgehog Bomb', 'Phtm. Tathlum', 'Fortune Egg'},
        Head = {'Evk. Horn +1', 'Shep. Bonnet', 'Dream Hat +1'},
        Neck = {'Jeweled Collar'},
        --Neck = {'Smn. Torque'},
        Ear1 = {'Merman\'s Earring', 'Phantom Earring'},
        Ear2 = {'Loquac. Earring', 'Reraise Earring'},
        Body = {'Yinyang Robe', 'Elder\'s Surcoat', 'Seer\'s Tunic', 'Dream Robe +1'},
        Hands = {'Zenith Mitts', 'Elder\'s Bracers', 'Carbuncle Mitts'},
        Ring1 = {'Evoker\'s Ring', 'Rajas Ring'},
        Ring2 = {'Merman\'s Ring', 'Ether Ring'},
        Back = {'Astute Cape', 'Trimmer\'s Mantle'},
        Waist = {'Hierarch Belt', 'Friar\'s Rope'},
        Legs = {'Zenith Slacks', 'Elder\'s Braguette', 'Seer\'s Slacks', 'Dream Trousers +1'},
        Feet = {'Rostrum Pumps', 'Elder\'s Sandals', 'Dream Boots +1'},
    },

    MDT_Priority = {
        Neck = {'Jeweled Collar'},
        Ear1 = {'Merman\'s Earring'},
        Ear2 = {'Merman\'s Earring'},
        Ring1 = {'Merman\'s Ring'},
        Ring2 = {'Merman\'s Ring'},
    },

    PDT_Priority = {
        Ring2 = {'Jelly Ring'},
        Back = {'Cheviot Cape'},
    },

    AvatarEngaged_Priority = { -- Perp Down + Pet Accuracy
        Ammo = {'Hedgehog Bomb'},
        Head = {'Shep. Bonnet'}, -- Pet Acc
        Ear2 = {'Beastly Earring'}, -- Pet Acc
        Body = {'Yinyang Robe', 'Austere Robe'}, -- Perp Down
        Hands = {'Nashira Gages'}, -- Perp Down
        Ring1 = {'Evoker\'s Ring'}, -- Perp Down
        Legs = {'Evk. Spats +1'}, -- Pet Acc
        Feet = {'Evk. Pigaches +1'} -- Perp Down, Pet Eva
    },

    AvatarEngagedCarby_Priority = { -- Perp Down + Pet Accuracy
        Ammo = {'Hedgehog Bomb'},
        Head = {'Shep. Bonnet'}, -- Pet Acc
        Ear2 = {'Beastly Earring'}, -- Pet Acc
        Body = {'Yinyang Robe'}, -- Perp Down
        Hands = {'Nashira Gages'}, -- Perp Down
        Ring1 = {'Evoker\'s Ring'}, -- Perp Down
        Legs = {'Evk. Spats +1'}, -- Pet Acc
        Feet = {'Summoner\'s Pgch.'} -- Pet Eva
    },

    -- Summoning Skill + Perp Down: 269 (Native) + 8 (Merits) + 44 (Gear) = 324
    -- Improvements: Bahamut's Staff (+5) = 329
    -- 45 - ceil( Skill Over Cap / 3) = 45 - ceil(55/3) - 5 = 45 - 18 - 5 = 22s
    AvatarEngagedSpirit_Priority = {
        Head = {'Evk. Horn +1'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Ear1 = {'Beastly Earring'}, -- Pet Acc
        Ear2 = {'Smn. Earring'}, -- +3
        Body = {'Yinyang Robe'}, -- Perp Down
        Hands = {'Smn. Bracers +1'}, -- +12
        Ring1 = {'Evoker\'s Ring'}, -- +10, Perp Down
        Back = {'Astute Cape'}, -- +5
        Legs = {'Summoner\'s Spats'}, -- -5s
        Feet = {'Nashira Crackows'} -- +5
    },

    -- 2 more Perp Down than other set
    GreedyAvatarEngagedSpirit_Priority = {
        Head = {'Evk. Horn +1'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Ear1 = {'Beastly Earring'}, -- Pet Acc
        Ear2 = {'Smn. Earring'}, -- +3
        Body = {'Yinyang Robe'}, -- Perp Down
        Hands = {'Nashira Gages'}, -- Perp Down
        Ring1 = {'Evoker\'s Ring'}, -- +10, Perp Down
        Back = {'Astute Cape'}, -- +5
        Legs = {'Summoner\'s Spats', 'Austere Slops'}, -- -5s
        Feet = {'Evk. Pigaches +1'} -- Perp Down, Pet Eva
    },

    MeleeEngagedAvatar_Priority = { -- 12% Haste, Staff +7, Acc +12, Attack +8, Perp Down -3
        Ammo = {'Tiphia Sting'}, -- Acc +2, Attack +2
        Head = {'Nashira Turban'}, -- Haste 2%
        Neck = {'Temp. Torque'}, -- Staff Skill +7
        Ear1 = {'Ethereal Earring'}, -- Attack +5
        Ear2 = {'Merman\'s Earring'}, -- Attack +6
        Body = {'Nashira Manteel'}, -- Haste 3%
        Hands = {'Nashira Gages'}, -- Perp Down, Haste 1%
        Ring1 = {'Evoker\'s Ring'}, -- Perp Down
        Ring2 = {'Toreador\'s Ring'}, -- Acc +7
        Waist = {'Swift Belt'}, -- Haste 4%, Acc +3, Attack -5
        Legs = {'Nashira Seraweels'}, -- Haste 2%
        Feet = {'Evk. Pigaches +1'}, -- Perp Down 
    },

    MeleeEngaged_Priority = { -- 12% Haste + Support
        Ammo = {'Tiphia Sting'},
        Head = {'Nashira Turban'}, -- 2%
        Neck = {'Temp. Torque'},
        Ear1 = {'Ethereal Earring'},
        Ear2 = {'Beastly Earring'},
        Body = {'Nashira Manteel'}, -- 3%
        Hands = {'Nashira Gages'}, -- 1%
        Ring2 = {'Toreador\'s Ring'},
        Waist = {'Swift Belt'}, -- 4%
        Legs = {'Nashira Seraweels'}, -- 2%
    },

    BPDelay_Priority = {
        Head = {'Summoner\'s Horn'}, -- -3
        Body = {'Yinyang Robe', 'Austere Robe'}, -- -5
        Hands = {'Smn. Bracers +1'}, -- -2
        Legs = {'Summoner\'s Spats'}, -- -2
        Feet = {'Summoner\'s Pgch.'}, -- -2
    },

    PetAccBP_Priority = { -- Summoning Skill +47, Pet Accuracy
        Head = {'Evk. Horn +1', 'Shep. Bonnet'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Ear2 = {'Beastly Earring'}, -- Pet Accuracy+
        Body = {'Summoner\'s Doublet'}, -- Pet Crit Rate+
        Hands = {'Smn. Bracers +1'}, -- +12, Pet Accuracy+
        Ring1 = {'Evoker\'s Ring'}, -- +10
        Back = {'Astute Cape'}, -- +5
        Legs = {'Austere Slops'}, -- +3
        Feet = {'Nashira Crackows'} -- +5
    };

    PetAccBPMultiHit_Priority = { -- Summoning Skill +44, Pet Accuracy
        Head = {'Evk. Horn +1', 'Shep. Bonnet'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Ear2 = {'Beastly Earring'}, -- Pet Accuracy+
        Body = {'Summoner\'s Doublet'}, -- Pet Crit Rate+
        Hands = {'Smn. Bracers +1'}, -- +12, Pet Accuracy+
        Ring1 = {'Evoker\'s Ring'}, -- +10
        Back = {'Astute Cape'}, -- +5
        Legs = {'Evk. Spats +1'}, -- Avatar: Accuracy
        Feet = {'Nashira Crackows'} -- +5
    };

    PetMAcc_Priority = { -- Summoning Skill +47, Pet Magic Accuracy
        Head = {'Evk. Horn +1', 'Shep. Bonnet'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Hands = {'Smn. Bracers +1'}, -- +12, Pet Accuracy+
        Ring1 = {'Evoker\'s Ring'}, -- +10
        Back = {'Astute Cape'}, -- +5
        Legs = {'Austere Slops'}, -- +3
        Feet = {'Nashira Crackows'} -- +5
    };

    SummonSkill_Priority = { -- Summoning Skill +47
        Head = {'Evk. Horn +1'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Hands = {'Smn. Bracers +1'}, -- +12
        Ring1 = {'Evoker\'s Ring'}, -- +10
        Back = {'Astute Cape'}, -- +5
        Legs = {'Austere Slops'}, -- +3
        Feet = {'Nashira Crackows'} -- +5
    };

    PetMAB_Priority = {-- Summoning Skill +47, Pet Magic Accuracy
        Head = {'Evk. Horn +1', 'Shep. Bonnet'}, -- +5
        Neck = {'Smn. Torque'}, -- +7
        Hands = {'Smn. Bracers +1'}, -- +12, Pet Accuracy+
        Ring1 = {'Evoker\'s Ring'}, -- +10
        Back = {'Astute Cape'}, -- +5
        Legs = {'Austere Slops'}, -- +3
        Feet = {'Nashira Crackows'} -- +5
    },

    WeaponSkillSpiritTaker_Priority = { -- INT +28, MND +21, Staff Skill +7, Attack +6, DA +1%, STR +7, DEX +5
        Ammo = {'Phtm. Tathlum'}, -- INT +2
        Head = {'Evk. Horn +1'}, -- INT +6, MND +6
        Neck = {'Temp. Torque'}, -- Staff Skill +7
        Ear1 = {'Merman\'s Earring'}, -- Attack +6
        Ear2 = {'Brutal Earring'}, -- DA +5%
        Body = {'Elder\'s Surcoat'}, -- INT +1
        Hands = {'Errant Cuffs'}, -- INT +5
        Ring1 = {'Rajas Ring'}, -- STR +5, DEX +5
        Ring2 = {'Aqua Ring'}, -- MND +5, STR +2
        Back = {'Prism Cape'}, -- INT +4, MND +4
        Waist = {'Druid\'s Rope'}, -- INT +1, MND +1
        Legs = {'Austere Slops'}, -- INT +2, MND +2
        Feet = {'Rostrum Pumps'}, -- INT +3, MND +3
    },

    CutHP_Priority = { -- INT +43, MND +24, Acc -5
        Ammo = {'Happy Egg'}, -- INT +2
        Head = {'Nashira Turban'}, -- INT +3
        Neck = {'Temp. Torque'}, -- Staff Skill +7
        Ear1 = {'Beastly Earring'}, -- INT +1
        Ear2 = {'Brutal Earring'}, -- DA +1%
        Body = {'Errant Hpl.'}, -- INT +10, MND +10, DEX -7
        Hands = {'Errant Cuffs'}, -- INT +5
        Ring1 = {'Snow Ring'}, -- INT +5
        Ring2 = {'Snow Ring'}, -- INT +5
        Back = {'Prism Cape'}, -- INT +3, MND +3
        Waist = {'Swift Belt'},
        Legs = {'Mahatma Slops'}, -- INT +7, MND +7, DEX -5
        Feet = {'Nashira Crackows'}, -- INT +3, MND +3
    },

    Precast_Priority = { -- FC 4%
        Ear2 = {'Loquac. Earring'}, -- 2%
        Feet = {'Rostrum Pumps'}, -- -1s
    },

    PrecastSpirit_Priority = { -- FC 2%, -1s
        Ear2 = {'Loquac. Earring'}, -- 2%
        Feet = {'Evoker\'s Boots'}, -- 2%
    },

    PrecastAvatar_Priority = { -- FC 2%, -1s
        Ear2 = {'Loquac. Earring'}, -- 2%
        Feet = {'Evoker\'s Boots'}, -- -1s
    },

    Midcast_Priority = { -- FC 4%, Haste 12%
        Head = {'Nashira Turban'}, -- Haste 2%
        Ear2 = {'Loquac. Earring'}, -- 2%
        Body = {'Nashira Manteel'}, -- Haste 3%
        Hands = {'Nashira Gages'}, -- Perp Down, Haste 1%
        Waist = {'Swift Belt'}, -- Haste 4%, Acc +3, Attack -5
        Legs = {'Nashira Seraweels'}, -- Haste 2%
        Feet = {'Rostrum Pumps'}, -- 2%
    },

    -- 4 SIRD Merits = 8%
    -- 25% + 8% + 30% = 63% (83% w/ Aquaveil)
    SIRDWeapons_Priority = {
        Main = {'Hermit\'s Wand'}, -- 25%
        Sub = {'Genbu\'s Shield'}, -- PDT -10%
    },

    -- 50% + 8% + 30% = 88% (108% w/ Aquaveil)
    SIRDNINWeapons_Priority = {
        Main = {'Hermit\'s Wand'}, -- 25%
        Sub = {'Hermit\'s Wand'}, -- 25%
    },

    -- 30%
    SIRD_Priority = {
        Head = {'Nashira Turban'}, -- 10%
        Neck = {'Willpower Torque'}, -- 5%
        Waist = {'Druid\'s Rope'}, -- 10%
        Feet = {'Mountain Gaiters'}, -- 5%
    },

    -- 25%
    SIRDLow_Priority = {
        Head = {'Nashira Turban'}, -- 10%
        Neck = {'Willpower Torque'}, -- 5%
        Waist = {'Druid\'s Rope'}, -- 10%
        --Feet = {'Mountain Gaiters'}, -- 5%
    },

    IdleTown_Priority = {
        Head = {'Nashira Turban'},
        Ear1 = {'Ethereal Earring'},
        Body = {'Yinyang Robe'},
        Hands = {'Zenith Mitts'},
        Ring1 = {'Evoker\'s Ring'},
        Legs = {'Nashira Seraweels'},
        Feet = {'Rostrum Pumps'}
    },

    StyleLock = {
        Main = 'Auster\'s Staff',
        Head = 'Nashira Turban',
        Body = 'Nashira Manteel',
        Hands = 'Nashira Gages',
        Legs = 'Nashira Seraweels',
        Feet = 'Rostrum Pumps',
    },

    StyleLockHot = {
        Main = 'Mercurial Pole',
        Head = 'Nashira Turban',
        Body = 'Galka Gilet +1',
        --Hands = 'Nashira Gages',
        Legs = 'Nashira Seraweels',
        Feet = 'Nashira Crackows',
    },

    StyleLock2 = {
        Head = 'Summoner\'s Horn',
        Body = 'Goblin Suit',
        --Body = 'Eerie Cloak',
        --Body = 'Errant Hpl.',
        --Hands = 'Zenith Mitts',
        --Legs = 'Austere Slops',
        --Feet = 'Nashira Crackows',
    },

    StyleLock3 = {
        Main = 'Mercurial Pole',
        --Head = 'Nashira Turban',
        --Body = 'Nashira Manteel',
        Body = 'Eerie Cloak',
        Hands = 'Zenith Mitts',
        Legs = 'Zenith Slacks',
        Feet = 'Evoker\'s Boots',
    },

    StyleLockHydra = {
        Main = 'Vulcan\'s Staff',
        Head = 'Hydra Cap',
        Body = 'Hydra Jupon',
        Hands = 'Smn. Bracers +1',
        Legs = 'Hydra Hose',
        Feet = 'Hydra Boots',
    },

    StyleLockSummer = {
        Head = 'Shep. Bonnet',
        Body = 'Elder Gilet +1',
        --Hands = 'Scp. Gauntlets',
        Legs = 'Elder Trunks',
        --Feet = 'Homam Gambieras',
    },

    HMP_Priority = {
        Ear1 = {'Relaxing Earring'},
        Body = {'Errant Hpl.'},
        Waist = {'Hierarch Belt'},
    },

    ConjurersRing_Priority = {
        --Ring2 = {'Conjurer\'s Ring'}
    },

    Doublet_Priority = {
        Body = {'Summoner\'s Dblt.'},
    },

    Horn_Priority = {
        Head = {'Summoner\'s Horn'},
    },

    Fire_Priority = {
        Main = {'Vulcan\'s Staff'},
    },

    Ice_Priority = {
        Main = {'Aquilo\'s Staff'},
    },

    Wind_Priority = {
        Main = {'Auster\'s Staff'},
    },

    Earth_Priority = {
        Main = {'Terra\'s Staff'},
    },

    Thunder_Priority = {
        Main = {'Jupiter\'s Staff'},
    },

    Water_Priority = {
        Main = {'Neptune\'s Staff'},
    },

    Light_Priority = {
        Main = {'Apollo\'s Staff'},
    },

    Dark_Priority = {
        Main = {'Pluto\'s Staff'},
    },

    KirinsPole_Priority = {
        Main = {'Kirin\'s Pole'},
    },

    EXPRing = {
        Ring1 = 'Chariot Band',
    },

    Warp = {
        Main = 'Warp Cudgel',
    },

    Sneak_Priority = {
        Feet = {'Dream Boots +1'},
    },

    Invisible_Priority = {
        Hands = {'Dream Mittens +1'},
    },

    -- MND +57 (131 Total): Enhancing Magic Skill + 3×MND - 190 --> 105 + 3*136 - 190 = 320 (350 cap) Every MND is 3 points
    -- How to improve (+101 HP improvement): 1 Communion Earring (+6 HP), Mahatma Hpl. (+3 HP), Mahatma Pigaches (+9 HP), Ajari Beads (+3)
    Stoneskin_Priority = {
        --Main = {'Kirin\'s Pole'}, -- MND +10
        Head = {'Evk. Horn +1'}, -- MND +6
        Neck = {'Faith Torque'}, -- MND +5
        Ear1 = {{Name = 'Cmn. Earring', Priority = 0}}, -- MND +2
        Ear2 = {'Loquac. Earring'},
        Body = {'Errant Hpl.'}, -- MND +10
        Hands = {'Dvt. Mitts +1'}, -- MND +5 
        Ring1 = {'Aqua Ring'}, -- MND +5
        Ring2 = {'Aqua Ring'}, -- MND +5
        Back = {'Prism Cape'}, -- MND +4
        Legs = {'Mahatma Slops'}, -- MND +8
        Feet = {'Rostrum Pumps'}, -- MND +3
    },

    -- MND +37, Enfeebling +17, Macc +3
    EnfeeblingMND_Priority = {
        Head = {'Evk. Horn +1'}, -- MND +6
        Neck = {'Enfeebling Torque'}, -- Enfeebling +7
        Ear1 = {{Name = 'Cmn. Earring', Priority = 0}}, -- MND +2
        Ear2 = {'Loquac. Earring'},
        Body = {'Errant Hpl.'}, -- MND +10
        Hands = {'Dvt. Mitts +1'}, -- MND +6
        Ring1 = {'Aqua Ring'}, -- MND +5
        Ring2 = {'Aqua Ring'}, -- MND +5
        Back = {'Altruistic Cape'}, -- Enfeebling +5
        Legs = {'Nashira Seraweels'}, -- Enfeebling +5, Macc +3
        Feet = {'Rostrum Pumps'}, -- MND +3
    },

    -- INT +35, Enfeebling +17, Macc +3
    EnfeeblingINT_Priority = {
        Head = {'Evk. Horn +1'}, -- INT +6
        Neck = {'Enfeebling Torque'}, -- Enfeebling +7
        Ear1 = {'Phantom Earring'}, -- INT +1
        Ear2 = {'Loquac. Earring'},
        Body = {'Errant Hpl.'}, -- INT +10
        Hands = {'Errant Cuffs'}, -- INT +5 
        Ring2 = {'Snow Ring'}, -- INT +5
        Ring2 = {'Snow Ring'}, -- INT +5
        Back = {'Altruistic Cape'}, -- Enfeebling +5
        Legs = {'Nashira Seraweels'}, -- Enfeebling +5, Macc +3
        Feet = {'Rostrum Pumps'}, -- INT +3
    },
};

profile.Sets = sets;

local SmnConfig = {
    Summons = {
        Carbuncle = { -- Free
            Name = 'Carbuncle',
            Rage1 = 'Poison Nails',
            Rage2 = 'Meteorite',
            Rage3 = '',
            Rage4 = '',
            AstralFlow = 'Searing Light',
            Ward1 = 'Healing Ruby',
            Ward2 = 'Shining Ruby',
            Ward3 = 'Healing Ruby II',
            Ward4 = '',
            Nuke = '',
        },
        Ifrit = { --8/tick
            Name = 'Ifrit',
            Rage1 = 'Punch',
            Rage2 = 'Burning Strike',
            Rage3 = 'Double Punch',
            Rage4 = 'Flaming Crush',
            AstralFlow = 'Inferno',
            Ward1 = 'Crimson Howl',
            Ward2 = '',
            Ward3 = '',
            Ward4 = '',
            Nuke = 'Fire IV',
        },
        Titan = { --8/tick
            Name = 'Titan',
            Rage1 = 'Rock Throw',
            Rage2 = 'Rock Buster',
            Rage3 = 'Megalith Throw',
            Rage4 = 'Mountain Buster',
            AstralFlow = 'Earthen Fury',
            Ward1 = 'Earthen Ward',
            Ward2 = '',
            Ward3 = '',
            Ward4 = '',
            Nuke = '',
        },
        Leviathan = { --8/tick
            Name = 'Leviathan',
            Rage1 = 'Barracuda Dive',
            Rage2 = 'Tail Whip',
            Rage3 = 'Spinning Dive',
            Rage4 = '',
            AstralFlow = 'Tidal Wave',
            Ward1 = 'Slowga',
            Ward2 = 'Spring Water',
            Ward3 = '',
            Ward4 = '',
            Nuke = 'Water IV',
        },
        Garuda = { --8/tick
            Name = 'Garuda',
            Rage1 = 'Claw',
            Rage2 = 'Predator Claws',
            Rage3 = '',
            Rage4 = '',
            AstralFlow = 'Aerial Blast',
            Ward1 = 'Aerial Armor',
            Ward2 = 'Whispering Wind',
            Ward3 = 'Hastega',
            Ward4 = '',
            Nuke = 'Aero IV',
        },
        Shiva = { --8/tick
            Name = 'Shiva',
            Rage1 = 'Axe Kick',
            Rage2 = 'Double Slap',
            Rage3 = 'Rush',
            Rage4 = '',
            AstralFlow = 'Diamond Dust',
            Ward1 = 'Frost Armor',
            Ward2 = 'Sleepga',
            Ward3 = '',
            Ward4 = '',
            Nuke = 'Blizzard IV',
        },
        Ramuh = { --8/tick
            Name = 'Ramuh',
            Rage1 = 'Shock Strike',
            Rage2 = 'Thunderspark',
            Rage3 = 'Chaotic Strike',
            Rage4 = '',
            AstralFlow = 'Judgment Bolt',
            Ward1 = 'Rolling Thunder',
            Ward2 = 'Lightning Armor',
            Ward3 = '',
            Ward4 = '',
            Nuke = 'Thunder IV',
        },
        Fenrir = { --7/tick
            Name = 'Fenrir',
            Rage1 = 'Moonlit Charge',
            Rage2 = 'Crescent Fang',
            Rage3 = 'Eclipse Bite',
            Rage4 = '',
            AstralFlow = 'Howling Moon',
            Ward1 = 'Lunar Cry',
            Ward2 = 'Lunar Roar',
            Ward3 = 'Ecliptic Howl',
            Ward4 = 'Ecliptic Growl',
            Nuke = '',
        },
        Diabolos = { --8/tick
            Name = 'Diabolos',
            Rage1 = 'Camisado',
            Rage2 = 'Nether Blast',
            Rage3 = '',
            Rage4 = '',
            AstralFlow = 'Ruinous Omen',
            Ward1 = 'Noctoshield',
            Ward2 = 'Dream Shroud',
            Ward3 = 'Somnolence',
            Ward4 = 'Nightmare',
            Nuke = '',
        },
    },
};

local ObiTable = {
    Fire = "Karin Obi",
    Earth = "Dorin Obi",
    --Water = "Suirin Obi",
    Wind = "Furin Obi",
    Ice = "Hyorin Obi",
    Thunder = "Rairin Obi",
    --Light = "Korin Obi",
    Dark = "Anrin Obi"
}

local ElementWeaknessTable = {
    Fire = "Water",
    Ice = "Fire",
    Wind = "Ice",
    Earth = "Wind",
    Thunder = "Earth",
    Water = "Thunder",
    Light = "Dark",
    Dark = "Light"
}

local obiBonus = function(spellElement)
    local environment = gData.GetEnvironment();
    local dayElement = environment.DayElement;
    local weatherElement = environment.WeatherElement;
    local isDoubleWeather = string.find(environment.Weather, "x2");

    local bonus = 0;
    if (spellElement == dayElement) then
        bonus = bonus + 10;
    end

    if (spellElement == weatherElement) then
        if (isDoubleWeather) then
            bonus = bonus + 25;
        else
            bonus = bonus + 10;
        end
    end

    if (dayElement == ElementWeaknessTable[spellElement]) then
        bonus = bonus - 10;
    end

    if (weatherElement == ElementWeaknessTable[spellElement]) then
        if (isDoubleWeather) then
            bonus = bonus - 25;
        else
            bonus = bonus - 10;
        end
    end

    return bonus;
end

local equipObiIfApplicable = function(spellElement)
    local obiBonus = obiBonus(spellElement);
    if (obiBonus > 0) then
        print("Obi Bonus: " .. obiBonus .. "%");
        gFunc.Equip("waist", ObiTable[spellElement]);
    end
end

local function HandleSmnCoreCommands(args)
    local pet = gData.GetPet();
    local target = gData.GetTarget();
    local targetText = ''

    if target ~= nil and target.Type == 'Monster' then
        targetText = 't' -- use <t> when we're targeting something
    else
        targetText = 'bt' -- use <bt> when we're not targeting something
    end

    if (args[1] == 'PetAtk') then
        AshitaCore:GetChatManager():QueueCommand(1, '/pet "Assault" <' .. targetText .. '>');
    elseif (args[1] == 'Rage1') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Rage1 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Rage1 .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'Rage2') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Rage2 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Rage2 .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'AstralFlow') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.AstralFlow .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.AstralFlow .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'Ward1') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Ward1 .. '" <stpc>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Ward1 .. '" <stnpc>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Ward1 .. '" <stpc>');
        end

    elseif (args[1] == 'Ward2') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Ward2 .. '" <stpc>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Ward2 .. '" <stpc>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Ward2 .. '" <stpc>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Ward2 .. '" <stpc>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Ward2 .. '" <me>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Ward2 .. '" <stnpc>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Ward2 .. '" <stpc>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Ward2 .. '" <stnpc>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Ward2 .. '" <me>');
        end

    elseif (args[1] == 'Ward3') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Ward3 .. '" <stpc>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Ward3 .. '" <me>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Ward3 .. '" <stpc>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Ward3 .. '" <me>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Ward3 .. '" <me>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Ward3 .. '" <me>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Ward3 .. '" <me>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Ward3 .. '" <me>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Ward3 .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'Rage3') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Rage3 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Rage3 .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'Rage4') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Rage4 .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Rage4 .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'Ward4') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Ward4 .. '" <stpc>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Ward4 .. '" <me>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Ward4 .. '" <stpc>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Ward4 .. '" <me>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Ward4 .. '" <me>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Ward4 .. '" <me>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Ward4 .. '" <me>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Ward4 .. '" <me>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Ward4 .. '" <stnpc>');
        end

    elseif (args[1] == 'Nuke') then

        if pet.Name == 'Carbuncle' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Carbuncle.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Titan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Titan.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Garuda' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Garuda.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ifrit' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ifrit.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Leviathan' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Leviathan.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Shiva' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Shiva.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Ramuh' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Ramuh.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Fenrir' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Fenrir.Nuke .. '" <' .. targetText .. '>');
        elseif pet.Name == 'Diabolos' then
            AshitaCore:GetChatManager():QueueCommand(1, '/pet "' .. SmnConfig.Summons.Diabolos.Nuke .. '" <' .. targetText .. '>');
        end

    elseif (args[1] == 'Retreat') then
        AshitaCore:GetChatManager():QueueCommand(1, '/pet "Retreat" <me>');
    end
end

--Bloodpact Lists. I have flaming crush in the PhysicalBP list which may not be optimal
local MagicBP = T{'Nether Blast', 'Meteorite','Stone II','Stone IV','Geocrush','Water II','Water IV','Grand Fall','Aero II','Aero IV','Wind Blade','Fire II','Fire IV','Meteor Strike','Burning Strike','Blizzard II','Blizzard IV','Heavenly Strike','Thunder II','Thunder IV','Thunderstorm','Thunderspark'};
local PhysBP = T{'Poison Nails','Moonlit Charge','Somnolence','Punch','Rock Throw','Barracuda Dive','Claw','Axe Kick','Shock Strike','Camisado','Regal Scratch','Crescent Fang','Rock Buster','Tail Whip','Double Punch','Megalith Throw','Double Slap','Eclipse Bite','Flaming Crush','Mountain Buster','Spinning Dive','Rush','Chaotic Strike'};
local PhysBPMulti = T{'Predator Claws'};
local BuffBP = T{'Shining Ruby','Aerial Armor','Frost Armor','Rolling Thunder','Crimson Howl','Lightning Armor','Ecliptic Growl','Glittering Ruby','Earthen Ward','Spring Water','Hastega','Noctoshield','Ecliptic Howl','Dream Shroud'};
local DebuffBP = T{'Luncar Cry','Mewing Lullaby','Nightmare','Lunar Roar','Slowga','Ultimate Terror','Sleepga','Eerie Eye'};

local function HandlePetAction(PetAction)
    gFunc.EquipSet(sets.PetAcc);

    --There is an extra character somewhere coming through in PetAction.Name
	local BPName = PetAction.Name;
    local target = gData.GetTarget();

	if MagicBP:contains(BPName) then
		gFunc.EquipSet(profile.Sets.PetMAB);
	elseif PhysBP:contains(BPName) then
		gFunc.EquipSet(profile.Sets.PetAccBP);
	elseif PhysBPMulti:contains(BPName) then
		gFunc.EquipSet(profile.Sets.PetAccBPMultiHit);
	elseif BuffBP:contains(BPName) then
		gFunc.EquipSet(profile.Sets.SummonSkill);
	elseif DebuffBP:contains(BPName) then
		gFunc.EquipSet(profile.Sets.PetMacc);
	end
end

local function CheckSummonersDoublet()
    local pet = gData.GetPet();
    local dayElement = gData.GetEnvironment().DayElement;
    local petDayTable = {
            --['Carbuncle'] = 'Light',
            ['Light Spirit'] = 'Light',
            ['Titan'] = 'Earth',
            ['Earth Spirit'] = 'Earth',
            ['Garuda'] = 'Wind',
            ['Wind Spirit'] = 'Wind',
            ['Ifrit'] = 'Fire',
            ['Fire Spirit'] = 'Fire',
            ['Leviathan'] = 'Water',
            ['Water Spirit'] = 'Water',
            ['Shiva'] = 'Ice',
            ['Ice Spirit'] = 'Ice',
            ['Ramuh'] = 'Thunder',
            ['Thunder Spirit'] = 'Thunder',
            ['Fenrir'] = 'Dark',
            ['Diabolos'] = 'Dark',
            ['Dark Spirit'] = 'Dark',
        };

    if pet ~= nil then
        if petDayTable[pet.Name] == dayElement then
            gFunc.EquipSet(sets.Doublet);
        end
    end
end

local function CheckSummonersHorn()
    local pet = gData.GetPet();
    local weatherElement = gData.GetEnvironment().RawWeatherElement;
    local petDayTable = {
            --['Carbuncle'] = 'Light',
            ['Light Spirit'] = 'Light',
            ['Titan'] = 'Earth',
            ['Earth Spirit'] = 'Earth',
            ['Garuda'] = 'Wind',
            ['Wind Spirit'] = 'Wind',
            ['Ifrit'] = 'Fire',
            ['Fire Spirit'] = 'Fire',
            ['Leviathan'] = 'Water',
            ['Water Spirit'] = 'Water',
            ['Shiva'] = 'Ice',
            ['Ice Spirit'] = 'Ice',
            ['Ramuh'] = 'Thunder',
            ['Thunder Spirit'] = 'Thunder',
            ['Fenrir'] = 'Dark',
            ['Diabolos'] = 'Dark',
            ['Dark Spirit'] = 'Dark',
        };

    if pet ~= nil then
        if petDayTable[pet.Name] == weatherElement then
            gFunc.EquipSet(sets.Horn);
        end
    end
end

profile.OnLoad = function()
    draginclude.OnLoad(sets, {'NoStaffSwap', 'StaffSwap'}, {'None', 'Field', 'Fishing'});

    -- SMN Core Commands
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd PetAtk ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd Rage1 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd Rage2 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd Rage3 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind +5 /lac fwd Rage4 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd AstralFlow ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 7 /lac fwd Ward1 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind +7 /lac fwd Ward3 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 8 /lac fwd Ward2 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind +8 /lac fwd Ward4 ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd Retreat ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd Nuke ');
    
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /cuthp /lac fwd cuthp ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /spirit /lac fwd GreedySpirit ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /mdt /lac fwd MDT ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /pdt /lac fwd PDT ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /dt /lac fwd DT ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /swap /lac fwd SpellSwap ');
end

profile.OnUnload = function()
    draginclude.OnUnload();
end

profile.HandleCommand = function(args)

    if (args[1] == 'cuthp') then
        Settings.CutHP = not Settings.CutHP;

        gFunc.Message('CutHP ' .. tostring(Settings.CutHP));
    elseif (args[1] == 'GreedySpirit') then
        Settings.GreedySpirit = not Settings.GreedySpirit;

        gFunc.Message('GreedySpirit ' .. tostring(Settings.GreedySpirit));
    elseif (args[1] == 'MDT') then
        Settings.MDT = not Settings.MDT;

        gFunc.Message('MDT ' .. tostring(Settings.MDT));
    elseif (args[1] == 'PDT') then
        Settings.PDT = not Settings.PDT;

        gFunc.Message('PDT ' .. tostring(Settings.PDT));
    elseif (args[1] == 'DT') then
        Settings.DT = not Settings.DT;

        gFunc.Message('DT ' .. tostring(Settings.DT));
    elseif (args[1] == 'SpellSwap') then
        Settings.SpellSwap = not Settings.SpellSwap;

        gFunc.Message('SpellSwap ' .. tostring(Settings.SpellSwap));
    end

    draginclude.HandleCommand(args, sets);
    HandleSmnCoreCommands(args);
end

profile.LateInitialize = function()
    local timestamp = os.time();
    local player = gData.GetPlayer();

    if timestamp >= Settings.LateInitialized.TimeToUse then
        -- Setting a Style Lock prevents the character from blinking
        gFunc.LockStyle(sets.StyleLockHot);

        if player.SubJob == 'THF' then
            AshitaCore:GetChatManager():QueueCommand(1, '/macro book 20');
            AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1');
        else
            AshitaCore:GetChatManager():QueueCommand(1, '/macro book 20');
            AshitaCore:GetChatManager():QueueCommand(1, '/macro set 2');
        end
        

        Settings.LateInitialized.Initialized = true;
        gFunc.Message('LateInitialized');
    end
end

profile.HandleDefault = function()
    local timestamp = os.time();
    local zone = gData.GetEnvironment();
    local pet = gData.GetPet();
    local petAction = gData.GetPetAction();
    local player = gData.GetPlayer();
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel();
    local af = gData.GetBuffCount('Astral Flow');

    -- Determining current level for Priority EquipSet purposes
    if (myLevel ~= Settings.CurrentLevel) then
        gFunc.EvaluateLevels(profile.Sets, myLevel);
        Settings.CurrentLevel = myLevel;
    end

    -- Delayed Initialization for things like Style Locking
    if Settings.LateInitialized.Initialized == false then
        if Settings.LateInitialized.TimeToUse == 0 then
            Settings.LateInitialized.TimeToUse = timestamp + 11;
        else
            profile.LateInitialize();
        end
    end

    -- Forward slash toggle between NoWeaponSwap and WeaponSwap
    if draginclude.dragSettings.TpVariant == 1 then

        gFunc.EquipSet(sets.Default);

        -- Engaged Section
        if player.Status == 'Engaged' then


        -- Resting Section
        elseif (player.Status == 'Resting') then
            gFunc.EquipSet(sets.HMP);
        -- Idle Section
        else
            
        end

    elseif draginclude.dragSettings.TpVariant == 2 then --Use weapon swaps set
        gFunc.EquipSet(sets.Default);

        -- Resting Section
        if (player.Status == 'Resting') then
            gFunc.EquipSet(sets.HMP);
            gFunc.EquipSet(sets.Dark);
        -- Idle Section
        elseif (pet ~= nil) then
            if pet.Name == 'Carbuncle' or pet.Name == 'LightSpirit' then
                gFunc.EquipSet(sets.Light);
            elseif pet.Name == 'Titan' or pet.Name == 'EarthSpirit' then
                gFunc.EquipSet(sets.Earth);
            elseif pet.Name == 'Garuda' or pet.Name == 'AirSpirit' then
                gFunc.EquipSet(sets.Wind);
            elseif pet.Name == 'Ifrit' or pet.Name == 'FireSpirit' then
                gFunc.EquipSet(sets.Fire);
            elseif pet.Name == 'Leviathan' or pet.Name == 'WaterSpirit' then
                gFunc.EquipSet(sets.Water);
            elseif pet.Name == 'Shiva' or pet.Name == 'IceSpirit' then
                gFunc.EquipSet(sets.Ice);
            elseif pet.Name == 'Ramuh' or pet.Name == 'ThunderSpirit' then
                gFunc.EquipSet(sets.Thunder);
            elseif pet.Name == 'Fenrir' or pet.Name == 'DarkSpirit' then
                gFunc.EquipSet(sets.Dark);
            elseif pet.Name == 'Diabolos' then
                gFunc.EquipSet(sets.Dark);
            end
        else
            gFunc.EquipSet(sets.Earth);
        end
    end

    if (pet ~= nil) then
        if pet.Name == 'Carbuncle' then
            gFunc.EquipSet(sets.AvatarEngagedCarby);
        elseif string.contains(pet.Name, 'Spirit') then
            if Settings.GreedySpirit then
                gFunc.EquipSet(sets.GreedyAvatarEngagedSpirit);
            else
                gFunc.EquipSet(sets.AvatarEngagedSpirit);
            end
        else
            gFunc.EquipSet(sets.AvatarEngaged);
        end

        if (petAction ~= nil) then
            HandlePetAction(petAction);
            return;
        end

        if player.Status == 'Engaged' then
            gFunc.EquipSet(sets.MeleeEngagedAvatar);
        end

        CheckSummonersDoublet();
        CheckSummonersHorn();

        if pet.Name == 'Carbuncle' then
            gFunc.Equip('Hands', 'Carbuncle Mitts');
        end
    else
        if player.Status == 'Engaged' then
            gFunc.EquipSet(sets.MeleeEngaged);
        end
    end

    if (zone.Area ~= nil) and (draginclude.Towns:contains(zone.Area)) then 
        gFunc.EquipSet(sets.IdleTown);
    end

    if Settings.CutHP then
        gFunc.EquipSet(sets.CutHP);
    end

    if Settings.MDT then
        gFunc.EquipSet(sets.MDT);
    elseif Settings.PDT then
        gFunc.EquipSet(sets.PDT);
    elseif Settings.DT then
        gFunc.EquipSet(sets.PDT);
        gFunc.EquipSet(sets.MDT);
    end

    draginclude.HandleDefault();
    draginclude.CheckSkillingVariant();
    draginclude.CheckStatusArmorSwaps(Settings.StatusArmorSwaps, Settings.CurrentLevel);
end

profile.HandleAbility = function()
    local pet = gData.GetPet();
    local ability = gData.GetAction();

    gFunc.Message(ability.Name .. ' ' .. ability.Type);

    if string.match(ability.Name, 'Reward') then
        gFunc.EquipSet(sets.Reward);
    elseif string.match(ability.Name, 'Charm') then
        gFunc.EquipSet(sets.Charm);
    elseif string.match(ability.Type, 'Blood Pact: Rage') then
        gFunc.EquipSet(sets.BPDelay);
    elseif string.match(ability.Type, 'Blood Pact: Ward') then
        gFunc.EquipSet(sets.BPDelay);
    end
end

profile.HandleItem = function()
    local item = gData.GetAction();

	if item.Name == 'Silent Oil' then 
        gFunc.EquipSet(sets.Sneak);
    elseif item.Name == 'Prism Powder' then 
        gFunc.EquipSet(sets.Invisible);
    end
end

profile.HandlePrecast = function()
    local player = gData.GetPlayer();
    local action = gData.GetAction();
    local target = gData.GetActionTarget();
    local castTime = action.CastTime;
    local minimumBuffer = 0.4; -- Can be lowered to 0.1 if you want
    local packetDelay = 0.4; -- Change this to 0.4 if you do not use PacketFlow
    local castDelay = ((castTime * (1 - Settings.FastCastValue)) / 1000) - minimumBuffer;
    local avatars = T{'Ifrit', 'Leviathan', 'Garuda', 'Ramuh', 'Titan', 'Shiva', 'Diabolos', 'Carbuncle'};

    if string.contains(action.Name, 'Spirit') then
        gFunc.EquipSet(sets.PrecastSpirit);
    elseif avatars:contains(action.Name) then
        gFunc.EquipSet(sets.PrecastAvatar);
    else
        if Settings.SpellSwap then
            gFunc.EquipSet(sets.Precast);
        end
    end

    if (castDelay >= packetDelay) then
        gFunc.Message('Equipping Interim ' .. castDelay);
        gFunc.SetMidDelay(castDelay);
    end

    draginclude.FlavorText(action.Name);
end

profile.HandleMidcast = function()
    local spell = gData.GetAction();
    local player = gData.GetPlayer();

    if Settings.SpellSwap then
        if draginclude.dragSettings.TpVariant == 1 then
            draginclude.SetupInterimEquipSet(sets.SIRD); -- 38% SIRD (58% w/ Aquaveil)
        elseif draginclude.dragSettings.TpVariant == 2 then
            if spell.Skill ~= 'Singing' then
                if player.SubJob == 'NIN' then
                    draginclude.SetupInterimEquipSet(gFunc.Combine(sets.SIRDLow, sets.SIRDNINWeapons)); -- 88% SIRD (108% w/ Aquaveil)
                else
                    draginclude.SetupInterimEquipSet(gFunc.Combine(sets.SIRD, sets.SIRDWeapons)); -- 63% SIRD (83% w/ Aquaveil)
                end
            end
        end

        if spell.Skill ~= 'Singing' then
            gFunc.EquipSet(sets.Midcast);
        end

        if spell.Name == 'Invisible' then
            gFunc.EquipSet(sets.Invisible);
        elseif spell.Name == 'Sneak' then
            gFunc.EquipSet(sets.Sneak);
        elseif spell.Name == 'Stoneskin' then
            if draginclude.dragSettings.TpVariant == 2 then
                gFunc.EquipSet(sets.KirinsPole); -- Kirin's Pole MND +10
            end
            
            gFunc.EquipSet(sets.Stoneskin);
        elseif spell.Skill == 'Enfeebling Magic' and not string.contains(spell.Name, 'Dia' ) then -- Dia and Dia II need zero gearswap

            if draginclude.dragSettings.TpVariant == 2 then
                if spell.Element == 'Fire' then
                    gFunc.EquipSet(sets.Fire);
                elseif spell.Element == 'Ice' then
                    gFunc.EquipSet(sets.Ice);
                elseif spell.Element == 'Wind' then
                    gFunc.EquipSet(sets.Wind);
                elseif spell.Element == 'Earth' then
                    gFunc.EquipSet(sets.Earth);
                elseif spell.Element == 'Thunder' then
                    gFunc.EquipSet(sets.Thunder);
                elseif spell.Element == 'Water' then
                    gFunc.EquipSet(sets.Water);
                elseif spell.Element == 'Light' then
                    gFunc.EquipSet(sets.Light);
                elseif spell.Element == 'Dark' then
                    gFunc.EquipSet(sets.Dark);
                end
            end

            if spell.Type == 'White Magic' then
                gFunc.EquipSet(sets.EnfeeblingMND);

                equipObiIfApplicable(spell.Element);
            elseif spell.Type == 'Black Magic' then
                gFunc.EquipSet(sets.EnfeeblingINT);

                equipObiIfApplicable(spell.Element);
            end
        end
    end
end

profile.HandlePreshot = function()
    local player = gData.GetPlayer();
end

profile.HandleMidshot = function()
    local player = gData.GetPlayer();
end

profile.HandleWeaponskill = function()
    local action = gData.GetAction();

    draginclude.FlavorText(action.Name);

    if action.Name == 'Spirit Taker' then
        gFunc.EquipSet(sets.WeaponSkillSpiritTaker);
    end
end

return profile;