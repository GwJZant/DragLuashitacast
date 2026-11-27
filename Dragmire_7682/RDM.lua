local profile = {};
draginclude = gFunc.LoadFile('common\\draginclude.lua');

local Settings = {
    LateInitialized = {
        Initialized = false,
        TimeToUse = 0,
    },
    StatusArmorSwaps = {
        MelodyEarring = false,
        OpoopoNecklace = false,
        FenrirsEarring = false,
        FenrirsStone = false,
        DuskGloves = false,
        ShenobiRing = false,
        GaudyHarness = false,
        PresidentialHairpin = false,
    },
    CurrentLevel = 0,
    ConvertMPNuke = 50,
    ConvertMPRefresh = 105,
    ConvertToggle = false, -- Use /mp to toggle this to disable gearswaps in HandleDefault/Precast/Midcast so I can Convert without losing MP
    WeaponTypeToggle = false, -- true = Sword | false = dagger
    MartialKnife = false,
    PDT = false,
    MDT = false,
    SIRD = true,
    FastCastValue = 0.42, -- 20% from traits 22% from gear listed in Precast set
    MeleeAcc = true
};

local sets = {
    Default_Priority = {
        Ammo = {{Name = 'Hedgehog Bomb', Priority = 100}, {Name = 'Phtm. Tathlum', Priority = 100}, 'Fortune Egg'},
        Head = {{Name = 'Duelist\'s Chapeau', Priority = 100}, 'Egg Helm'},
        Neck = {{Name = 'Uggalepih Pendant', Priority = 100}, {Name = 'Peacock Amulet', Priority = 0}},
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}},
        Ear2 = {{Name = 'Merman\'s Earring', Priority = 0}, {Name = 'Phantom Earring', Priority = 100}, },
        Body = {{Name = 'Wlk. Tabard +1', Priority = 100}, {Name = 'Elder\'s Surcoat', Priority = 100}},
        Hands = {{Name = 'Zenith Mitts', Priority = 100}, {Name = 'Elder\'s Bracers', Priority = 100}},
        Ring1 = {{Name = 'Ether Ring', Priority = 100}, {Name = 'Astral Ring', Priority = 100}},
        Ring2 = {{Name = 'Merman\'s Ring', Priority = 0}},
        Back = {{Name = 'Altruistic Cape', Priority = 100}, 'Trimmer\'s Mantle'},
        Waist = {{Name = 'Hierarch Belt', Priority = 100}, {Name = 'Ryl. Kgt. Belt', Priority = 0}},
        Legs = {{Name = 'Crimson Cuisses', Priority = 0}, {Name = 'Elder\'s Braguette', Priority = 100}},
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}, {Name = 'Elder\'s Sandals', Priority = 100}},
    },

    Engaged_Priority = {
        Head = {{Name = 'Optical Hat', Priority = 0}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}, {Name = 'Scp. Harness +1', Priority = 0}},
    },

    MeleeWeapons_Priority = {
        Main = {'Joyeuse'},
        Sub = {'Genbu\'s Shield'},
    },

    MeleeWeaponsDagger_Priority = {
        Main = {'Blau Dolch'},
        Sub = {'Genbu\'s Shield'},
    },

    MeleeWeaponsNIN_Priority = {
        Main = {'Joyeuse'},
        Sub = {'Justice Sword'},
    },

    MeleeWeaponsDaggerNIN_Priority = {
        Main = {'Blau Dolch'},
        Sub = {'Joyeuse'},
    },

    MeleeWeaponsDaggerNINMartial_Priority = {
        Main = {'Martial Knife'},
        Sub = {'Joyeuse'},
    },

    MeleeEngagedAcc_Priority = {
        Ammo = {{Name = 'Tiphia Sting', Priority = 0}},
        Head = {{Name = 'Optical Hat', Priority = 0}},
        Neck = {{Name = 'Peacock Amulet', Priority = 0}},
        Ear1 = {{Name = 'Merman\'s Earring', Priority = 0}},
        Ear2 = {{Name = 'Ethereal Earring', Priority = 0}},
        Body = {{Name = 'Scp. Harness +1', Priority = 0}},
        Hands = {{Name = 'Dusk Gloves', Priority = 0}}, --3% Haste
        Ring1 = {{Name = 'Rajas Ring', Priority = 0}},
        Ring2 = {{Name = 'Toreador\'s Ring', Priority = 0}},
        Back = {{Name = 'Forager\'s Mantle', Priority = 0}},
        Waist = {{Name = 'Sonic Belt', Priority = 0}, {Name = 'Swift Belt', Priority = 0}}, --6% Haste
        Legs = {{Name = 'Nashira Seraweels', Priority = 0}, {Name = 'Duelist\'s Tights', Priority = 100}, {Name = 'Elder\'s Braguette', Priority = 100}}, --2% Haste
        Feet = {{Name = 'Dusk Ledelsens', Priority = 0}}, --2% Haste
    },

    MeleeEngaged_Priority = {
        Ammo = {{Name = 'Tiphia Sting', Priority = 0}},
        Head = {{Name = 'Nashira Turban', Priority = 0}}, --2% Haste
        Neck = {{Name = 'Peacock Amulet', Priority = 0}},
        Ear1 = {{Name = 'Merman\'s Earring', Priority = 0}},
        Ear2 = {{Name = 'Ethereal Earring', Priority = 0}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}}, --3% Haste
        Hands = {{Name = 'Dusk Gloves', Priority = 0}}, --3% Haste
        Ring1 = {{Name = 'Rajas Ring', Priority = 0}},
        Ring2 = {{Name = 'Toreador\'s Ring', Priority = 0}},
        Back = {{Name = 'Forager\'s Mantle', Priority = 0}},
        Waist = {{Name = 'Sonic Belt', Priority = 0}, {Name = 'Swift Belt', Priority = 0}}, --6% Haste
        Legs = {{Name = 'Nashira Seraweels', Priority = 0}, {Name = 'Duelist\'s Tights', Priority = 100}, {Name = 'Elder\'s Braguette', Priority = 100}}, --2% Haste
        Feet = {{Name = 'Dusk Ledelsens', Priority = 0}}, --2% Haste
    },

    MDT_Priority = { -- PDT -13% or 18%, MDT -17%
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}}, -- MP +10
        Head = {{Name = 'Darksteel Cap +1', Priority = 0}}, -- PDT -2%
        Neck = {'Jeweled Collar'},
        Ear1 = {{Name = 'Merman\'s Earring', Priority = 100}}, -- MP +30
        Ear2 = {{Name = 'Merman\'s Earring', Priority = 0}}, -- Convert 3% Damage to MP
        Body = {{Name = 'Dst. Harness +1', Priority = 0}}, -- PDT -4%
        Hands = {{Name = 'Dst. Mittens +1', Priority = 0}}, -- PDT -2%
        Ring1 = {{Name = 'Merman\'s Ring', Priority = 100}}, -- MP +30
        Ring2 = {{Name = 'Merman\'s Ring', Priority = 0}}, -- PDT -5%
        Back = {{Name = 'Cheviot Cape', Priority = 0}}, -- PDT -5% or -10%
        Waist = {{Name = 'Hierarch Belt', Priority = 100}}, -- MP +48
        Legs = {{Name = 'Coral Cuisses +1', Priority = 0}}, -- PDT -3%
        Feet = {{Name = 'Coral Greaves +1', Priority = 0}}, -- PDT -2%
    },

    TankStaff_Priority = { -- PDT -43% or -48%
        --Main = {'Terra\'s Staff'}, -- PDT -20%
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}}, -- MP +10
        Head = {{Name = 'Darksteel Cap +1', Priority = 0}}, -- PDT -2%
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, -- MP +30
        Ear2 = {{Name = 'Ethereal Earring', Priority = 0}}, -- Convert 3% Damage to MP
        Body = {{Name = 'Dst. Harness +1', Priority = 0}}, -- PDT -4%
        Hands = {{Name = 'Dst. Mittens +1', Priority = 0}}, -- PDT -2%
        Ring1 = {{Name = 'Ether Ring', Priority = 100}}, -- MP +30
        Ring2 = {{Name = 'Jelly Ring', Priority = 0}}, -- PDT -5%
        Back = {{Name = 'Cheviot Cape', Priority = 0}}, -- PDT -5% or -10%
        Waist = {{Name = 'Hierarch Belt', Priority = 100}}, -- MP +48
        Legs = {{Name = 'Dst. Subligar +1', Priority = 0}}, -- PDT -3%
        Feet = {{Name = 'Dst. Leggings +1', Priority = 0}}, -- PDT -2%
    },

    TankShield_Priority = { -- PDT -33% or -38%
        --Main = {'Blau Dolch'},
        --Sub = {'Genbu\'s Shield'}, -- PDT -10%
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}}, -- MP +10
        Head = {{Name = 'Darksteel Cap +1', Priority = 0}}, -- PDT -2%
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, -- MP +30
        Ear2 = {{Name = 'Ethereal Earring', Priority = 0}}, -- Convert 3% Damage to MP
        Body = {{Name = 'Dst. Harness +1', Priority = 0}}, -- PDT -4%
        Hands = {{Name = 'Dst. Mittens +1', Priority = 0}}, -- PDT -2%
        Ring1 = {{Name = 'Ether Ring', Priority = 100}}, -- MP +30
        Ring2 = {{Name = 'Jelly Ring', Priority = 0}}, -- PDT -5%
        Back = {{Name = 'Cheviot Cape', Priority = 0}}, -- PDT -5% or -10%
        Waist = {{Name = 'Hierarch Belt', Priority = 100}}, -- MP +48
        Legs = {{Name = 'Dst. Subligar +1', Priority = 0}}, -- PDT -3%
        Feet = {{Name = 'Dst. Leggings +1', Priority = 0}}, -- PDT -2%
    },

    -- 4 SIRD Merits = 8%
    -- 25% + 8% + 42% = 75% (95% w/ Aquaveil)
    SIRDWeapons_Priority = {
        Main = {'Hermit\'s Wand'}, -- 25%
        Sub = {'Genbu\'s Shield'}, -- PDT -10%
    },

    -- 50% + 8% + 42% = 100% (120% w/ Aquaveil)
    SIRDNINWeapons_Priority = {
        Main = {'Hermit\'s Wand'}, -- 25%
        Sub = {'Hermit\'s Wand'}, -- 25%
    },

    -- 42%
    SIRD_Priority = {
        Head = {'Nashira Turban'}, -- 10%
        Neck = {'Willpower Torque'}, -- 5%
        Body = {'Wlk. Tabard +1'}, -- 12%
        Waist = {'Druid\'s Rope'}, -- 10%
        Feet = {'Mountain Gaiters'}, -- 5%
    },

    -- 22%
    SIRDLow_Priority = {
        Head = {'Nashira Turban'}, -- 10%
        --Neck = {'Willpower Torque'}, -- 5%
        Body = {'Wlk. Tabard +1'}, -- 12%
        --Waist = {'Druid\'s Rope'}, -- 10%
        --Feet = {'Mountain Gaiters'}, -- 5%
    },

    StyleLock = {
        Main = 'Auster\'s Staff',
        Head = 'Nashira Turban',
        Body = 'Nashira Manteel',
        Hands = 'Nashira Gages',
        Legs = 'Nashira Seraweels',
        Feet = 'Nashira Crackows',
    },

    StyleLockCool = {
        Main = 'Auster\'s Staff',
        Head = 'Zenith Crown',
        Body = 'Nashira Manteel',
        Hands = 'Zenith Mitts',
        Legs = 'Zenith Slacks',
        Feet = 'Dream Boots +1',
    },

    StyleLockTank = {
        Main = 'Terra\'s Staff',
        Head = 'Darksteel Cap +1',
        Body = 'Dst. Harness +1',
        Hands = 'Dst. Mittens +1',
        Legs = 'Dst. Subligar +1',
        Feet = 'Dst. Leggings +1',
    },

    StyleLockWinter = {
        Main = 'Vulcan\'s Staff',
        Head = 'Dream Hat +1',
        Body = 'Dream Robe +1',
        Hands = 'Dream Mittens +1',
        Legs = 'Dream Trousers +1',
        Feet = 'Dream Boots +1',
    },

    Precast_Priority = {
        Head = {{Name = 'Warlock\'s Chapeau', Priority = 100}}, --10
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, --2
        Body = {{Name = 'Duelist\'s Tabard', Priority = 100}}, --10
    },

    CureCheat_Priority = { -- HP Down
        Head = {{Name = 'Zenith Crown', Priority = 100}}, -- 50 HP-
        Hands = {{Name = 'Zenith Mitts', Priority = 100}}, -- 50 HP-
        Ring1 = {{Name = 'Ether Ring', Priority = 100}}, -- 30 HP-
        Legs = {{Name = 'Zenith Slacks', Priority = 100}}, -- 50 HP-
    },

    CureCheatUp_Priority = { -- HP Up
        Ear1 = {'Ethereal Earring'}, -- HP 15+
        Body = {'Scp. Harness +1'}, -- HP 15+
        Hands = {'Dusk Gloves'}, -- HP 20+
        Ring1 = {'Bomb Queen Ring'}, -- HP 75+
        Ring2 = {'Bloodbead Ring'}, -- HP 50+
        Back = {'Prism Cape'}, -- HP 10+
        Legs = {'Crimson Cuisses'}, -- HP 25+
        Feet = {'Dusk Ledelsens'}, -- HP 25+
    },

    INTElementalAcc_Priority = { -- Elemental Skill +32, Macc +5, Matk +10, INT +21
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}}, -- INT +2
        Head = {{Name = 'Warlock\'s Chapeau', Priority = 100}}, -- Elemental Skill +10
        Neck = {{Name = 'Elemental Torque', Priority = 0}}, -- Elemental Skill +7
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, -- Fast Cast
        Ear2 = {{Name = 'Moldavite Earring', Priority = 0}}, -- Matk +5
        Body = {{Name = 'Nashira Manteel', Priority = 0}}, -- Macc +5
        Hands = {{Name = 'Errant Cuffs', Priority = 0}}, -- INT +5
        Ring2 = {{Name = 'Snow Ring', Priority = 0}}, -- INT +5
        Ring2 = {{Name = 'Snow Ring', Priority = 0}}, -- INT +5
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- Elemental Skill +5
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}}, -- INT +4
        Legs = {{Name = 'Duelist\'s Tights', Priority = 100}}, -- Elemental Skill +10
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}}, -- Matk +5
    },

    INTElementalPotency_Priority = { -- Elemental Skill +15, Matk +15, INT +37
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}}, -- INT +2
        Head = {{Name = 'Warlock\'s Chapeau', Priority = 100}},-- Elemental Skill +10
        Neck = {{Name = 'Philomath Stole', Priority = 0}}, -- INT +3
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, -- Fast Cast
        Ear2 = {{Name = 'Moldavite Earring', Priority = 0}}, -- Matk +5
        Body = {{Name = 'Errant Hpl.', Priority = 0}}, -- INT +10
        Hands = {{Name = 'Zenith Mitts', Priority = 100}}, -- Matk +5
        Ring1 = {{Name = 'Snow Ring', Priority = 0}}, -- INT +5
        Ring2 = {{Name = 'Snow Ring', Priority = 0}}, -- INT +5
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- Elemental Skill +5
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}}, -- INT +4
        Legs = {{Name = 'Mahatma Slops', Priority = 0}}, -- INT +8
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}}, -- Matk +5
    },

    INTDarkAcc_Priority = {
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}},
        Head = {{Name = 'Warlock\'s Chapeau', Priority = 100}},
        Neck = {{Name = 'Philomath Stole', Priority = 0}},
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}},
        Ear2 = {{Name = 'Phantom Earring', Priority = 100}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}, {Name = 'Errant Hpl.', Priority = 0}},
        Hands = {{Name = 'Crimson Fng. Gnt.', Priority = 99}, {Name = 'Errant Cuffs', Priority = 0}},
        Ring1 = {{Name = 'Snow Ring', Priority = 0}},
        Ring2 = {{Name = 'Snow Ring', Priority = 0}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- Dark Skill +5
        Legs = {{Name = 'Mahatma Slops', Priority = 0}},
        Feet = {{Name = 'Elder\'s Sandals', Priority = 100}},
    },

    INTDark_Priority = {
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}},
        Head = {{Name = 'Nashira Turban', Priority = 0}, {Name = 'Warlock\'s Chapeau', Priority = 100}},
        Neck = {{Name = 'Philomath Stole', Priority = 0}},
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}},
        Ear2 = {{Name = 'Phantom Earring', Priority = 100}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}, {Name = 'Errant Hpl.', Priority = 0}},
        Hands = {{Name = 'Crimson Fng. Gnt.', Priority = 99}, {Name = 'Errant Cuffs', Priority = 0}},
        Ring1 = {{Name = 'Snow Ring', Priority = 0}},
        Ring2 = {{Name = 'Snow Ring', Priority = 0}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- Dark Skill +5
        Legs = {{Name = 'Mahatma Slops', Priority = 0}},
        Feet = {{Name = 'Elder\'s Sandals', Priority = 100}},
    },

    DarkSkill_Priority = { -- Dark Skill +20
        Body = {{Name = 'Nashira Manteel', Priority = 0}}, -- +5
        Hands = {{Name = 'Crimson Fng. Gnt.', Priority = 99}}, -- +10
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- +5
    },

    MND_Priority = { -- MND +32 (100 Total): Enhancing Magic Skill + 3×MND - 190 --> 256 + 3*98 - 190 = 360 (350 cap)
        Head = {{Name = 'Zenith Crown', Priority = 100}}, -- MND +3
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, -- FC
        Body = {{Name = 'Errant Hpl.', Priority = 100}}, -- MND +10
        Hands = {{Name = 'Dvt. Mitts +1', Priority = 100}}, -- MND +6
        Ring2 = {{Name = 'Aqua Ring', Priority = 0}}, -- MND +5
        Back = {{Name = 'Prism Cape', Priority = 100}}, -- MND +4
        --Waist = {{Name = 'Duelist\'s Belt', Priority = 0}}, -- MND +4
        --Legs = {{Name = 'Mahatma Slops', Priority = 0}}, -- MND +8
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}}, -- MND +5
    },

    Stoneskin_Priority = { -- MND +33 (106 Total): Enhancing Magic Skill + 3×MND - 190 --> 256 + 3*100 - 190 = 360 (350 cap)
        Head = {{Name = 'Zenith Crown', Priority = 100}}, -- MND +3
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}}, -- FC
        Body = {{Name = 'Errant Hpl.', Priority = 100}}, -- MND +10
        Hands = {{Name = 'Dvt. Mitts +1', Priority = 100}}, -- MND +6
        Ring2 = {{Name = 'Aqua Ring', Priority = 0}}, -- MND +5
        Back = {{Name = 'Prism Cape', Priority = 100}}, -- MND +4
        --Waist = {{Name = 'Duelist\'s Belt', Priority = 0}}, -- MND +4
        --Legs = {{Name = 'Mahatma Slops', Priority = 0}}, -- MND +8
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}}, -- MND +5
    },

    MNDEnfeeb_Priority = {
        Head = {{Name = 'Duelist\'s Chapeau', Priority = 100}},
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}},
        Ear2 = {{Name = 'Cmn. Earring', Priority = 0}}, -- MND +2
        Neck = {{Name = 'Enfeebling Torque', Priority = 0}},
        Body = {{Name = 'Wlk. Tabard +1', Priority = 100}},
        Hands = {'Dvt. Mitts +1'}, 
        Ring1 = {'Aqua Ring'},
        Ring2 = {'Aqua Ring'},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Back = {{Name = 'Altruistic Cape', Priority = 100}, {Name = 'Prism Cape', Priority = 100}},
        Legs = {{Name = 'Nashira Seraweels', Priority = 0}, {Name = 'Mahatma Slops', Priority = 0}},
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}},
    },

    INTEnfeebSkill_Priority = { -- Enfeeb Skill > INT
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}},
        Head = {{Name = 'Duelist\'s Chapeau', Priority = 100}},
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}},
        Ear2 = {{Name = 'Phantom Earring', Priority = 100}},
        Neck = {{Name = 'Enfeebling Torque', Priority = 0}},
        Body = {{Name = 'Wlk. Tabard +1', Priority = 100}},
        Hands = {{Name = 'Errant Cuffs', Priority = 100}},
        Ring1 = {{Name = 'Snow Ring', Priority = 0}},
        Ring2 = {{Name = 'Snow Ring', Priority = 0}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Back = {{Name = 'Altruistic Cape', Priority = 100}, {Name = 'Prism Cape', Priority = 100}},
        Legs = {{Name = 'Nashira Seraweels', Priority = 0}, {Name = 'Mahatma Slops', Priority = 0}},
        Feet = {{Name = 'Elder\'s Sandals', Priority = 100}},
    },

    INTEnfeeb_Priority = { -- INT
        Ammo = {{Name = 'Phtm. Tathlum', Priority = 100}},
        Head = {{Name = 'Warlock\'s Chapeau', Priority = 100}},
        Ear1 = {{Name = 'Loquac. Earring', Priority = 100}},
        Ear2 = {{Name = 'Phantom Earring', Priority = 100}},
        Neck = {{Name = 'Philomath Stole', Priority = 0}},
        Body = {{Name = 'Errant Hpl.', Priority = 0}},
        Hands = {{Name = 'Errant Cuffs', Priority = 100}},
        Ring1 = {{Name = 'Snow Ring', Priority = 0}},
        Ring2 = {{Name = 'Snow Ring', Priority = 0}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Back = {{Name = 'Altruistic Cape', Priority = 100}, {Name = 'Prism Cape', Priority = 100}},
        Legs = {{Name = 'Mahatma Slops', Priority = 0}, {Name = 'Elder\'s Braguette', Priority = 100}},
        Feet = {{Name = 'Elder\'s Sandals', Priority = 100}},
    },

    MNDEnhancing_Priority = { -- Enhancing Skill +42
        Neck = {'Enhancing Torque'}, -- +7
        Hands = {{Name = 'Duelist\'s Gloves', Priority = 100}}, -- +15
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- +5
        Legs = {'Warlock\'s Tights'}, -- +15
    },

    -- This set plus the Spikes set below let Blaze Spikes proc for 19 unresisted damage. Removing anything in either set now drops Blaze Spikes down to 16
    INTEnhancing_Priority = { -- INT +38 (106 total)
        --Ammo = {'Phtm. Tathlum'}, -- INT +2
        Head = {'Zenith Crown'}, -- INT +3
        Neck = {'Enhancing Torque'}, -- Enhancing +7
        Ear2 = {'Phantom Earring'}, -- INT +1
        Body = {'Errant Hpl.'}, -- INT +10
        Hands = {'Errant Cuffs'}, -- INT +5
        Ring1 = {'Snow Ring'}, -- INT +5
        Ring2 = {'Snow Ring'}, -- INT +5
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- Enhancing +5
        --Waist = {'Duelist\'s Belt'}, -- INT +4
        Legs = {'Mahatma Slops'}, -- INT +8
        Feet = {'Elder\'s Sandals'}, -- INT +2
    },

    Spikes_Priority = { -- Relic legs, MAB +23 (28 native, 51 total)
        Neck = {'Uggalepih Pendant'}, -- MAB +8 (conditional but im a galka so lets be real here)
        Ear2 = {'Moldavite Earring'}, -- MAB +5
        Hands = {'Zenith Mitts'}, -- MAB +5
        --Legs = {'Duelist\'s Tights'}, -- Spikes+
        Feet = {'Dls. Boots +1'}, -- MAB +5
    },

    SpikesEngaged_Priority = { -- Relic legs, MAB +23 (28 native, 51 total)
        Neck = {'Uggalepih Pendant'}, -- MAB +8 (conditional but im a galka so lets be real here)
        Ear2 = {'Moldavite Earring'}, -- MAB +5
        Hands = {'Zenith Mitts'}, -- MAB +5
        Legs = {'Duelist\'s Tights'}, -- Spikes+
        Feet = {'Dls. Boots +1'}, -- MAB +5
    },

    -- Before: ((256/5) + 40) == 91
    -- After: ((293/5) + 40) == 98
    EnhancingSkill_Priority = {
        Neck = {'Enhancing Torque'}, -- +7
        Hands = {{Name = 'Duelist\'s Gloves', Priority = 100}}, -- +15
        Back = {{Name = 'Merciful Cape', Priority = 100}}, -- +5
        Legs = {'Warlock\'s Tights'}, -- +15
    },

    MNDHealing_Priority = {
        Ear2 = {{Name = 'Novia Earring', Priority = 0}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}},
        Waist = {{Name = 'Sonic Belt', Priority = 0}, {Name = 'Swift Belt', Priority = 0}},
    },

    SpellHaste_Priority = {
        Head = {{Name = 'Nashira Turban', Priority = 0}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}},
        Hands = {{Name = 'Dusk Gloves', Priority = 0}},
        Waist = {{Name = 'Sonic Belt', Priority = 0}, {Name = 'Swift Belt', Priority = 0}},
        Legs = {{Name = 'Nashira Seraweels', Priority = 0}},
        Feet = {{Name = 'Dusk Ledelsens', Priority = 0}},
    },

    SpellHasteUtsu_Priority = {        
        Head = {{Name = 'Nashira Turban', Priority = 0}},
        Body = {{Name = 'Nashira Manteel', Priority = 0}},
        Hands = {{Name = 'Dusk Gloves', Priority = 0}},
        Waist = {{Name = 'Sonic Belt', Priority = 0}, {Name = 'Swift Belt', Priority = 0}},
        Legs = {{Name = 'Nashira Seraweels', Priority = 0}},
        Feet = {{Name = 'Dusk Ledelsens', Priority = 0}},
    },


    OverlordsRingDrainAspir_Priority = {
        Ring2 = {{Name = 'Overlord\'s Ring', Priority = 0}}
    },

    DilationRingRefreshHaste_Priority = {
        Ring2 = {{Name = 'Dilation Ring', Priority = 0}},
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
        Main = {'Water Staff'},
    },

    Light_Priority = {
        Main = {'Apollo\'s Staff'},
    },

    Dark_Priority = {
        Main = {'Pluto\'s Staff'},
    },

    RestingMP_Priority = {
        Main = {'Pluto\'s Staff'},
        Head = {{Name = 'Duelist\'s Chapeau', Priority = 100}},
        Ear2 = {'Relaxing Earring'},
        Body = {{Name = 'Wlk. Tabard +1', Priority = 100}, {Name = 'Errant Hpl.', Priority = 0}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
    },

    Resting_Priority = {
        Head = {{Name = 'Duelist\'s Chapeau', Priority = 100}},
        Ear2 = {'Relaxing Earring'},
        Body = {{Name = 'Wlk. Tabard +1', Priority = 100}, {Name = 'Errant Hpl.', Priority = 0}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
    },

    UglyPP_Priority = {
        Neck = {{Name = 'Uggalepih Pendant', Priority = 100}},
    },

    WeaponSkillEvis_Priority = {
        Neck = {'Love Torque'},
        Waist = {'Warwolf Belt', {Name = 'Ryl.Kgt. Belt', Priority = 0}},
        Legs = {{Name = 'Duelist\'s Tights', Priority = 100}},
    },

    WSEnergySteal_Priority = { -- MND
        Head = {{Name = 'Zenith Crown', Priority = 100}}, -- MND +3
        Neck = {'Ajari Beads'}, -- MND +6
        Ear2 = {{Name = 'Cmn. Earring', Priority = 0}}, -- MND +2
        Body = {{Name = 'Errant Hpl.', Priority = 0}}, -- MND +10
        Hands = {'Dvt. Mitts +1'}, -- MND +6
        Ring1 = {'Aqua Ring'}, -- MND +5
        Ring2 = {'Aqua Ring'}, -- MND +5
        Back = {{Name = 'Prism Cape', Priority = 100}},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Legs = {{Name = 'Mahatma Slops', Priority = 0}},
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}},
    },

    StealthEarring_Priority = {
        Ear1 = {{Name = 'Stealth Earring', Priority = 0}},
    },

    Reward_Priority = { -- MND
        Ammo = {'Pet Food Zeta', 'Pet Fd. Epsilon', 'Pet Food Delta', 'Pet Fd. Gamma', 'Pet Food Beta', 'Pet Food Alpha'},
        Head = {{Name = 'Zenith Crown', Priority = 100}},
        Neck = {'Ajari Beads'}, -- MND +6
        Ear2 = {{Name = 'Cmn. Earring', Priority = 0}}, -- MND +2
        Body = {{Name = 'Errant Hpl.', Priority = 0}},
        Hands = {'Ogre Gloves'},
        Back = {{Name = 'Prism Cape', Priority = 100}},
        Ring1 = {'Aqua Ring'},
        Ring2 = {'Aqua Ring'},
        Waist = {{Name = 'Duelist\'s Belt', Priority = 0}},
        Legs = {{Name = 'Mahatma Slops', Priority = 0}},
        Feet = {{Name = 'Dls. Boots +1', Priority = 100}},
    },

    Charm_Priority = {
        --Neck = {'Flower Necklace'},
        Body = {{Name = 'Elder\'s Surcoat', Priority = 100},},
        Back = {'Trimmer\'s Mantle'},
        Legs = {{Name = 'Elder\'s Braguette', Priority = 100}},
    },

    CharmStaff_Priority = {
        Main = {'Light Staff'},
        --Neck = {'Flower Necklace'},
        Body = {{Name = 'Elder\'s Surcoat', Priority = 100},},
        Back = {'Trimmer\'s Mantle'},
        Legs = {{Name = 'Elder\'s Braguette', Priority = 100}},
    },

    Invisible = {
        Hands = 'Dream Mittens +1',
    },

    Sneak = {
        Feet = 'Dream Boots +1',
    },
};

