-- Etapa 1 da migracao MAM -> combate (2026-12-23): nascimento em staging.
-- Copia fiel dos prefabs/infraestrutura do MAM @ 5aeef2c; NENHUMA receita
-- registrada aqui ainda (estacao/custo/balanceamento = etapa 2, decisao de
-- Andrew) e o MAM segue intocado nesta etapa (desligar receitas/prefabs la
-- e a etapa seguinte do plano de 2026-12-14, apos prova no lab).
-- NAO ativar junto com o MAM antes da etapa 2: os dois registrariam os
-- mesmos prefabs/componentes.
env._G = GLOBAL
STRINGS = GLOBAL.STRINGS
RECIPETABS = GLOBAL.RECIPETABS
Ingredient = GLOBAL.Ingredient
TECH = GLOBAL.TECH
local TUNING = GLOBAL.TUNING

Assets = {
    Asset("SOUNDPACKAGE", "sound/halberdsound.fev"),
    Asset("SOUND", "sound/halberdsound.fsb"),
    Asset("SOUNDPACKAGE", "sound/dontstarve_DLC003.fev"),
    Asset("IMAGE", "images/inventoryimages/halberd.tex"),
    Asset("ATLAS", "images/inventoryimages/halberd.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/halberd.xml", 256),
    Asset("IMAGE", "images/tfwp_inventoryimgs.tex"),
    Asset("ATLAS", "images/tfwp_inventoryimgs.xml"),
    Asset("ATLAS", "images/inventoryimages/donharpoon.xml"),
    Asset("IMAGE", "images/inventoryimages/donharpoon.tex"),
    Asset("ATLAS_BUILD", "images/inventoryimages/donharpoon.xml", 256),
    Asset("ATLAS", "images/inventoryimages/forginghammer.xml"),
    Asset("IMAGE", "images/inventoryimages/forginghammer.tex"),
    Asset("ATLAS", "images/inventoryimages/pithpike.xml"),
    Asset("IMAGE", "images/inventoryimages/pithpike.tex"),
    Asset("ATLAS", "images/inventoryimages/spiralspear.xml"),
    Asset("IMAGE", "images/inventoryimages/spiralspear.tex"),
    Asset("ATLAS", "images/tabimages/theforge_tab.xml"),
    Asset("IMAGE", "images/tabimages/theforge_tab.tex"),
}

PrefabFiles = {
    "forginghammerold",
    "pithpikeold",
    "blacksmith_edgeold",
    "halberd",
    "jagged_armor",
    "tfwp_hats",
    "cursed_piggy",
    "cursed_piggy_mask",
    "cursed_piggy_weapon",
    "donharpoon",
    "forginghammer",
    "pithpike",
    "spiralspear",
    "blacksmith_edge",
    "weaponsparks_fx",
    "forgespear_fx",
}

TUNING.TOT = require("tot_tuning")

if GetModConfigData("legacy_forge_weapon_abilities") then
    modimport("initialise/modded_pithpikemove.lua")
    modimport("initialise/modded_mace.lua")
end
modimport("initialise/modded_playerpost.lua")
modimport("initialise/modded_forgepack.lua")
-- Fonte do cursed_piggy (tot_ui do MAM): sem ela TALKINGFONT_SCAREDCROW
-- nao existe e o spawn do cursed_piggy quebra (provado no lab 768999).
modimport("scripts/tot_ui.lua")

-- Nomes/descricoes herdados do MAM (modmain.lua @ 5aeef2c).
STRINGS.NAMES.HALBERD = "Halberd"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.HALBERD = "Now I can't be caught off-guard."
STRINGS.RECIPE_DESC.HALBERD = "Pointy and hurty."
STRINGS.NAMES.TFWP_LUXURY_NOX_HELM_HAT = "Resplendent Nox Helm"
STRINGS.RECIPE_DESC.TFWP_LUXURY_NOX_HELM_HAT = "Protection, Cool."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.TFWP_LUXURY_NOX_HELM_HAT = "Sturdy and cool lookin'"
STRINGS.NAMES.JAGGED_ARMOR = "Jagged Grand Armor"
STRINGS.RECIPE_DESC.JAGGED_ARMOR = "Hope it lasts"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.JAGGED_ARMOR = "Shine in power!"
STRINGS.RECIPE_DESC.FORGINGHAMMEROLD = "Heavy Hammer"
STRINGS.NAMES.FORGINGHAMMEROLD = "Forging Hammer"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.FORGINGHAMMEROLD = "Works on moles too."
STRINGS.RECIPE_DESC.PITHPIKEOLD = "A not-so-straight spear."
STRINGS.NAMES.PITHPIKEOLD = "Pith Pike"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.PITHPIKEOLD = "Which end goes where?"
STRINGS.RECIPE_DESC.BLACKSMITH_EDGEOLD = "A super large sword for epic sized fun."
STRINGS.NAMES.BLACKSMITH_EDGEOLD = "Blacksmith's Edge"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.BLACKSMITH_EDGEOLD = "Now that's a work of art!"

-- Strings do conjunto cursed_piggy herdadas do MAM (modmain.lua @ 5aeef2c);
-- faltavam na etapa 1 (auditoria 768999: 3 string_ausente).
STRINGS.NAMES.CURSED_PIGGY_WEAPON = "Killer's Spike"
STRINGS.NAMES.CURSED_PIGGY_MASK = "Killer's Mask"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.CURSED_PIGGY_WEAPON = "It's pointy!"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.CURSED_PIGGY_MASK = "What a scary mask!"
STRINGS.NAMES.CURSED_PIGGY = "Killer"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.CURSED_PIGGY = "I didn't think pigs could grow THAT much."
STRINGS.CURSED_PIGGY_TALK_FIGHT = {
    "I'LL KILL NOW!",
    "GET HERE!",
    "DON'T TRY TO RUN AWAY!",
    "NOWHERE TO HIDE!",
    "CHOP CHOP! I'M GONNA GET YA",
}
