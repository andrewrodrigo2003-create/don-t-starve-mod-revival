env._G = GLOBAL
env.require = _G.require
env.STRINGS = _G.STRINGS
env.ACTIONS = _G.ACTIONS
env.FUELTYPE = _G.FUELTYPE
require("mod_prefab")

-- Correcao 2026-12-23 (crash de carga na 768999, linha 65): o 2o argumento de
-- GetModConfigData NAO e default (e get_local_config); opcao nao declarada no
-- modinfo retorna nil e a divisao quebrava. cfg() aplica o default pretendido
-- e continua respeitando a opcao se ela for declarada/configurada depois.
local function cfg(name, default)
    local v = GetModConfigData(name)
    if v == nil then return default end
    return v
end

_G.TUNING.THE_FORGE_ITEM_PACK = {
    LEGACY_WEAPON_ABILITIES = GetModConfigData("legacy_forge_weapon_abilities") == true,
    PREVENT_COMPAGNION_ATTACK = false,

    FORGINGHAMMER = {
        DAMAGE = 20,
        ALT_DAMAGE = 30 / TUNING.ELECTRIC_DAMAGE_MULT,
        ALT_RADIUS = 4.1,
        COOLDOWN = 18,
        DURABILITY = {AMOUNT = 0, CONSUMPTION_NORMAL = 1, CONSUMPTION_SPECIAL = 5},
        WORKABLE_DMG = 4,
        DISABLE_RECIPE = false
    },
    PITHPIKE = {
        DAMAGE = 25,
        ALT_DAMAGE = 25,
        ALT_DIST = 6.5,
        ALT_WIDTH = 3.25,
        COOLDOWN = 12,
        DURABILITY = {AMOUNT = 0, CONSUMPTION_NORMAL = 1, CONSUMPTION_SPECIAL = 5},
        WORKABLE_DMG = 4,
        DISABLE_RECIPE = false
    },
    SPIRALSPEAR = {
        DAMAGE = 30,
        ALT_DAMAGE = 75,
        ALT_RANGE = 16,
        ALT_RADIUS = 2.05,
        COOLDOWN = 12,
        DURABILITY = {AMOUNT = 0, CONSUMPTION_SPECIAL = 5},
        WORKABLE_DMG = 6,
        DISABLE_RECIPE = false
    },
    BLACKSMITH_EDGE = {
        DAMAGE = 30,
        HELMSPLIT_DAMAGE = 100,
        PARRY_DURATION = 5,
        COOLDOWN = 12,
        DURABILITY = {AMOUNT = 0, CONSUMPTION_NORMAL = 1, CONSUMPTION_SPECIAL = 5},
        DISABLE_RECIPE = false
    },
    RET_DATA = {
        hammer = {"aoehostiletarget", 0.9},
        spiralspear = {"aoesmallhostiletarget", 1},
        blacksmith_edge = {"aoehostiletarget", 0.9}
    }
}
_G.TUNING.THE_FORGE_ITEM_PACK.PREVENT_COMPAGNION_ATTACK = cfg("PREVENT_COMPAGNION_ATTACK", false)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.DURABILITY.AMOUNT = cfg("FORGING_HAMMER_DURABILITY", 0)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.DURABILITY.CONSUMPTION_NORMAL =
    cfg("FORGING_HAMMER_DURABILITY_NORMAL", 1)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.DURABILITY.CONSUMPTION_SPECIAL =
    cfg("FORGING_HAMMER_DURABILITY_SPECIAL", 5)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.COOLDOWN = cfg("FORGING_HAMMER_COOLDOWN", 18)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.DISABLE_RECIPE = cfg("FORGING_HAMMER_DISABLE_RECIPE", false)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.DAMAGE = cfg("FORGINGHAMMER_DAMAGE", 20)
_G.TUNING.THE_FORGE_ITEM_PACK.FORGINGHAMMER.ALT_DAMAGE =
    cfg("FORGINGHAMMER_ALT_DAMAGE", 30) / TUNING.ELECTRIC_DAMAGE_MULT
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.DURABILITY.AMOUNT = cfg("PITHPIKE_DURABILITY", 0)
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.DURABILITY.CONSUMPTION_NORMAL = cfg("PITHPIKE_DURABILITY_NORMAL", 1)
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.DURABILITY.CONSUMPTION_SPECIAL =
    cfg("PITHPIKE_DURABILITY_SPECIAL", 5)
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.COOLDOWN = cfg("PITHPIKE_COOLDOWN", 12)
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.DISABLE_RECIPE = cfg("PITHPIKE_DISABLE_RECIPE", false)
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.DAMAGE = cfg("PITHPIKE_DAMAGE", 25)
_G.TUNING.THE_FORGE_ITEM_PACK.PITHPIKE.ALT_DAMAGE = cfg("PITHPIKE_ALT_DAMAGE", 25)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.DURABILITY.AMOUNT = cfg("SPIRALSPEAR_DURABILITY", 0)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.DURABILITY.CONSUMPTION_NORMAL =
    cfg("SPIRALSPEAR_DURABILITY_NORMAL", 1)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.DURABILITY.CONSUMPTION_SPECIAL =
    cfg("SPIRALSPEAR_DURABILITY_SPECIAL", 5)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.COOLDOWN = cfg("SPIRALSPEAR_COOLDOWN", 12)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.DISABLE_RECIPE = cfg("SPIRALSPEAR_DISABLE_RECIPE", false)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.DAMAGE = cfg("SPIRALSPEAR_DAMAGE", 30)