profile.Sets = sets;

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

profile.OnLoad = function()    
    draginclude.OnLoad(sets, {'Melee', 'Staff'}, {'None', 'Field', 'Fishing'});

    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /weapon /lac fwd WeaponTypeToggle ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /martial /lac fwd Martial ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /pdt /lac fwd pdt ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /mdt /lac fwd mdt ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /enspell /lac fwd enspell ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /sird /lac fwd SIRD ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /mp /lac fwd ConvertToggle ');
    AshitaCore:GetChatManager():QueueCommand(-1,'/alias /acc /lac fwd MeleeAcc ');
end

profile.OnUnload = function()
    draginclude.OnUnload();
end

profile.HandleCommand = function(args)

    if (args[1] == 'WeaponTypeToggle') then
        Settings.WeaponTypeToggle = not Settings.WeaponTypeToggle;

        if Settings.WeaponTypeToggle then
            gFunc.Message('WeaponTypeToggle SWORD');
        else
            gFunc.Message('WeaponTypeToggle DAGGER');
        end
    elseif (args[1] == 'pdt') then
        Settings.PDT = not Settings.PDT;

        if Settings.PDT then
            gFunc.Message('PDT ON');
        else
            gFunc.Message('PDT OFF');
        end
    elseif (args[1] == 'mdt') then
        Settings.MDT = not Settings.MDT;

        if Settings.MDT then
            gFunc.Message('MDT ON');
        else
            gFunc.Message('MDT OFF');
        end
    elseif (args[1] == 'Martial') then
        Settings.MartialKnife = not Settings.MartialKnife;

        if Settings.MartialKnife then
            gFunc.Message('MartialKnife ON');
        else
            gFunc.Message('MartialKnife OFF');
        end
    elseif (args[1] == 'SIRD') then
        Settings.SIRD = not Settings.SIRD;

        if Settings.SIRD then
            gFunc.Message('SIRD ON');
        else
            gFunc.Message('SIRD OFF');
        end
    elseif (args[1] == 'ConvertToggle') then
        Settings.ConvertToggle = not Settings.ConvertToggle;

        if Settings.ConvertToggle then
            gFunc.Message('ConvertToggle ON');
        else
            gFunc.Message('ConvertToggle OFF');
        end
    elseif (args[1] == 'MeleeAcc') then
        Settings.MeleeAcc = not Settings.MeleeAcc;

        if Settings.MeleeAcc then
            gFunc.Message('MeleeAcc ON');
        else
            gFunc.Message('MeleeAcc OFF');
        end
    elseif (args[1] == 'haste') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Haste" <stpc>');
    elseif (args[1] == 'refresh') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Refresh" <stpc>');
    elseif (args[1] == 'regen') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Regen" <stpc>');
    elseif (args[1] == 'gravity') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Gravity" <stnpc>');
    elseif (args[1] == 'stoneskin') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Stoneskin" <me>');
    elseif (args[1] == 'silence') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Silence" <stnpc>');
    elseif (args[1] == 'drain') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Drain" <stnpc>');
    elseif (args[1] == 'aspir') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Aspir" <stnpc>');
    elseif (args[1] == 'bind') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Bind" <stnpc>');
    elseif (args[1] == 'sleepga') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Sleepga" <stnpc>');
    elseif (args[1] == 'sleep') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Sleep" <stnpc>');
    elseif (args[1] == 'icespikes') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Ice Spikes" <me>');
    elseif (args[1] == 'blazespikes') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Blaze Spikes" <me>');
    elseif (args[1] == 'shockspikes') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Shock Spikes" <me>');
    elseif (args[1] == 'phalanx') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Phalanx" <me>');
    elseif (args[1] == 'blink') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Blink" <me>');
    elseif (args[1] == 'utsusemiichi') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Utsusemi: Ichi" <me>');
    elseif (args[1] == 'utsusemini') then
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma "Utsusemi: Ni" <me>');
    elseif (args[1] == 'enspell') then
        local environment = gData.GetEnvironment();
        local dayElement = environment.DayElement;
        local weatherElement = environment.WeatherElement;
        local isDoubleWeather = string.find(environment.Weather, "x2");
        local spellName = 'Enblizzard';

        if isDoubleWeather or dayElement == 'Light' or dayElement == 'Dark' then
            if weatherElement == 'Wind' then
                spellName = 'Enaero';
            elseif weatherElement == 'Ice' then
                spellName = 'Enblizzard';
            elseif weatherElement == 'Fire' then
                spellName = 'Enfire';
            elseif weatherElement == 'Earth' then
                spellName = 'Enstone';
            elseif weatherElement == 'Thunder' then
                spellName = 'Enthunder';
            elseif weatherElement == 'Water' then
                spellName = 'Enwater';
            end
        else
            if dayElement == 'Wind' then
                spellName = 'Enaero';
            elseif dayElement == 'Ice' then
                spellName = 'Enblizzard';
            elseif dayElement == 'Fire' then
                spellName = 'Enfire';
            elseif dayElement == 'Earth' then
                spellName = 'Enstone';
            elseif dayElement == 'Thunder' then
                spellName = 'Enthunder';
            elseif dayElement == 'Water' then
                spellName = 'Enwater';
            end
        end
        
        AshitaCore:GetChatManager():QueueCommand(-1,'/ma ' .. spellName .. ' <me>');
    end

    draginclude.HandleCommand(args, sets);
    draginclude.HandleBstCoreCommands(args, nil);
    draginclude.HandleDrgCoreCommands(args);
