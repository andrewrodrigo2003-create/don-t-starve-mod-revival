local a={Asset("ANIM","anim/spear_lance.zip"),Asset("ANIM","anim/swap_spear_lance.zip")}local b={"reticuleaoesmall","reticuleaoesmallping","reticuleaoesmallhostiletarget","weaponsparks_fx","weaponsparks_thrusting","forgespear_fx","superjump_fx"}local function c(d,e)e.AnimState:OverrideSymbol("swap_object","swap_spear_lance","swap_spear_lance")e.AnimState:Show("ARM_carry")e.AnimState:Hide("ARM_normal")end;local function f(d,e)e.AnimState:Hide("ARM_carry")e.AnimState:Show("ARM_normal")end;local function g()local h=ThePlayer;local i=TheWorld.Map;local j=Vector3()for k=5,0,-.25 do j.x,j.y,j.z=h.entity:LocalToWorldSpace(k,0,0)if i:IsPassableAtPoint(j:Get())and not i:IsGroundTargetBlocked(j)then return j end end;return j end;local function l(d,m,j)m:PushEvent("combat_superjump",{targetpos=j,weapon=d})end;local function n(d)SpawnPrefab("superjump_fx"):SetTarget(d)d.components.rechargeable:Discharge(TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.COOLDOWN)end;local function o(d,p,q)if not d.components.weapon.isaltattacking then SpawnPrefab("weaponsparks_fx"):SetPosition(p,q)else SpawnPrefab("forgespear_fx"):SetTarget(q)end end;
local function r()
    local legacy_abilities = TUNING.THE_FORGE_ITEM_PACK.LEGACY_WEAPON_ABILITIES
    local d = CreateEntity()
    d.entity:AddTransform()
    d.entity:AddAnimState()
    d.entity:AddNetwork()
    MakeInventoryPhysics(d)
    d.nameoverride = "spear_lance"
    d.AnimState:SetBank("spear_lance")
    d.AnimState:SetBuild("spear_lance")
    d.AnimState:PlayAnimation("idle")
    d:AddTag("pointy")
    d:AddTag("sharp")
    if legacy_abilities then
        d:AddTag("aoeweapon_leap")
        d:AddTag("superjump")
        d:AddComponent("aoetargeting")
        d.components.aoetargeting:SetRange(TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.ALT_RANGE)
        d.components.aoetargeting.reticule.reticuleprefab = "reticuleaoesmall"
        d.components.aoetargeting.reticule.pingprefab = "reticuleaoesmallping"
        d.components.aoetargeting.reticule.targetfn = g
        d.components.aoetargeting.reticule.validcolour = {1, .75, 0, 1}
        d.components.aoetargeting.reticule.invalidcolour = {.5, 0, 0, 1}
        d.components.aoetargeting.reticule.ease = true
        d.components.aoetargeting.reticule.mouseenabled = true
    end
    d.entity:SetPristine()
    if not TheWorld.ismastersim then
        return d
    end
    if legacy_abilities then
        d.IsWorkableAllowed = function(self, s, t)
            return s == ACTIONS.CHOP or s == ACTIONS.DIG and t:HasTag("stump") or s == ACTIONS.MINE
        end
        d:AddComponent("mam_aoespell")
        d.components.mam_aoespell:SetAOESpell(l)
        d:AddComponent("mam_aoeweapon_leap")
        d.components.mam_aoeweapon_leap:SetStimuli("explosive")
        d.components.mam_aoeweapon_leap:SetOnLeapFn(n)
    end
    d:AddComponent("equippable")
    d.components.equippable:SetOnEquip(c)
    d.components.equippable:SetOnUnequip(f)
    d:AddComponent("inspectable")
    d:AddComponent("inventoryitem")
    d.components.inventoryitem.imagename = "spear_lance"
    if legacy_abilities then
        d:AddComponent("mam_multithruster")
        d.components.mam_multithruster.weapon = d
        d:AddComponent("rechargeable")
        d.components.rechargeable:SetChargeTime(TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.COOLDOWN)
        d.components.rechargeable:SetOnDischargedFn(function(d)
            d.components.aoetargeting:SetEnabled(false)
        end)
        d.components.rechargeable:SetOnChargedFn(function(d)
            d.components.aoetargeting:SetEnabled(true)
        end)
        d:AddComponent("mam_reticule_spawner")
        d.components.mam_reticule_spawner:Setup(unpack(TUNING.THE_FORGE_ITEM_PACK.RET_DATA.spiralspear))
    end
    d:AddComponent("weapon")
    d.components.weapon:SetDamage(TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.DAMAGE)
    d.components.weapon:SetOnAttack(o)
    if legacy_abilities then
        d.components.weapon:SetDamageType(DAMAGETYPES.PHYSICAL)
        d.components.weapon:SetAltAttack(
            TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.ALT_DAMAGE,
            TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR.ALT_RADIUS,
            nil,
            DAMAGETYPES.PHYSICAL
        )
    end
    return d
end
return CustomPrefab("spiralspear",r,a,b,nil,"images/inventoryimages.xml","spear_lance.tex",TUNING.THE_FORGE_ITEM_PACK.SPIRALSPEAR,"swap_spear_lance","common_hand")