_G.TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.ALT_DAMAGE = cfg("SPIRALSPEAR_ALT_DAMAGE", 75)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.DURABILITY.AMOUNT = cfg("BLACKSMITH_EDGE_DURABILITY", 0)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.DURABILITY.CONSUMPTION_NORMAL =
    cfg("BLACKSMITH_EDGE_DURABILITY_NORMAL", 1)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.DURABILITY.CONSUMPTION_SPECIAL =
    cfg("BLACKSMITH_EDGE_DURABILITY_SPECIAL", 5)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.COOLDOWN = cfg("BLACKSMITH_EDGE_COOLDOWN", 12)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.DISABLE_RECIPE = cfg("BLACKSMITH_EDGE_DISABLE_RECIPE", false)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.DAMAGE = cfg("BLACKSMITH_EDGE_DAMAGE", 30)
_G.TUNING.THE_FORGE_ITEM_PACK.BLACKSMITH_EDGE.HELMSPLIT_DAMAGE =
    cfg("BLACKSMITH_EDGE_HELMSPLIT_DAMAGE", 100)

local function d(b)
    if not _G.TheWorld.ismastersim then
        return
    end
    local c = b.prefab:upper()
    if
        _G.TUNING.THE_FORGE_ITEM_PACK[c] and _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY and
            _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.AMOUNT
     then
        if _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.AMOUNT > 0 then
            b:AddComponent("finiteuses")
            b.components.finiteuses:SetMaxUses(_G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.AMOUNT)
            b.components.finiteuses:SetUses(_G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.AMOUNT)
            b.components.finiteuses:SetOnFinished(b.Remove)
            if _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.CONSUMPTION_NORMAL then
                b.components.finiteuses:SetConsumption(
                    ACTIONS.ATTACK,
                    _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.CONSUMPTION_NORMAL
                )
            end
            if _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.CONSUMPTION_SPECIAL then
                b.components.finiteuses:SetConsumption(
                    ACTIONS.CASTAOE,
                    _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.AMOUNT *
                        _G.TUNING.THE_FORGE_ITEM_PACK[c].DURABILITY.CONSUMPTION_SPECIAL /
                        100
                )
            end
            if b:HasTag("hide_percentage") then
                b:RemoveTag("hide_percentage")
            end
        end
    else
        print("Cannot find tunning for " .. c)
    end
end

local f = {
    "forginghammer",
    "pithpike",
    "spiralspear",
    "blacksmith_edge"
}

for i, j in ipairs(f) do
    AddPrefabPostInit(j, d)
end

if GetModConfigData("legacy_forge_weapon_abilities") then
    modimport("scripts/mod_main.lua")
end
if GetModConfigData("legacy_forge_weapon_abilities") then
    _G.ACTIONS.CASTAOE.strfn = function(k)
        return k.invobject ~= nil and
            string.upper(k.invobject.nameoverride ~= nil and k.invobject.nameoverride or k.invobject.prefab) or
            nil
    end
end

STRINGS.NAMES.FORGINGHAMMER = STRINGS.NAMES.HAMMER_MJOLNIR
STRINGS.NAMES.PITHPIKE = STRINGS.NAMES.SPEAR_GUNGNIR
STRINGS.NAMES.SPIRALSPEAR = STRINGS.NAMES.SPEAR_LANCE
STRINGS.NAMES.BLACKSMITH_EDGE = STRINGS.NAMES.LAVAARENA_HEAVYBLADE
STRINGS.RECIPE_DESC.FORGINGHAMMER = "Forging Hammer from The Forge S1"
STRINGS.RECIPE_DESC.PITHPIKE = "Pith Pike from The Forge S1"
STRINGS.RECIPE_DESC.SPIRALSPEAR = "Spiral Spear from The Forge S1"
STRINGS.RECIPE_DESC.BLACKSMITH_EDGE = "Blacksmith Edge from The Forge S2"

local l = _G.Ingredient
local m = _G.RECIPETABS
local n = _G.TECH
local o = AddRecipeTab("The Forge Event", 6, "images/tabimages/theforge_tab.xml", "theforge_tab.tex", nil)
local p = function(j, q, r, s, t)
    local c = j:upper()
    if _G.TUNING.THE_FORGE_ITEM_PACK[c] and _G.TUNING.THE_FORGE_ITEM_PACK[c].DISABLE_RECIPE == false then
        AddRecipe(j, q, r, s, nil, nil, nil, nil, nil, "images/inventoryimages.xml", t)
    end
end