end

profile.LateInitialize = function()
    local timestamp = os.time();
    local player = gData.GetPlayer();

    if timestamp >= Settings.LateInitialized.TimeToUse then
        -- Setting a Style Lock prevents the character from blinking
        gFunc.LockStyle(sets.StyleLock);

        AshitaCore:GetChatManager():QueueCommand(1, '/macro book 4');
        AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1');

        --[[ Set your job macro defaults here]]
        if player.SubJob == 'BST' then
            -- BST Core Commands
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd PetAtk ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 2 /lac fwd Charm ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd CallBeast ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd PetSTA ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd PetAOE ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd PetSpec ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 8 /lac fwd Stay ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd Heel ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd Reward ');
        elseif player.SubJob == 'BLM' then
            -- BLM Core Commands
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd haste ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 2 /lac fwd refresh ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd regen ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd gravity ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +4 /lac fwd blazespikes ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd stoneskin ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +5 /lac fwd phalanx ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd silence ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +6 /lac fwd blink ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 7 /lac fwd drain ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 8 /lac fwd aspir ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd sleepga ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd sleep ');
        elseif player.SubJob == 'DRK' then
            -- DRK Core Commands
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd haste ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 2 /lac fwd refresh ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd regen ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd gravity ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +4 /lac fwd blazespikes ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd stoneskin ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +5 /lac fwd phalanx ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd silence ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +6 /lac fwd blink ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 7 /lac fwd drain ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 8 /lac fwd aspir ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd bind ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd sleep ');
        elseif player.SubJob == 'WHM' then
            -- WHM Core Commands
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd haste ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 2 /lac fwd refresh ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd regen ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd gravity ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +4 /lac fwd blazespikes ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd stoneskin ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +5 /lac fwd phalanx ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd silence ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +6 /lac fwd blink ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd bind ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd sleep ');
        elseif player.SubJob == 'NIN' then
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd haste ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 2 /lac fwd refresh ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd regen ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +3 /lac fwd enspell ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd gravity ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +4 /lac fwd shockspikes ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd stoneskin ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +5 /lac fwd phalanx ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd silence ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +6 /lac fwd blink ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 7 /lac fwd utsusemiichi ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 8 /lac fwd utsusemini ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd bind ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd sleep ');
        else
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 1 /lac fwd haste ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 2 /lac fwd refresh ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 3 /lac fwd regen ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +3 /lac fwd enspell ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 4 /lac fwd gravity ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +4 /lac fwd shockspikes ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 5 /lac fwd stoneskin ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +5 /lac fwd phalanx ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 6 /lac fwd silence ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind +6 /lac fwd blink ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 9 /lac fwd bind ');
            AshitaCore:GetChatManager():QueueCommand(-1,'/bind 0 /lac fwd sleep ');
        end


        Settings.LateInitialized.Initialized = true;
        gFunc.Message('LateInitialized');
    end
