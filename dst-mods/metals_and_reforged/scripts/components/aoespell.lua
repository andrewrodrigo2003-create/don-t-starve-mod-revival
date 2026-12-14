-- MAM aoespell: superset compativel da API vanilla.
-- O componente vanilla scripts/components/aoespell.lua e sombreado por este
-- arquivo; sem SetSpellFn/spellfn, qualquer outro mod (ou prefab vanilla)
-- que use a API de magia do jogo crasha com "attempt to call method
-- 'SetSpellFn' (a nil value)". Manter as duas APIs:
--   vanilla: SetSpellFn(fn), spellfn(inst, doer, pos) -> success, reason
--   MAM:     SetAOESpell(fn), rechargeable gate, reticule_spawner,
--            evento "aoe_casted", OnSpellCast/SetSpellType (Forge).
local AOESpell = Class(function(self, inst)
    self.inst = inst
    self.spell_type = nil
    self.aoe_cast = nil
    self.spellfn = nil
end)

function AOESpell:SetAOESpell(fn)
    self.aoe_cast = fn
end

function AOESpell:SetSpellFn(fn)
    self.spellfn = fn
end

function AOESpell:CanCast(doer, pos)
    if self.aoe_cast == nil and self.spellfn == nil then
        return false
    end
    if self.inst.components.spellbook ~= nil then
        if not self.inst.components.spellbook:CanBeUsedBy(doer) then
            return false
        elseif self.inst.components.inventoryitem ~= nil then
            if self.inst.components.inventoryitem:GetGrandOwner() ~= doer then
                return false
            elseif self.inst.components.fueled ~= nil and self.inst.components.fueled:IsEmpty() then
                return false
            end
        elseif self.inst.isplayer then
            if self.inst ~= doer then
                return false
            end
        else
            return false
        end
    end
    local aoetargeting = self.inst.components.aoetargeting
    if aoetargeting ~= nil and not aoetargeting:IsEnabled() then
        return false
    end
    if self.aoe_cast ~= nil then
        local x, y, z = pos:Get()
        return self.inst.components.rechargeable ~= nil
            and self.inst.components.rechargeable:IsCharged()
            and (aoetargeting ~= nil and aoetargeting.alwaysvalid
                or TheWorld.Map:IsPassableAtPoint(x, y, z)
                    and not TheWorld.Map:IsGroundTargetBlocked(pos))
    end
    local alwayspassable, allowwater, deployradius, allowriding
    if aoetargeting ~= nil then
        alwayspassable = aoetargeting.alwaysvalid
        allowwater = aoetargeting.allowwater
        deployradius = aoetargeting.deployradius
        allowriding = aoetargeting.allowriding
    end
    if not allowriding and doer ~= nil and doer.components.rider ~= nil
        and doer.components.rider:IsRiding() then
        return false
    end
    return TheWorld.Map:CanCastAtPoint(pos, alwayspassable, allowwater, deployradius)
end

function AOESpell:CastSpell(doer, pos)
    local success, reason = true, nil
    if self.inst.components.reticule_spawner ~= nil then
        self.inst.components.reticule_spawner:Spawn(pos)
    end
    if self.aoe_cast ~= nil then
        self.aoe_cast(self.inst, doer, pos)
    end
    if self.spellfn ~= nil then
        success, reason = self.spellfn(self.inst, doer, pos)
        if success == nil and reason == nil then
            success = true
        end
    end
    self.inst:PushEvent("aoe_casted", { caster = doer, pos = pos })
    if doer ~= nil and doer:IsValid() then
        doer:PushEvent("oncastaoespell", { item = self.inst, pos = pos, success = success })
    end
    return success, reason
end

function AOESpell:SetSpellType(spell_type)
    self.spell_type = spell_type
end

function AOESpell:OnSpellCast(doer, targets, projectiles)
    self.casting = false
    doer:PushEvent("spell_complete", {
        weapon = self.inst,
        spell_type = self.spell_type,
        targets = targets,
        projectiles = projectiles,
    })
end

return AOESpell
