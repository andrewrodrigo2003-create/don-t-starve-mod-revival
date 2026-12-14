-- MAM parryweapon: superconjunto compativel (vanilla + API Forge MAM).
local ParryWeapon = Class(function(self, inst)
    self.inst = inst
    self.arc = 178
    self.duration = 2
    self.max_angle = 70
    self.onpreparryfn = nil
    self.onparryfn = nil

    --V2C: Recommended to explicitly add tag to prefab pristine state
    inst:AddTag("parryweapon")
end)

function ParryWeapon:OnRemoveFromEntity()
    self.inst:RemoveTag("parryweapon")
end

function ParryWeapon:SetParryArc(arc)
    self.arc = arc
end

--This is purely for stategraph animation sfx, can actually be bypassed!
function ParryWeapon:SetOnPreParryFn(fn)
    self.onpreparryfn = fn
end

function ParryWeapon:SetOnParryFn(fn)
    self.onparryfn = fn
end

--This is purely for stategraph animation sfx, can actually be bypassed!
function ParryWeapon:OnPreParry(doer)
    if self.onparrystart ~= nil or self.ontryparry ~= nil then
        if doer.sg then doer.sg:PushEvent("start_parry") end
        if self.onparrystart ~= nil then
            self.onparrystart(self.inst, doer)
        end
    end
    if self.onpreparryfn ~= nil then
        self.onpreparryfn(self.inst, doer)
    end
end

function ParryWeapon:EnterParryState(doer, rot, duration)
    doer:PushEvent("combat_parry", { weapon = self.inst, direction = rot, duration = duration })
end

function ParryWeapon:TryParryVanilla(doer, attacker, damage, weapon, stimuli)
    if (stimuli ~= nil and stimuli ~= "stun") or attacker:HasTag("groundspike") then
        return false
    end
    --first check if doer is facing attacker
    local rot = doer.Transform:GetRotation()
    local drot = math.abs(rot - doer:GetAngleToPoint(attacker.Transform:GetWorldPosition()))
    while drot > 180 do
        drot = drot - 360
    end
    local threshold = self.arc * .5
    if math.abs(drot) >= threshold then
        --if not, check if locomotor attacker is facing doer (could be a charge attack, going thru the parry)
        if attacker.components.locomotor == nil then
            return false
        end
        drot = math.abs(rot - attacker.Transform:GetRotation() + 180)
        while drot > 180 do
            drot = drot - 360
        end
        if math.abs(drot) >= threshold then
            return false
        end
    end
    if self.onparryfn ~= nil then
        self.onparryfn(self.inst, doer, attacker, damage)
    end
    return true
end


-- MAM compat: API Forge (SetOnParryStartFn/duration/max_angle) sobre a vanilla.
function ParryWeapon:SetOnParryStartFn(fn) self.onparrystart = fn end
function ParryWeapon:SetOnTryParryFn(fn) self.ontryparry = fn end
function ParryWeapon:TryParry(doer, attacker, damage, weapon, stimuli)
    if self.onparrystart ~= nil or self.ontryparry ~= nil then
        if doer.sg then doer.sg:PushEvent("try_parry") end
        if self.ontryparry then return self.ontryparry(doer, attacker, damage, weapon, stimuli) end
        local src = attacker or weapon
        local drot = doer.Transform:GetRotation() - doer:GetAngleToPoint(src.Transform:GetWorldPosition())
        local angle = math.abs(drot + (drot > 180 and -360 or drot < -180 and 360 or 0))
        local dtype = src.components.weapon and src.components.weapon.damagetype
            or src.components.combat and src.components.combat.damagetype
        local g = rawget(_G, "GLOBAL") or _G
        -- DAMAGETYPES vive no env do mod (mod_main.lua); componente roda no env do jogo.
        local dt = rawget(g, "DAMAGETYPES") or rawget(_G, "DAMAGETYPES") or { PHYSICAL = 1, MAGIC = 2 }
        return angle <= self.max_angle and dt ~= nil and dtype == dt.PHYSICAL
    end
    return self:TryParryVanilla(doer, attacker, damage, weapon, stimuli)
end

return ParryWeapon