end

profile.HandleDefault = function()
    local timestamp = os.time();
    local zone = gData.GetEnvironment();
    local player = gData.GetPlayer();
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel();
    local spikes = gData.GetBuffCount('Blaze Spikes') + gData.GetBuffCount('Shock Spikes') + gData.GetBuffCount('Ice Spikes');
    local shadows = gData.GetBuffCount('Copy Image') + gData.GetBuffCount('Copy Image (2)') + gData.GetBuffCount('Copy Image (3)') + gData.GetBuffCount('Copy Image (4+)');

    if (myLevel ~= Settings.CurrentLevel) then
        gFunc.EvaluateLevels(profile.Sets, myLevel);
        Settings.CurrentLevel = myLevel;
    end

    if Settings.LateInitialized.Initialized == false then
        if Settings.LateInitialized.TimeToUse == 0 then
            Settings.LateInitialized.TimeToUse = timestamp + 11;
        else
            profile.LateInitialize();
        end
    end

    -- Forward slash toggle between Default and Evasion
    if draginclude.dragSettings.TpVariant == 1 then

        gFunc.EquipSet(sets.Default);

        if player.Status == 'Idle' then
            
        elseif player.Status == 'Resting' then
            gFunc.EquipSet(sets.Resting);
        elseif player.Status == 'Engaged' then
            if Settings.MeleeAcc then
                gFunc.EquipSet(sets.MeleeEngagedAcc);
            else
                gFunc.EquipSet(sets.MeleeEngaged);
            end            
        end

        if player.SubJob == 'NIN' then
            if Settings.WeaponTypeToggle then
                gFunc.EquipSet(sets.MeleeWeaponsNIN);
            else
                if Settings.MartialKnife then
                    gFunc.EquipSet(sets.MeleeWeaponsDaggerNINMartial);
                else
                    gFunc.EquipSet(sets.MeleeWeaponsDaggerNIN);
                end
            end

            if player.Status == 'Engaged' then
                gFunc.EquipSet(sets.StealthEarring);
            end
        else
            if Settings.WeaponTypeToggle then
                gFunc.EquipSet(sets.MeleeWeapons);
            else
                gFunc.EquipSet(sets.MeleeWeaponsDagger);
            end
        end

        if spikes > 0 and shadows == 0 then
            if player.Status == 'Engaged' then
                gFunc.EquipSet(sets.SpikesEngaged);
            else
                gFunc.EquipSet(sets.Spikes);
            end
        end

    elseif draginclude.dragSettings.TpVariant == 2 then --Use default set

        gFunc.EquipSet(sets.Default);

        if player.Status == 'Resting' then
            gFunc.EquipSet(sets.RestingMP);
        elseif player.Status == 'Idle' then
            gFunc.EquipSet(sets.Earth);
        end

        if spikes > 0 and shadows == 0 then
            if player.Status == 'Engaged' then
                gFunc.EquipSet(sets.SpikesEngaged);
            else
                gFunc.EquipSet(sets.Spikes);
            end
        end
    end

    draginclude.HandleDefault();
    draginclude.CheckSkillingVariant();
    draginclude.CheckStatusArmorSwaps(Settings.StatusArmorSwaps, Settings.CurrentLevel);

    if Settings.PDT then
        if draginclude.dragSettings.TpVariant == 1 then
            gFunc.EquipSet(sets.TankShield);
        elseif draginclude.dragSettings.TpVariant == 2 then
            gFunc.EquipSet(sets.TankStaff);
        end
    elseif Settings.MDT then
        gFunc.EquipSet(sets.MDT);
    end

    if Settings.ConvertToggle then
        gFunc.EquipSet(sets.Default);
    end
end

profile.HandleAbility = function()
    local pet = gData.GetPet();
    local ability = gData.GetAction();

    if string.match(ability.Name, 'Reward') then
        gFunc.EquipSet(sets.Reward);
    elseif string.match(ability.Name, 'Charm') then

        if draginclude.dragSettings.TpVariant == 1 then
            gFunc.LockSet(sets.Charm, 1);
        elseif draginclude.dragSettings.TpVariant == 2 then
            gFunc.LockSet(sets.CharmStaff, 1);
        end
    elseif string.match(ability.Name, 'Convert') then
        --gFunc.EquipSet(sets.Default); -- Wear High MP set for 15 seconds so it doesn't get chopped down by gearswaps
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
    local chainspell = gData.GetBuffCount('Chainspell');

    if chainspell == 0 then
        gFunc.EquipSet(sets.Precast);

        if target.Name == player.Name and action.Name == 'Cure IV' or action.Name == 'Cure III' then
            gFunc.Message('hi');
            gFunc.EquipSet(sets.CureCheat);
        end

        if Settings.SIRD then
            if (castDelay >= packetDelay) then
                gFunc.Message('Equipping Interim ' .. castDelay);
                gFunc.SetMidDelay(castDelay);
            end
        end
    end

    if Settings.ConvertToggle then
        gFunc.EquipSet(sets.Default);
    end
end
local thresholdSpells = T{'Regen', 'Dia', 'Dia II', 'Protect IV', 'Shell IV'};

profile.HandleMidcast = function()
    local spell = gData.GetAction();
    local player = gData.GetPlayer();
    local target = gData.GetActionTarget();
    local chainspell = gData.GetBuffCount('Chainspell');
    local aquaveil = gData.GetBuffCount('Aquaveil');

    Settings.SpellElement = spell.Element;
    gFunc.Message(spell.Name .. ' ' .. spell.Skill .. ' ' .. spell.Type .. ' ' .. spell.Element);

    if draginclude.dragSettings.TpVariant == 1 then
        -- Don't swap weapons
    elseif draginclude.dragSettings.TpVariant == 2 then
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

    if chainspell == 0 and Settings.SIRD and not Settings.ConvertToggle then
        if draginclude.dragSettings.TpVariant == 1 then
            draginclude.SetupInterimEquipSet(sets.SIRD); -- 50% SIRD (70% w/ Aquaveil)
        elseif draginclude.dragSettings.TpVariant == 2 then
            if player.SubJob == 'NIN' then
                if aquaveil > 0 then
                    draginclude.SetupInterimEquipSet(gFunc.Combine(sets.SIRDLow, sets.SIRDNINWeapons)); -- 100% SIRD
                else
                    draginclude.SetupInterimEquipSet(gFunc.Combine(sets.SIRD, sets.SIRDNINWeapons)); -- 100% SIRD
                end
            else
                draginclude.SetupInterimEquipSet(gFunc.Combine(sets.SIRD, sets.SIRDWeapons)); -- 75% SIRD (95% w/ Aquaveil)
            end
        end
    end

    if (player.MP > 800 and thresholdSpells:contains(spell.Name)) then

    else
        if spell.Name == 'Invisible' then
            gFunc.EquipSet(sets.Invisible);
        elseif spell.Name == 'Sneak' then
            gFunc.EquipSet(sets.Sneak);
        elseif spell.Name == 'Stoneskin' then
            gFunc.EquipSet(sets.Stoneskin);
        elseif string.contains(spell.Name, 'Spikes') then
            gFunc.EquipSet(sets.INTEnhancing);
        elseif spell.Skill == 'Ninjutsu' then
            gFunc.EquipSet(sets.SpellHasteUtsu);
        elseif spell.Skill == 'Enfeebling Magic' and not string.contains(spell.Name, 'Dia' )then -- Dia and Dia II need zero gearswap
            if spell.Type == 'White Magic' then
                gFunc.EquipSet(sets.MNDEnfeeb);

                equipObiIfApplicable(spell.Element);
            elseif spell.Type == 'Black Magic' then
                gFunc.EquipSet(sets.INTEnfeebSkill);

                equipObiIfApplicable(spell.Element);
            end
        elseif spell.Skill == 'Enhancing Magic' then
            if (spell.Name == 'Refresh' or spell.Name == 'Haste') then

                local mpPercent = player.MP / (player.MaxMP + Settings.ConvertMPRefresh);
                gFunc.Message(mpPercent);
                if mpPercent < .5 then
                    gFunc.EquipSet(sets.SpellHaste);
                end

                if spell.Name == 'Refresh' and player.MP >= 62 then
                    gFunc.EquipSet(sets.DilationRingRefreshHaste);
                elseif spell.Name == 'Haste' and player.MP >= 50 then
                    gFunc.EquipSet(sets.DilationRingRefreshHaste);
                end
            elseif string.contains(spell.Name, 'Bar') or spell.Name == 'Phalanx' then -- Barspells need raw Enhancing Skill
                gFunc.EquipSet(sets.EnhancingSkill); -- +98 Resist
            elseif string.contains(spell.Name, 'En') then
                equipObiIfApplicable(spell.Element);
            end
        elseif spell.Skill == 'Healing Magic' then
            if target.Name == player.Name and spell.Name == 'Cure IV' or spell.Name == 'Cure III' then
                gFunc.Message('hi2');
                gFunc.EquipSet(sets.CureCheatUp);
            else
                local mpPercent = player.MP / (player.MaxMP + Settings.ConvertMPRefresh);
            
                if spell.Name ~= 'Reraise' and spell.Name ~= 'Raise' and player.MPP < 80 then
                    gFunc.EquipSet(sets.MNDHealing);
                elseif spell.Name == 'Raise' and mpPercent < .66 then
                    gFunc.EquipSet(sets.SpellHaste);
                end
            end
        elseif spell.Skill == 'Elemental Magic' then
            if spell.Name == 'Drown' or spell.Name == 'Frost' or spell.Name == 'Choke' or spell.Name == 'Rasp' or spell.Name == 'Shock' or spell.Name == 'Burn' then
                gFunc.EquipSet(sets.INTElementalAcc);
            else
                gFunc.EquipSet(sets.INTElementalAcc);
            end

            -- If I ever put on Convert gear, I need to account for it!!!
            if spell.MpAftercast <= (.50 * (player.MaxMP - Settings.ConvertMPNuke + 20)) and (spell.Name ~= 'Burn' and spell.Name ~= 'Choke' and spell.Name ~= 'Shock' and spell.Name ~= 'Drown' and spell.Name ~= 'Frost' and spell.Name ~= 'Rasp') then
                gFunc.Message('UglyPP Pendant going on.');
                gFunc.EquipSet(sets.UglyPP);
            end

            equipObiIfApplicable(spell.Element);
        elseif spell.Skill == 'Dark Magic' and spell.Name ~= 'Bio' then -- Bio needs zero gearswap

            if spell.Name == 'Drain' or spell.Name == 'Aspir' then
                gFunc.EquipSet(sets.INTDarkAcc);
                gFunc.EquipSet(sets.OverlordsRingDrainAspir);
            elseif spell.Name == 'Bio II' then -- Bio needs raw Dark Skill
                gFunc.EquipSet(sets.DarkSkill);
            else
                gFunc.EquipSet(sets.INTDarkAcc);
            end

            equipObiIfApplicable(spell.Element);
        end

    end
    
    if Settings.ConvertToggle then
        gFunc.EquipSet(sets.Default);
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
    local player = gData.GetPlayer();

    gFunc.Message(action.Name);

    if action.Name == 'Evisceration' then
        gFunc.EquipSet(sets.WeaponSkillEvis);
    elseif action.Name == 'Energy Steal' then
        gFunc.EquipSet(sets.WSEnergySteal);
    end

    draginclude.HandleWeaponSkill(action);
end

return profile;